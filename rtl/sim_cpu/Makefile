SOC_ROOT ?= /data/sunhaotian/SoC
XS_HOME  ?= $(SOC_ROOT)/third_party/XiangShan

include $(SOC_ROOT)/configs/arch.mk
ifeq ($(SOC_DEFAULT_XS),1)
XS_RTL := $(XS_HOME)/build/rtl
else
XS_RTL := $(SOC_ROOT)/out/xs/build/rtl
endif

VERILATOR := verilator

XS_DEFINES := \
  +define+VERILATOR=1 +define+VERILATOR_5 +define+PRINTF_COND=1 \
  +define+RANDOMIZE_REG_INIT +define+RANDOMIZE_MEM_INIT \
  +define+RANDOMIZE_GARBAGE_ASSIGN +define+RANDOMIZE_DELAY=0

VLT_INC := \
  -I$(XS_RTL) \
  -y $(XS_RTL)

RTL_PKGS := \
  $(SOC_ROOT)/rtl/include/soc_arch_pkg.sv

RTL_SRCS := \
  $(SOC_ROOT)/rtl/wrappers/soc_periph_hub.sv \
  $(SOC_ROOT)/rtl/wrappers/soc_axi_ram.sv \
  $(SOC_ROOT)/rtl/sim_cpu/cpu_only_top.sv

DPI_SRCS := \
  $(SOC_ROOT)/rtl/sim_cpu/sim_cpu_main.cpp

WARN_SUPPRESS := \
  -Wno-STMTDLY -Wno-WIDTH -Wno-UNSIGNED -Wno-UNOPTTHREADS \
  -Wno-DECLFILENAME -Wno-REDEFMACRO -Wno-UNUSEDPARAM -Wno-UNUSEDSIGNAL \
  -Wno-PINCONNECTEMPTY -Wno-LATCH -Wno-CASEINCOMPLETE -Wno-TIMESCALEMOD -Wno-MODDUP

VFLAGS := \
  --language 1800-2012 --no-timing --assert \
  --x-assign unique --x-initial unique \
  --max-num-width 150000 --replication-limit 65536 \
  $(XS_DEFINES) $(WARN_SUPPRESS) $(VLT_INC) \
  --top-module cpu_only_top

CFLAGS_STR := -std=c++17 -fPIC -fno-tree-loop-distribute-patterns -fno-tree-slp-vectorize -Wno-error

.PHONY: all clean

all: obj_dir/Vcpu_only_top

obj_dir/Vcpu_only_top.mk: $(RTL_PKGS) $(RTL_SRCS) $(XS_RTL)/XSTop.sv $(SOC_ROOT)/configs/arch.mk
	$(VERILATOR) --cc --exe --threads 4 --threads-dpi all \
	  --output-split 30000 --output-split-cfuncs 30000 \
	  --Mdir obj_dir -o Vcpu_only_top \
	  $(VFLAGS) -CFLAGS "$(CFLAGS_STR)" \
	  $(RTL_PKGS) $(RTL_SRCS) $(DPI_SRCS)

obj_dir/Vcpu_only_top: obj_dir/Vcpu_only_top.mk $(SOC_ROOT)/rtl/sim_cpu/sim_cpu_main.cpp
	$(MAKE) -j 128 -C obj_dir -f Vcpu_only_top.mk OPT_FAST="-O2 -fno-tree-slp-vectorize" OPT_SLOW="-O0"

clean:
	rm -rf obj_dir
