SOC_ROOT ?= /data/sunhaotian/SoC

ARCH_DIR ?= $(SOC_ROOT)

CROSS   := riscv64-unknown-elf-
CC      := $(CROSS)gcc
OBJCOPY := $(CROSS)objcopy
OBJDUMP := $(CROSS)objdump

CPU_CFLAGS := -march=rv64imafdc -mabi=lp64d -mcmodel=medany -O2 \
              -ffreestanding -nostdlib -nostartfiles -static -Wall -Wextra \
              -I$(ARCH_DIR)/sw/include -I$(SOC_ROOT)/sw/include

GPU_CFLAGS := -march=rv64imafd -mabi=lp64d -mcmodel=medany -O2 \
              -ffreestanding -nostdlib -nostartfiles -static -Wall -Wextra \
              -I$(ARCH_DIR)/sw/include -I$(SOC_ROOT)/sw/include

BUILD_DIR := $(ARCH_DIR)/sw/build

CPU_WORKLOADS := 01_noc_mem_bench 02_vortex_vecadd 03_hetero_concurrent
GPU_KERNELS   := vecadd_kernel saxpy_kernel

CPU_BINS := $(patsubst %,$(BUILD_DIR)/%.bin,$(CPU_WORKLOADS))
GPU_BINS := $(patsubst %,$(BUILD_DIR)/%.bin,$(GPU_KERNELS))

.PHONY: all clean verify
.SECONDARY:

all: $(CPU_BINS) $(GPU_BINS) verify

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

$(BUILD_DIR)/%.elf: $(SOC_ROOT)/sw/workloads/%.c $(SOC_ROOT)/sw/common/start.S $(SOC_ROOT)/sw/common/linker_cpu.ld $(ARCH_DIR)/sw/include/soc_mmap.h $(SOC_ROOT)/sw/include/soc_runtime.h | $(BUILD_DIR)
	$(CC) $(CPU_CFLAGS) -T $(SOC_ROOT)/sw/common/linker_cpu.ld \
	  $(SOC_ROOT)/sw/common/start.S $< -o $@ -lgcc

$(BUILD_DIR)/%_kernel.elf: $(SOC_ROOT)/sw/kernels/%_kernel.c $(SOC_ROOT)/sw/kernels/vx_kernel_start.S $(SOC_ROOT)/sw/kernels/linker_gpu.ld $(ARCH_DIR)/sw/include/soc_mmap.h | $(BUILD_DIR)
	$(CC) $(GPU_CFLAGS) -T $(SOC_ROOT)/sw/kernels/linker_gpu.ld \
	  $(SOC_ROOT)/sw/kernels/vx_kernel_start.S $< -o $@ -lgcc

$(BUILD_DIR)/%.bin: $(BUILD_DIR)/%.elf
	$(OBJCOPY) -O binary $< $@
	$(OBJDUMP) -d $< > $(BUILD_DIR)/$*.dump

verify: $(CPU_BINS) $(GPU_BINS)
	ls -lh $(BUILD_DIR)/*.bin $(BUILD_DIR)/*.elf

clean:
	rm -rf $(BUILD_DIR)

# The replay build uses a separate ARCH_DIR to keep the fixtures independent.
ifeq ($(QWEN_LAYER_REPLAY),1)
CPU_CFLAGS += -DQWEN_LAYER_REPLAY
GPU_CFLAGS += -DQWEN_LAYER_REPLAY
QWEN_SAMPLE := $(SOC_ROOT)/results/qwen36
else
QWEN_SAMPLE := $(SOC_ROOT)/benchmarks/models/q_proj_sample
endif
$(BUILD_DIR)/04_qwen_qproj.elf $(BUILD_DIR)/qwen_qproj_kernel.elf: $(SOC_ROOT)/sw/include/qwen_fixture.h
$(BUILD_DIR)/04_qwen_qproj.elf: $(QWEN_SAMPLE)/output.f32
$(BUILD_DIR)/qwen_qproj_kernel.elf: $(QWEN_SAMPLE)/weights.f32 $(QWEN_SAMPLE)/input.f32
