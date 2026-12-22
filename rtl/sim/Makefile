SOC_ROOT     ?= /data/sunhaotian/SoC
XS_HOME      ?= $(SOC_ROOT)/third_party/XiangShan
VORTEX_HOME  ?= $(SOC_ROOT)/third_party/vortex
VORTEX_BUILD ?= $(VORTEX_HOME)/build_soc64

VERILATOR    := verilator

ARCH_DIR ?= $(SOC_ROOT)
include $(ARCH_DIR)/configs/arch.mk
ifeq ($(SOC_DEFAULT_XS),1)
XS_RTL := $(XS_HOME)/build/rtl
else
XS_RTL := $(ARCH_DIR)/out/xs/build/rtl
endif
FABRIC ?= $(ARCH_DIR)/rtl/constellation/Constellation.sv
JOBS ?= 64
VX_DEFINES := -DSIMULATION -DSV_DPI -DVX_CFG_FPU_TYPE_DPI -DVX_CFG_TCU_TYPE_TFR $(SOC_VX_FLAGS)

XS_DEFINES := \
  +define+VERILATOR=1 +define+VERILATOR_5 +define+PRINTF_COND=1 \
  +define+RANDOMIZE_REG_INIT +define+RANDOMIZE_MEM_INIT \
  +define+RANDOMIZE_GARBAGE_ASSIGN +define+RANDOMIZE_DELAY=0

VLT_INC := \
  -I$(ARCH_DIR)/rtl/include -I$(ARCH_DIR)/rtl/memory -Wno-COMBDLY \
  -I$(VORTEX_BUILD)/hw \
  -I$(VORTEX_HOME)/hw/rtl \
  -I$(VORTEX_HOME)/hw/dpi \
  -I$(XS_RTL) \
  -y $(XS_RTL) \
  -y $(VORTEX_HOME)/hw/rtl \
  -y $(VORTEX_HOME)/hw/rtl/libs \
  -y $(VORTEX_HOME)/hw/rtl/interfaces \
  -y $(VORTEX_HOME)/hw/rtl/core \
  -y $(VORTEX_HOME)/hw/rtl/mem \
  -y $(VORTEX_HOME)/hw/rtl/cache \
  -y $(VORTEX_HOME)/hw/rtl/amo \
  -y $(VORTEX_HOME)/hw/rtl/vm \
  -y $(VORTEX_HOME)/hw/rtl/dxa \
  -y $(VORTEX_HOME)/hw/rtl/fpu \
  -y $(VORTEX_HOME)/hw/rtl/tcu \
  -y $(VORTEX_HOME)/hw/rtl/kmu

RTL_PKGS := \
  $(VORTEX_BUILD)/sim/rtlsim/verilator.vlt \
  $(ARCH_DIR)/rtl/include/soc_arch_pkg.sv \
  $(SOC_ROOT)/rtl/noc/soc_noc_pkg.sv \
  $(VORTEX_HOME)/hw/rtl/VX_gpu_pkg.sv \
  $(VORTEX_HOME)/hw/rtl/fpu/VX_fpu_pkg.sv \
  $(VORTEX_HOME)/hw/rtl/vm/VX_tlb_pkg.sv \
  $(VORTEX_HOME)/hw/rtl/VX_trace_pkg.sv

RTL_SRCS := \
  $(SOC_ROOT)/rtl/noc/soc_noc_fifo.sv \
  $(FABRIC) \
  $(SOC_ROOT)/rtl/noc/soc_axi_ni_mst.sv \
  $(SOC_ROOT)/rtl/noc/soc_axi_ni_slv.sv \
  $(SOC_ROOT)/rtl/noc/soc_constellation.sv \
  $(SOC_ROOT)/rtl/wrappers/soc_periph_hub.sv \
  $(ARCH_DIR)/rtl/memory/LiteDDR4.v \
  $(SOC_ROOT)/rtl/memory/ddr4_sim.sv \
  $(SOC_ROOT)/rtl/memory/soc_ddr4_sim.sv \
  $(SOC_ROOT)/rtl/wrappers/soc_axi_ram.sv \
  $(SOC_ROOT)/rtl/wrappers/soc_vortex_complex.sv \
  $(SOC_ROOT)/rtl/wrappers/soc_xs_complex.sv \
  $(SOC_ROOT)/rtl/top/soc_top.sv

DPI_SRCS := \
  $(SOC_ROOT)/rtl/sim/sim_main.cpp \
  $(VORTEX_HOME)/sw/common/util.cpp \
  $(VORTEX_HOME)/sw/common/softfloat_ext.cpp \
  $(VORTEX_HOME)/sw/common/rvfloats.cpp \
  $(VORTEX_HOME)/hw/dpi/dpi_util.cpp \
  $(VORTEX_HOME)/hw/dpi/dpi_float.cpp \
  $(VORTEX_HOME)/third_party/softfloat/build/Linux-x86_64-GCC/softfloat.a

WARN_SUPPRESS := \
  -Wno-STMTDLY -Wno-WIDTH -Wno-UNSIGNED -Wno-UNOPTTHREADS \
  -Wno-DECLFILENAME -Wno-REDEFMACRO -Wno-UNUSEDPARAM -Wno-UNUSEDSIGNAL \
  -Wno-PINCONNECTEMPTY -Wno-LATCH -Wno-CASEINCOMPLETE -Wno-TIMESCALEMOD -Wno-MODDUP

VFLAGS := \
  --language 1800-2012 --no-timing --assert \
  --x-assign unique --x-initial unique \
  --max-num-width 150000 --replication-limit 65536 \
  $(XS_DEFINES) $(VX_DEFINES) $(WARN_SUPPRESS) $(VLT_INC) \
  --top-module soc_top

CFLAGS_STR := -I$(ARCH_DIR)/cmodel/include -std=c++17 -fPIC -fno-tree-loop-distribute-patterns -fno-tree-slp-vectorize -Wno-error $(VX_DEFINES) -I$(VORTEX_BUILD)/sw -I$(VORTEX_BUILD)/hw -I$(VORTEX_HOME)/sw/common -I$(VORTEX_HOME)/third_party/softfloat/source/include

.PHONY: all lint clean

all: obj_dir/Vsoc_top

lint:
	$(VERILATOR) --lint-only $(VFLAGS) $(RTL_PKGS) $(RTL_SRCS)

obj_dir/Vsoc_top.mk: $(RTL_PKGS) $(RTL_SRCS) $(ARCH_DIR)/rtl/memory/ddr_params.svh $(ARCH_DIR)/configs/arch.mk $(XS_RTL)/XSTop.sv $(SOC_ROOT)/rtl/sim/Makefile
	$(VERILATOR) --cc --exe --threads 4 --threads-dpi all \
	  --output-split 30000 --output-split-cfuncs 30000 \
	  --Mdir obj_dir -o Vsoc_top \
	  $(VFLAGS) -CFLAGS "$(CFLAGS_STR)" \
	  $(RTL_PKGS) $(RTL_SRCS) $(DPI_SRCS)

obj_dir/Vsoc_top: obj_dir/Vsoc_top.mk $(SOC_ROOT)/rtl/sim/sim_main.cpp
	$(MAKE) -j $(JOBS) -C obj_dir -f Vsoc_top.mk OPT_FAST="-O2 -fno-tree-slp-vectorize" OPT_SLOW="-O0"

clean:
	rm -rf obj_dir
