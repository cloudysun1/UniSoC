#!/usr/bin/env bash
set -eo pipefail
source scripts/env.sh
build_fabric() {
    local name=$1 bits=$2 top=$3 depth=$4 y=$5
    local obj="$PWD/out/noc_attribution/$name"
    mkdir -p "$obj"
    verilator --cc --exe --build -j 12 -Wno-WIDTH --assert --top-module Constellation_NoC \
      --Mdir "$obj" -CFLAGS "-fPIC -std=c++17 -fvisibility=hidden -DWIDTH_BITS=$bits -DFIFO_DEPTH=$depth -DY_FIRST=$y -I$PWD/cmodel/gem5_ext/soc_noc" \
      -LDFLAGS "-shared -Wl,-Bsymbolic -ldl" -o fabric.so "$PWD/$top" \
      "$PWD/benchmarks/noc/attribution/fabric.cpp" >"$obj/build.log" 2>&1
}
mkdir -p out/noc_attribution
pids=()
build_fabric narrow 256 out/generalization/narrow/rtl/constellation/Constellation.sv 8 0 &
pids+=($!)
build_fabric base 396 rtl/constellation/Constellation.sv 8 0 &
pids+=($!)
build_fabric xy2 396 out/noc/xy_dor_2_2/Constellation.sv 2 0 &
pids+=($!)
build_fabric yx8 396 out/noc/yx_dor_8_2/Constellation.sv 8 1 &
pids+=($!)
build_fabric proof 396 out/phase3/proof/rtl/constellation/Constellation.sv 4 1 &
pids+=($!)
for p in proof ddr250; do
    d="$PWD/out/generalization/$p"
    if [[ "$p" == proof ]]; then d="$PWD/out/rank-check-hsjo1i/proof"; fi
    make -C cmodel/memory reference D="$d/rtl/memory" OBJ="$PWD/out/noc_attribution/$p/memory" >"out/noc_attribution/$p.memory.log" 2>&1 &
    pids+=($!)
done
for pid in "${pids[@]}"; do wait "$pid"; done
