#!/usr/bin/env bash
# Independent synthetic traffic, including backpressured DDR endpoint.
set -eo pipefail
source scripts/env.sh
export SOC_DDR_EGRESS=shared
dest="$PWD/results/interface/network"
build="$PWD/out/interface"
mkdir -p "$dest" "$build/pop"
make -C cmodel/popnet -j12 OBJ="$build/pop" LIB="$build/pop/libpopnet_soc.so" >"$build/pop.log" 2>&1
test_width() {
    local name=$1 depth=$2 vcs=$3 y=$4 width=$5 combine=$6
    local top="$PWD/$name/Constellation.sv" area="$build/check$width"
    make -C benchmarks/noc/paired TOP="$top" OBJ="$area" LIB="$build/pop" >"$build/check$width.log" 2>&1
    local cmd=("$area/check" "$depth" "$vcs" "$y" "$width" "$combine" 2 2)
    "${cmd[@]}" >"$dest/$width.csv"
    "${cmd[@]}" --ddr >"$dest/$width.ddr.csv"
    if [[ "$width" == 256 ]]; then
        LD_PRELOAD="$PWD/out/generalization/narrow/cmodel/popnet/libpopnet_soc.so" "${cmd[@]}" --ddr >"$dest/256.legacy.csv"
    fi
}
pids=()
test_width out/noc/yx_dor_4_4_64b 4 4 1 64 0 & pids+=($!)
test_width out/noc/xy_dor_8_2_128b 8 2 0 128 1 & pids+=($!)
test_width out/generalization/narrow/rtl/constellation 8 2 0 256 1 & pids+=($!)
test_width rtl/constellation 8 2 0 396 1 & pids+=($!)
test_width out/noc/xy_dor_8_2_512b 8 2 0 512 1 & pids+=($!)
for pid in "${pids[@]}"; do wait "$pid"; done
python3 - <<'PY'
import csv,pathlib
for f in sorted(pathlib.Path('results/interface/network').glob('*.csv')):
    cases=list(csv.DictReader(f.open()))
    mismatch=[r for r in cases if int(r['delivery_mismatch']) or int(r['inject_mismatch']) or r['rtl_stalls']!=r['popnet_stalls']]
    print(f.name,len(cases),len(mismatch),sum(int(r['delivery_mismatch']) for r in cases))
    assert len(cases)==18 and bool(mismatch)==('legacy' in f.name)
PY
