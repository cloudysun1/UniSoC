SOC_ROOT ?= /data/sunhaotian/SoC

CROSS   := riscv64-unknown-elf-
CC      := $(CROSS)gcc
OBJCOPY := $(CROSS)objcopy
OBJDUMP := $(CROSS)objdump

CPU_CFLAGS := -march=rv64imafdc -mabi=lp64d -mcmodel=medany -O2 \
              -ffreestanding -nostdlib -nostartfiles -static -Wall -Wextra \
              -I$(SOC_ROOT)/sw/include

BUILD_DIR := $(SOC_ROOT)/sw/build

BENCHMARKS := cpu_01_alu_branch cpu_02_fp_compute cpu_03_cache_hierarchy cpu_04_stream_prefetch cpu_05_qsort_bsearch
ELFS := $(patsubst %,$(BUILD_DIR)/%.elf,$(BENCHMARKS))
BINS := $(patsubst %,$(BUILD_DIR)/%.bin,$(BENCHMARKS))

.PHONY: all clean calibration
.SECONDARY:

all: $(ELFS) $(BINS)
	ls -lh $(ELFS) $(BINS)

calibration: $(BUILD_DIR)/cpu_calibration.bin

# Keep startup and MMIO scalar until the probe explicitly enables VS.
$(BUILD_DIR)/cpu_calibration.elf: CPU_CFLAGS += -march=rv64gcv -fno-tree-vectorize

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

$(BUILD_DIR)/%.elf: $(SOC_ROOT)/sw/cpu_bench/%.c $(SOC_ROOT)/sw/common/start.S $(SOC_ROOT)/sw/common/linker_cpu.ld $(SOC_ROOT)/sw/include/soc_mmap.h $(SOC_ROOT)/sw/include/soc_runtime.h | $(BUILD_DIR)
	$(CC) $(CPU_CFLAGS) -T $(SOC_ROOT)/sw/common/linker_cpu.ld \
	  $(SOC_ROOT)/sw/common/start.S $< -o $@ -lgcc

$(BUILD_DIR)/%.bin: $(BUILD_DIR)/%.elf
	$(OBJCOPY) -O binary $< $@
	$(OBJDUMP) -d $< > $(BUILD_DIR)/$*.dump

clean:
	rm -f $(ELFS) $(BINS) $(patsubst %,$(BUILD_DIR)/%.dump,$(BENCHMARKS))
	rm -f $(BUILD_DIR)/cpu_calibration.elf $(BUILD_DIR)/cpu_calibration.bin $(BUILD_DIR)/cpu_calibration.dump
