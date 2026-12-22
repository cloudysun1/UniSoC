SOC_ROOT := /data/sunhaotian/SoC
SHELL    := /usr/bin/env bash

.PHONY: all config sw simx_so gem5 xs_rtl rtl compare clean constellation popnet noc-check noc-sweep memory memory-config memory-check memory-sweep memory-synth

all: compare


config:
	source $(SOC_ROOT)/scripts/env.sh && python3 $(SOC_ROOT)/scripts/gen_soc_config.py

constellation: config
	source $(SOC_ROOT)/scripts/env.sh && python3 scripts/build_constellation.py

popnet:
	source $(SOC_ROOT)/scripts/env.sh && $(MAKE) -C $(SOC_ROOT)/cmodel/popnet -j8

noc-check: config
	source $(SOC_ROOT)/scripts/env.sh && python3 scripts/check_noc.py

noc-sweep: config
	source $(SOC_ROOT)/scripts/env.sh && python3 scripts/check_noc.py --sweep

sw: config
	source $(SOC_ROOT)/scripts/env.sh && $(MAKE) -C $(SOC_ROOT)/sw all

simx_so:
	source $(SOC_ROOT)/scripts/env.sh && \
	$(MAKE) -C "$${VORTEX_BUILD}/sim/simx" CONFIGS="-DVX_CFG_XLEN=64 -DVX_CFG_XLEN_64 -DVX_CFG_NUM_CLUSTERS=1 -DVX_CFG_NUM_CORES=2 -DVX_CFG_NUM_WARPS=4 -DVX_CFG_NUM_THREADS=4 -DVX_CFG_DCACHE_WRITEBACK=0 -DVX_CFG_LSU_STACK_INTERLEAVE_DISABLE -Wno-error" -j 32 && \
	SIMX_DIR="$${VORTEX_HOME}/sim/simx" && \
	SW_COMMON="$${VORTEX_HOME}/sw/common" && \
	SIM_COMMON="$${VORTEX_HOME}/sim/common" && \
	THIRD_PARTY="$${VORTEX_HOME}/third_party" && \
	VORTEX_OBJS=$$(find "$${VORTEX_BUILD}/sim/simx/obj" -name '*.o' ! -name 'main.o' ! -path '*/mem/memory.o' | sort) && \
	g++ -std=c++17 -fPIC -O2 -DNDEBUG -Wno-error \
	  -DVX_CFG_XLEN=64 -DVX_CFG_XLEN_64 -DVX_CFG_NUM_CLUSTERS=1 -DVX_CFG_NUM_CORES=2 -DVX_CFG_NUM_WARPS=4 -DVX_CFG_NUM_THREADS=4 -DVX_CFG_DCACHE_WRITEBACK=0 -DVX_CFG_LSU_STACK_INTERLEAVE_DISABLE \
	  -I"$(SOC_ROOT)/cmodel/gem5_ext/vortex_simx" \
	  -I"$${SIMX_DIR}" -I"$${SIMX_DIR}/dxa" -I"$${SIMX_DIR}/tex" -I"$${SIMX_DIR}/om" -I"$${SIMX_DIR}/raster" -I"$${SIMX_DIR}/rtu" -I"$${SIMX_DIR}/kmu" -I"$${SIMX_DIR}/mem" -I"$${SIMX_DIR}/dtm" \
	  -I"$${SW_COMMON}" -I"$${SIM_COMMON}" -I"$${VORTEX_BUILD}/sw" -I"$${VORTEX_BUILD}/hw" -I"$${THIRD_PARTY}" \
	  -I"$${THIRD_PARTY}/softfloat/source/include" -I"$${THIRD_PARTY}/ramulator/ext/spdlog/include" -I"$${THIRD_PARTY}/ramulator/ext/yaml-cpp/include" -I"$${THIRD_PARTY}/ramulator/src" \
	  -c "$(SOC_ROOT)/cmodel/gem5_ext/vortex_simx/soc_simx_bridge.cpp" \
	  -o "$(SOC_ROOT)/cmodel/gem5_ext/vortex_simx/soc_simx_bridge.o" && \
	g++ -shared -fPIC -o "$(SOC_ROOT)/cmodel/gem5_ext/vortex_simx/libvortex_soc_simx.so" \
	  "$(SOC_ROOT)/cmodel/gem5_ext/vortex_simx/soc_simx_bridge.o" \
	  $${VORTEX_OBJS} \
	  "$${THIRD_PARTY}/softfloat/build/Linux-x86_64-GCC/softfloat.a" \
	  -Wl,-rpath,"$${THIRD_PARTY}/ramulator" -L"$${THIRD_PARTY}/ramulator" -lramulator \
	  -Wl,-rpath,"$${THIRD_PARTY}/ramulator_ext" -L"$${THIRD_PARTY}/ramulator_ext" -Wl,--push-state,--no-as-needed -lramulator-vortex -Wl,--pop-state

