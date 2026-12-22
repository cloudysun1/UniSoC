#!/usr/bin/env bash
set -euo pipefail
mkdir -p out/phase2
sed -e '/#include "Vsoc_top.h"/a #include "phase2_trace.hh"' \
    -e '/uint64_t sim_cycles = 0;/a\    TrafficProbe probe;' \
    -e '/while (sim_cycles < max_cycles/,/sim_cycles++/ {
         /top->clk = 1;/i\        probe.before(top->rootp);
         /top->clk = 0;/i\        probe.after(top.get(),sim_cycles);
    }' rtl/sim/sim_main.cpp > out/phase2/sim_trace.cpp
make -C rtl/sim/obj_dir -f ../phase2.mk "$PWD/out/phase2/trace_soc" OPT_FAST="-O2 -fno-tree-slp-vectorize" OPT_SLOW="-O0"
