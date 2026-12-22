"""
Isolated XiangShan Kunminghu V3 (DefaultConfig) CPU-only XS-GEM5 CModel configuration.
No Vortex GPU and no 2x2 Mesh NoC: XSTop memory & peripheral traffic routes directly
through membus (32B width) to 20ns/32GB/s SimpleMemory and SocPeriphDevice.
"""

import argparse
import os
import sys

SOC_ROOT = "/data/sunhaotian/SoC"
GEM5_ROOT = os.path.join(SOC_ROOT, "third_party/XS-GEM5")
GEM5_CONFIGS = os.path.join(GEM5_ROOT, "configs")

sys.path.insert(0, GEM5_ROOT)
sys.path.insert(0, GEM5_CONFIGS)
sys.path.insert(0, os.path.join(GEM5_CONFIGS, "common"))

_cpu_parser = argparse.ArgumentParser(add_help=False)
_cpu_parser.add_argument("--cpu-elf", required=True, help="RV64 CPU bare-metal ELF")
_cpu_parser.add_argument("--max-cycles", type=int, default=5000000, help="Max 1GHz cycles")
_cpu_args, _remaining_argv = _cpu_parser.parse_known_args()
sys.argv = [sys.argv[0], "--generic-rv-cpt", _cpu_args.cpu_elf, "--raw-cpt"] + _remaining_argv

import m5
from m5.objects import *
from m5.util import addToPath

addToPath(GEM5_CONFIGS)
addToPath(os.path.join(GEM5_CONFIGS, "common"))

sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
import soc_arch_params as arch
from xs_cpu import build_cpu_system


def main():
    system = build_cpu_system()

    # Configure flat bare-metal ELF boot at 0x80000000
    system.workload.xiangshan_cpt = False
    system.workload.raw_bootloader = False
    system.workload.bootloader = _cpu_args.cpu_elf
    system.workload.reset_vect = arch.DRAM_BASE
    system.restore_from_gcpt = False
    system.map_to_raw_cpt = False

    # Re-assign 0x40600000 from legacy uartlite to SocPeriphDevice
    system.uartlite.pio_addr = 0x40610000
    if hasattr(system, "bridge"):
        filtered_ranges = [
            r for r in system.bridge.ranges if int(r.start) != arch.UART_BASE
        ]
        filtered_ranges.append(AddrRange(0x40610000, size=0x1000))
        system.bridge.ranges = filtered_ranges

    # Isolate external memory boundary: 256-bit (32B) AXI bus -> 20ns/32GB/s SimpleMemory + SocPeriphDevice
    system.soc_periph.pio = system.membus.mem_side_ports

    system.main_dram = SimpleMemory(
        clk_domain=system.clk_domain,
        range=AddrRange(arch.DRAM_BASE, size=arch.DRAM_SIZE),
        latency=f"{arch.DRAM_LATENCY_CYCLES}ns",
        bandwidth=f"{arch.DRAM_BANDWIDTH_GBPS}GB/s",
    )
    system.main_dram.port = system.membus.mem_side_ports

    root = Root(full_system=True, system=system)
    m5.instantiate()

    max_ticks = int(_cpu_args.max_cycles) * 1000
    print(f"[KmhV3-CPU-Only] Starting simulation (max_cycles={_cpu_args.max_cycles})")
    exit_event = m5.simulate(max_ticks)
    m5.stats.dump()

    cause = exit_event.getCause()
    code = exit_event.getCode()
    cycles = int(m5.curTick() // 1000)
    print(f"[GEM5_EXIT] cause='{cause}' code={code} ticks={m5.curTick()} cycles={cycles}")

    if "SIM_EXIT" in cause:
        sys.exit(code)
    sys.exit(2)


if __name__ == "__m5_main__":
    main()
