#!/usr/bin/env bash
set -eo pipefail
cd "$(dirname "$0")/../.."
source scripts/env.sh
d="$PWD/benchmarks/peripheral/out"
mkdir -p "$d"
riscv64-unknown-elf-gcc -march=rv64imafdc -mabi=lp64d -mcmodel=medany -O2 \
  -ffreestanding -nostdlib -nostartfiles -static -Wall -Wextra -Isw/include \
  -T sw/common/linker_cpu.ld sw/common/start.S benchmarks/peripheral/mmio.c -o "$d/mmio.elf" -lgcc
riscv64-unknown-elf-objcopy -O binary "$d/mmio.elf" "$d/mmio.bin"
args=(--cpu-bin "$d/mmio.bin" --max-cycles 100000)
"$GEM5_HOME/build/RISCV/gem5.opt" -d "$d/gem5" cmodel/configs/xs_vortex_soc.py "${args[@]}" > "$d/gem5.log" 2>&1
grep -F '[PASS] mmio' "$d/gem5.log"
rtl/sim/obj_dir/Vsoc_top "${args[@]}" --uart-log "$d/uart.log" --stats-json "$d/rtl.json" > "$d/rtl.log" 2>&1
grep -F '[PASS] mmio' "$d/uart.log"
