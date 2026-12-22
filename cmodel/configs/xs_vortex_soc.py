"""
Unified XiangShan Kunminghu V3 (DefaultConfig) + Vortex v3.0 SimX + embedded PopNet for the Constellation mesh
gem5 simulation configuration for SoC RTL (rtl/top/soc_top.sv).
"""

import argparse
import hashlib
import os
import sys

SOC_ROOT = "/data/sunhaotian/SoC"
GEM5_ROOT = os.path.join(SOC_ROOT, "third_party/XS-GEM5")
GEM5_CONFIGS = os.path.join(GEM5_ROOT, "configs")
SOC_CONFIGS = os.path.join(SOC_ROOT, "cmodel/configs")

sys.path.insert(0, GEM5_ROOT)
sys.path.insert(0, GEM5_CONFIGS)
sys.path.insert(0, os.path.join(GEM5_CONFIGS, "common"))
sys.path.insert(0, SOC_CONFIGS)

# Parse SoC-specific arguments before xiangshan_system_init() inspects sys.argv
_soc_parser = argparse.ArgumentParser(add_help=False)
_soc_parser.add_argument("--arch-dir", default=SOC_ROOT)
_soc_parser.add_argument("--cpu-bin", required=True, help="Raw RV64 CPU firmware binary")
_soc_parser.add_argument("--gpu-bin", default="", help="Optional raw RV64 GPU kernel binary")
_soc_parser.add_argument("--uart-log", default="", help="Optional path for UART log note")
_soc_parser.add_argument("--max-cycles", type=int, default=5000000, help="Max 1GHz cycles to simulate")
_soc_parser.add_argument("--memory", choices=["fast", "rtl", "legacy"],
                         default=os.getenv("SOC_MEMORY", "fast"))
_soc_parser.add_argument("--stream-training", default="filtered",
                         choices=("observed","first","blocked","tags","filtered"))
_soc_parser.add_argument("--disable-sbuffer-model", action="store_true")
_soc_parser.add_argument("--disable-mmio-service", action="store_true")
_soc_parser.add_argument("--disable-cmo-service", action="store_true")
_soc_args, _remaining_argv = _soc_parser.parse_known_args()
sys.argv = [sys.argv[0], "--generic-rv-cpt", _soc_args.cpu_bin, "--raw-cpt"] + _remaining_argv

import m5
from m5.objects import *
from m5.util import addToPath

addToPath(GEM5_CONFIGS)
addToPath(os.path.join(GEM5_CONFIGS, "common"))

ARCH_DIR = os.path.abspath(_soc_args.arch_dir)
sys.path.insert(0, os.path.join(ARCH_DIR, "cmodel/configs"))
import soc_arch_params as arch
from xs_cpu import build_cpu_system