memory-config:
	source $(SOC_ROOT)/scripts/env.sh && python3 scripts/build_litedram.py

memory: memory-config
	source $(SOC_ROOT)/scripts/env.sh && $(MAKE) -C cmodel/memory -j2

memory-check:
	source $(SOC_ROOT)/scripts/env.sh && python3 scripts/check_memory.py

memory-sweep:
	source $(SOC_ROOT)/scripts/env.sh && python3 scripts/check_memory.py --sweep

memory-synth: memory-config
	source $(SOC_ROOT)/scripts/env.sh && bash scripts/synth_memory.sh
	source $(SOC_ROOT)/scripts/env.sh && bash scripts/synth_memory.sh xcup

gem5: config popnet memory
	source $(SOC_ROOT)/scripts/env.sh && cd "$${GEM5_HOME}" && \
	env CCFLAGS_EXTRA="-Wno-error -Wno-array-bounds" GEM5PY_CCFLAGS_EXTRA="-Wno-error" LINKFLAGS_EXTRA="-ldl" \
	scons --ignore-style build/RISCV/gem5.opt -j 32

xs_rtl:
	source $(SOC_ROOT)/scripts/env.sh && \
	$(MAKE) -C "$${XS_HOME}" verilog CONFIG=DefaultConfig RELEASE=1 FIRTOOL="$(SOC_ROOT)/tools/firtool/bin/firtool" JVM_XMX=64G

rtl: constellation memory-config
	source $(SOC_ROOT)/scripts/env.sh && $(MAKE) -C $(SOC_ROOT)/rtl/sim all

compare: sw simx_so gem5 rtl
	source $(SOC_ROOT)/scripts/env.sh && python3 $(SOC_ROOT)/scripts/compare_memory.py --output out/three_way

clean:
	$(MAKE) -C $(SOC_ROOT)/sw clean
	$(MAKE) -C $(SOC_ROOT)/rtl/sim clean

.PHONY: phase2-check phase2-models phase2-rtl phase2-noc
phase2-check: phase2-refresh
	source scripts/env.sh && python3 scripts/phase2_report.py

phase2-models:
	bash scripts/phase2_models.sh

phase2-rtl:
	source scripts/env.sh && python3 scripts/phase2_rtl.py && python3 scripts/phase2_holdout.py rtl && python3 scripts/phase2_gpu_check.py rtl && python3 scripts/phase2_flush.py rtl && python3 scripts/phase2_probes.py rtl
	bash scripts/phase2_variant.sh shallow
	bash scripts/phase2_variant.sh yx

phase2-noc:
	source scripts/env.sh && python3 scripts/phase2_noc.py

.PHONY: phase2-snapshot
phase2-snapshot: phase2-check
	source scripts/env.sh && python3 scripts/phase2_snapshot.py

.PHONY: phase2-refresh phase2-memory
phase2-refresh:
	mkdir -p out/phase2
	source scripts/env.sh && g++ -std=c++17 -O2 -Irtl/memory -Icmodel/gem5_ext/soc_noc benchmarks/memory/refresh_turnaround.cc -ldl -o out/phase2/refresh_check
	source scripts/env.sh && out/phase2/refresh_check out/memory/base/libddr_rtl.so out/memory/base/libddr_fast.so

phase2-memory:
	source scripts/env.sh && python3 scripts/check_memory.py --sweep --output results/phase2/memory
