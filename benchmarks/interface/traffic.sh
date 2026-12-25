#!/usr/bin/env bash
set -eo pipefail
source scripts/env.sh
root=$PWD
obj=$root/out/interface
mkdir -p "$obj" results/interface/{base,narrow}/traces
sed 's/if(addr>=0x80000000 \&\& addr<0xa0000000)/if(addr>=0x50010000 \&\& addr<0x50012000) event(t,\x27P\x27,i,(h[11]>>31)?\x27W\x27:\x27R\x27,addr,1,0);\n                    if(addr>=0x80000000 \&\& addr<0xa0000000)/' rtl/sim/phase2_trace.hh > "$obj/phase2_trace.hh"
cp out/phase2/sim_trace.cpp "$obj/"
build() {
    local p=$1 path=$2
    (cd "$path"
     x86_64-conda-linux-gnu-c++ -O2 -std=c++17 -I. -I"$CONDA_ENV/share/verilator/include" -I"$CONDA_ENV/share/verilator/include/vltstd" \
       "$obj/sim_trace.cpp" dpi_float.o dpi_util.o rvfloats.o softfloat_ext.o util.o verilated.o verilated_dpi.o verilated_threads.o Vsoc_top__ALL.a \
       "$root/third_party/vortex/third_party/softfloat/build/Linux-x86_64-GCC/softfloat.a" -pthread -latomic -o "$obj/$p.trace")
}
trace() {
    local p=$1 name=$2 cores=$3 cpu=$4 gpu=$5
    local dest=results/interface/$p/traces/$name
    SOC_TRAFFIC=$dest.csv taskset -c "$cores" "$obj/$p.trace" --cpu-bin "$cpu" --gpu-bin "$gpu" --max-cycles 650000 --stats-json "$dest.stats.json" > "$dest.log" 2>&1
    grep -F "[PASS] $name" "$dest.log"
}
build narrow out/generalization/narrow/rtl/sim/obj_dir
trace narrow 02_vortex_vecadd 96-99 out/rank-check-hsjo1i/base/sw/build/02_vortex_vecadd.bin out/rank-check-hsjo1i/base/sw/build/vecadd_kernel.bin &
a=$!
build base rtl/sim/obj_dir
trace base 02_vortex_vecadd 100-103 out/rank-check-hsjo1i/base/sw/build/02_vortex_vecadd.bin out/rank-check-hsjo1i/base/sw/build/vecadd_kernel.bin &
b=$!
trace base mixed 104-107 out/generalization/fw/mixed.bin out/generalization/fw/gather_kernel.bin &
c=$!
wait "$a"; wait "$b"; wait "$c"
