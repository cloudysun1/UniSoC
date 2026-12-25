SOC_ROOT := /data/sunhaotian/SoC
SHELL    := /usr/bin/env bash

.PHONY: all config sw simx_so gem5 xs_rtl rtl compare clean constellation popnet noc-check noc-sweep memory memory-config memory-check memory-sweep memory-synth

all: compare

.PHONY: synth-soc synth-gates synth-check
SYNTH_JOBS ?= 24

synth-soc:
	source scripts/env.sh && python3 scripts/synth_soc.py

synth-gates: synth-soc
	source scripts/env.sh && python3 scripts/synth_gates.py --jobs $(SYNTH_JOBS)

synth-check:
	bash benchmarks/synthesis/check.sh


config:
	source $(SOC_ROOT)/scripts/env.sh && python3 $(SOC_ROOT)/scripts/gen_soc_config.py

constellation: config
	source $(SOC_ROOT)/scripts/env.sh && python3 scripts/build_constellation.py --point $(SOC_ROOT)

popnet: config
	source scripts/env.sh && PYTHONPATH=scripts python3 -c "from arch_point import ROOT, build_popnet, resolve; build_popnet(ROOT, resolve(ROOT/'configs/soc_arch.yaml')['noc'])"

noc-check: config
	source $(SOC_ROOT)/scripts/env.sh && python3 scripts/check_noc.py

noc-sweep: config
	source $(SOC_ROOT)/scripts/env.sh && python3 scripts/check_noc.py --sweep

sw: config
	source $(SOC_ROOT)/scripts/env.sh && $(MAKE) -C $(SOC_ROOT)/sw all

simx_so: config
	$(MAKE) -f scripts/simx.mk SOC_ROOT=$(SOC_ROOT) ARCH_DIR=$(SOC_ROOT) simx_so

memory-config: config
	source $(SOC_ROOT)/scripts/env.sh && python3 scripts/build_litedram.py --point $(SOC_ROOT)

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

xs_rtl: config
	source $(SOC_ROOT)/scripts/env.sh && \
	PATH="$$XS_HOME/src/main/resources:$$PATH" $(MAKE) -C "$${XS_HOME}" verilog CONFIG=DefaultConfig RELEASE=1 FIRTOOL="$(SOC_ROOT)/tools/firtool/bin/firtool" JVM_XMX=64G
	source scripts/env.sh && python3 scripts/arch_xs.py

rtl: constellation memory-config
	source $(SOC_ROOT)/scripts/env.sh && python3 scripts/arch_xs.py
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

.PHONY: point phase3-check
point:
	source scripts/env.sh && python3 scripts/arch_point.py $(ARGS)

phase3-check: config
	source scripts/env.sh && python3 scripts/test_arch.py

.PHONY: phase3-noc
phase3-noc:
	source scripts/env.sh && python3 scripts/phase3_noc.py
