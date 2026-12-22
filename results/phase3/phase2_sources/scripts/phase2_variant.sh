#!/usr/bin/env bash
# Keep DSE builds isolated from the default SoC and the Phase 1 baseline.
set -euo pipefail
source scripts/env.sh
case "$1" in
  yx) route=yx_dor; depth=8 ;;
  shallow) route=xy_dor; depth=2 ;;
  *) exit 2;;
esac
dir="$PWD/out/phase2/$1"
dest="$PWD/results/phase2/$1/rtl"
mkdir -p "$dir" "$dest"
python3 scripts/build_constellation.py --variant "$route" "$depth" 2 >"$dir/generator.log" 2>&1
fabric="$PWD/out/noc/${route}_${depth}_2"
cp "$fabric/Constellation.json" "$dest/"
sed "s|\$(SOC_ROOT)/rtl/constellation/Constellation.sv|$fabric/Constellation.sv|; s/-j 128/-j 56/" rtl/sim/Makefile >"$dir/Makefile"
make -C "$dir" all >"$dir/rtl_build.log" 2>&1
pids=()
for w in 03_hetero_concurrent 02_vortex_vecadd 01_noc_mem_bench; do
    gpu=()
    case "$w" in
    02*) gpu=(--gpu-bin sw/build/vecadd_kernel.bin);;
    03*) gpu=(--gpu-bin sw/build/saxpy_kernel.bin);;
    esac
    "$dir/obj_dir/Vsoc_top" --cpu-bin "sw/build/$w.bin" "${gpu[@]}" --max-cycles 1200000 \
      --stats-json "$dest/${w}_rtl_stats.json" >"$dest/${w}_rtl.log" 2>&1 &
    pids+=($!)
done
for p in "${pids[@]}"; do wait "$p"; done
sha256sum "$dir/obj_dir/Vsoc_top" "$fabric/Constellation.sv" rtl/memory/{LiteDDR4.v,config.json} \
    sw/build/0*.bin sw/build/{vecadd,saxpy}_kernel.bin > "$dest/sha256.txt"
