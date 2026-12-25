#!/usr/bin/env bash
# Use a clean workspace for full regeneration. The original run reuses verified
# cached RTL on the first four points, and builds the other four from scratch.
set -eo pipefail
source scripts/env.sh
export JOBS=${JOBS:-32}
build_architecture() {
    local p=$1
    shift
    python3 scripts/arch_point.py --out "out/generalization/$p" --build both "$@"
}
build_architecture xy2 --set noc.router_fifo_depth=2
build_architecture base
build_architecture yx8 --set noc.routing=yx_dor
build_architecture proof --set cpu.rob_size=192 --set cpu.l2_size=1MB --set cpu.l3_size=16MB --set vortex.num_cores=1 --set noc.routing=yx_dor --set noc.router_fifo_depth=4 --set memory.ddr4.cmd_depth=4
build_architecture gpu4 --set vortex.num_cores=4
build_architecture cpu128 --set cpu.rob_size=128 --set cpu.l2_size=1MB --set cpu.l3_size=8MB
build_architecture narrow --set noc.router_payload_bits=256
build_architecture ddr250 --set memory.ddr4.controller_div=4