def main():
    # Allow a ready stash hint to occupy a spare LLC MSHR in the paired SoC.
    if _soc_args.memory != "legacy":
        os.environ["XS_SOC_LLC_ADMISSION"] = "1"
        # Train from the first scalar tag lookup, including misses which
        # cannot claim the data banks or an MSHR until a later replay.
        for key, enabled in (
            ("XS_SOC_FIRST_LOAD", _soc_args.stream_training != "observed"),
            ("XS_SOC_BLOCKED_TRAIN", _soc_args.stream_training in ("blocked","tags","filtered")),
            ("XS_SOC_TAG_TRAIN", _soc_args.stream_training in ("tags","filtered")),
            ("XS_SOC_FILTER_FIRST", _soc_args.stream_training == "filtered"),
            ("XS_SOC_SBUFFER", not _soc_args.disable_sbuffer_model),
            ("XS_SOC_MMIO_SERVICE", not _soc_args.disable_mmio_service),
            ("XS_SOC_PERF_SERVICE", not _soc_args.disable_mmio_service),
        ):
            if enabled:
                os.environ[key] = "1"
            else:
                os.environ.pop(key, None)
        # Incremental L1D CBO.FLUSH service cycles for absent, clean,
        # dirty. Derived only from the independent 256-line probe 09.
        if _soc_args.disable_cmo_service:
            os.environ.pop("XS_SOC_CMO_LATENCY", None)
        else:
            os.environ["XS_SOC_CMO_LATENCY"] = "20,55,64"
    system = build_cpu_system()
    # PBestOffsetPrefetch trains in signed ascending order (XSCache Prefetcher.scala).
    if _soc_args.memory != "legacy":
        # Approximate the four-entry RTL stream TrainFilter with the
        # shared XS-GEM5 composite prefetcher training queue.
        for i, core in enumerate(system.cpu):
            core.dcache.prefetcher.training_buffer_size = 4
            l2 = system.l2_wrappers[i] if len(system.cpu) == 1 else system.l2_caches[i]
            pbop = l2.prefetcher.bop_small
            pbop.offsets = sorted(int(o) for o in pbop.offsets)

    # Configure flat bare-metal binary boot at 0x80000000 (preloaded via VortexSimXDevice backing store)
    system.workload.xiangshan_cpt = True
    system.workload.bootloader = ""
    system.workload.reset_vect = arch.DRAM_BASE
    system.restore_from_gcpt = False
    system.map_to_raw_cpt = False

    # Move legacy platform uartlite off 0x40600000 so SocPeriphDevice owns [0x40600000, 0x40601000)
    system.uartlite.pio_addr = 0x40610000
    if hasattr(system, "bridge"):
        filtered_ranges = [
            r for r in system.bridge.ranges if int(r.start) != arch.UART_BASE
        ]
        filtered_ranges.append(AddrRange(0x40610000, size=0x1000))
        system.bridge.ranges = filtered_ranges

    # Instantiate embedded PopNet for the Constellation mesh (Node 0,0 CPU; Node 1,0 Vortex; Node 0,1 Periph; Node 1,1 DRAM)
    mode = _soc_args.memory
    lib = ""
    digest = ""
    if mode != "legacy":
        lib = os.path.join(ARCH_DIR, "out/memory/base", f"libddr_{mode}.so")
        with open(os.path.join(ARCH_DIR, "rtl/memory/config.json"), "rb") as f:
            digest = hashlib.sha256(f.read()).hexdigest()
    system.soc_noc = SocPopNet(
        memory_library=lib,
        memory_signature=digest,
        clk_domain=system.clk_domain,
        popnet_library=os.path.join(ARCH_DIR, "cmodel/popnet/libpopnet_soc.so"),
        cols=arch.NOC_COLS, rows=arch.NOC_ROWS,
        vcs=arch.NOC_VCS,
        combine_rcva=arch.NOC_COMBINE_RCVA,
        router_bits=arch.NOC_ROUTER_BITS,
        dram_latency=arch.DRAM_LATENCY_CYCLES,
        y_first=arch.NOC_Y_FIRST,
        fifo_depth=arch.NOC_FIFO_DEPTH,
        flit_bytes=arch.NOC_FLIT_DATA_BYTES,
        dram_base=arch.DRAM_BASE,
        dram_size=arch.DRAM_SIZE,
        vortex_mmio_base=arch.VORTEX_MMIO_BASE,
        vortex_mmio_size=arch.VORTEX_MMIO_SIZE,
        noc_perf_base=arch.NOC_PERF_BASE,
        noc_perf_size=arch.NOC_PERF_SIZE,
        uart_base=arch.UART_BASE,
        uart_size=arch.UART_SIZE,
    )

    # Connect XiangShan Host Complex (Node 0,0) -> NoC
    system.membus.mem_side_ports = system.soc_noc.xs_mem_port
    system.membus.mem_side_ports = system.soc_noc.xs_pio_port

    # Instantiate Vortex v3.0 SimX GPGPU Device (Node 1,0)
    vortex_lib = os.path.join(
        ARCH_DIR, "cmodel/gem5_ext/vortex_simx/libvortex_soc_simx.so"
    )
    system.vortex_gpu = VortexSimXDevice(
        clk_domain=system.clk_domain,
        library=vortex_lib,
        pio_addr=arch.VORTEX_MMIO_BASE,
        pio_latency=f"{arch.SOC_CLOCK_PERIOD_NS}ns",
        pio_size=arch.VORTEX_MMIO_SIZE,
        dram_base=arch.DRAM_BASE,
        dram_size=arch.DRAM_SIZE,
        cpu_bin=_soc_args.cpu_bin,
        cpu_load_addr=arch.MEMORY_REGIONS["cpu_fw_base"],
        gpu_bin=_soc_args.gpu_bin,
        gpu_load_addr=arch.MEMORY_REGIONS["gpu_kernel_base"],
    )
    system.vortex_gpu.pio = system.soc_noc.vortex_pio_port
    system.vortex_gpu.dma = system.soc_noc.vortex_mem_port

    # Instantiate Periph Hub: UART + SimCtrl + Cycle Counter (Node 0,1)
    system.soc_periph.pio = system.soc_noc.periph_port

    # SimpleMemory supplies the gem5 backing range and functional accesses.
    # Only legacy mode sends timing requests to this object.
    system.main_dram = SimpleMemory(
        clk_domain=system.clk_domain,
        range=AddrRange(arch.DRAM_BASE, size=arch.DRAM_SIZE),
        latency=f"{arch.DRAM_LATENCY_CYCLES}ns" if mode=="legacy" else "0ns",
        bandwidth=f"{arch.DRAM_BANDWIDTH_GBPS}GB/s",
    )
    system.main_dram.port = system.soc_noc.dram_port

    root = Root(full_system=True, system=system)
    m5.instantiate()

    ticks_per_cycle = arch.SOC_CLOCK_PERIOD_NS * 1000
    max_ticks = int(_soc_args.max_cycles) * ticks_per_cycle
    print(f"[XS-Vortex-SoC] Starting simulation (max_cycles={_soc_args.max_cycles})")
    exit_event = m5.simulate(max_ticks)
    m5.stats.dump()

    cause = exit_event.getCause()
    code = exit_event.getCode()
    cycles = int(m5.curTick() // ticks_per_cycle)
    print(f"[GEM5_EXIT] cause='{cause}' code={code} ticks={m5.curTick()} cycles={cycles}")

    if "SIM_EXIT" in cause:
        sys.exit(code)
    sys.exit(2)


if __name__ == "__m5_main__":
    main()
