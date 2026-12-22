SHELL := /bin/bash
export CCACHE_TEMPDIR := $(ARCH_DIR)/out/simx/tmp
# Both simulator sources and the AXI bridge use the exact same generated flags.
include $(ARCH_DIR)/configs/arch.mk
SIMX_BUILD := $(ARCH_DIR)/out/simx
BRIDGE := $(ARCH_DIR)/cmodel/gem5_ext/vortex_simx
.PHONY: simx_so
simx_so:
	mkdir -p "$(BRIDGE)" "$(SIMX_BUILD)" "$(CCACHE_TEMPDIR)"
	source $(SOC_ROOT)/scripts/env.sh && \
	$(MAKE) -C "$${VORTEX_BUILD}/sim/simx" DESTDIR="$(SIMX_BUILD)" CONFIGS="$(SOC_VX_FLAGS) -Wno-error" -j 32 && \
	SIMX_DIR="$${VORTEX_HOME}/sim/simx" && \
	SW_COMMON="$${VORTEX_HOME}/sw/common" && \
	SIM_COMMON="$${VORTEX_HOME}/sim/common" && \
	THIRD_PARTY="$${VORTEX_HOME}/third_party" && \
	VORTEX_OBJS=$$(find "$(SIMX_BUILD)/obj" -name '*.o' ! -name 'main.o' ! -path '*/mem/memory.o' | sort) && \
	g++ -std=c++17 -fPIC -O2 -DNDEBUG -Wno-error \
	  $(SOC_VX_FLAGS) \
	  -I"$(SOC_ROOT)/cmodel/gem5_ext/vortex_simx" \
	  -I"$${SIMX_DIR}" -I"$${SIMX_DIR}/dxa" -I"$${SIMX_DIR}/tex" -I"$${SIMX_DIR}/om" -I"$${SIMX_DIR}/raster" -I"$${SIMX_DIR}/rtu" -I"$${SIMX_DIR}/kmu" -I"$${SIMX_DIR}/mem" -I"$${SIMX_DIR}/dtm" \
	  -I"$${SW_COMMON}" -I"$${SIM_COMMON}" -I"$${VORTEX_BUILD}/sw" -I"$${VORTEX_BUILD}/hw" -I"$${THIRD_PARTY}" \
	  -I"$${THIRD_PARTY}/softfloat/source/include" -I"$${THIRD_PARTY}/ramulator/ext/spdlog/include" -I"$${THIRD_PARTY}/ramulator/ext/yaml-cpp/include" -I"$${THIRD_PARTY}/ramulator/src" \
	  -c "$(SOC_ROOT)/cmodel/gem5_ext/vortex_simx/soc_simx_bridge.cpp" \
	  -o "$(BRIDGE)/soc_simx_bridge.o" && \
	g++ -shared -fPIC -o "$(BRIDGE)/libvortex_soc_simx.so" \
	  "$(BRIDGE)/soc_simx_bridge.o" \
	  $${VORTEX_OBJS} \
	  "$${THIRD_PARTY}/softfloat/build/Linux-x86_64-GCC/softfloat.a" \
	  -Wl,-rpath,"$${THIRD_PARTY}/ramulator" -L"$${THIRD_PARTY}/ramulator" -lramulator \
	  -Wl,-rpath,"$${THIRD_PARTY}/ramulator_ext" -L"$${THIRD_PARTY}/ramulator_ext" -Wl,--push-state,--no-as-needed -lramulator-vortex -Wl,--pop-state
