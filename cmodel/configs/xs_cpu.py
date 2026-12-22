"""Shared XS-GEM5 calibration for the isolated CPU and the SoC."""

from m5.objects import SocPeriphDevice, TreePLRURP, XSDRRIPRP, LayerBandwidthConfig, NULL
import soc_arch_params as arch
from common import MemConfig
from common.xiangshan import build_xiangshan_system, xiangshan_system_init
from example.kmhv3 import setKmhV3Params


def build_cpu_system():
    args = xiangshan_system_init()

    # Align platform parameters to configs/soc_arch.yaml (XiangShan Kunminghu V3 DefaultConfig)
    args.external_memory_system = False
    args.num_cpus = arch.CPU_CONFIG["num_cores"]
    args.cacheline_size = arch.CPU_CONFIG["cacheline_bytes"]
    args.cpu_clock = f"{arch.SOC_CLOCK_HZ}Hz"
    args.sys_clock = args.cpu_clock
    args.mem_size = f"{arch.DRAM_SIZE}B"
    args.mem_type = "SimpleMemory"

    args.caches = True
    args.l2cache = True
    args.l3cache = True
    args.no_l3cache = False
    # The slice wrapper's inner XBar cannot forward inter-core snoops.
    # Use KMH's four-slice classic path when peer L2s are present.
    args.classic_l2 = args.num_cpus > 1

    args.l1i_size = arch.CPU_CONFIG["l1i_size"]
    args.l1i_assoc = arch.CPU_CONFIG["l1i_assoc"]
    args.l1d_size = arch.CPU_CONFIG["l1d_size"]
    args.l1d_assoc = arch.CPU_CONFIG["l1d_assoc"]
    args.l2_size = arch.CPU_CONFIG["l2_size"]
    args.l2_assoc = arch.CPU_CONFIG["l2_assoc"]
    args.l2_slices = 4
    args.l3_size = arch.CPU_CONFIG["l3_size"]
    args.l3_assoc = arch.CPU_CONFIG["l3_assoc"]

    args.bp_type = "DecoupledBPUWithBTB"
    args.kmh_align = True
    args.no_pf = False
    args.l2_wrapper_prefetch_train = not args.classic_l2
    args.cdp_use_dynamic_degree = False
    args.cdp_accuracy_threshold = 0.05
    args.cdp_use_accuracy_dependent_alignment = False
    args.cdp_use_sv48 = True

    args.enable_difftest = False
    args.functional_tlb = False
    args.enable_riscv_vector = True
    args.enable_fdip = True
    if args.rob_total_entry is not None and args.rob_total_entry != arch.CPU_CONFIG["rob_size"]:
        raise ValueError("Set cpu.rob_size in the paired architecture instead")
    args.rob_total_entry = arch.CPU_CONFIG["rob_size"]

    # Prevent build_xiangshan_system() from instantiating a default DRAM controller on membus
    orig_config_mem = MemConfig.config_mem
    MemConfig.config_mem = lambda options, sys_obj: None
    try:
        system = build_xiangshan_system(args)
    finally:
        MemConfig.config_mem = orig_config_mem

    # Apply the SoC parameters after the upstream preset resets L1 sizes and widths.
    # Upstream classic KMH preset still writes the removed "slice_num".
    # Apply just its L2 block locally with the current num_slices parameter.
    args.l2cache = not args.classic_l2
    setKmhV3Params(args, system)
    args.l2cache = True
    if args.classic_l2:
        for cache, bus in zip(system.l2_caches, system.tol2bus_list):
            cache.num_slices = args.l2_slices
            cache.wpu = NULL
            cache.do_fast_writeline = True
            cache.prefetch_can_offload = False
            cache.replacement_policy = XSDRRIPRP(mode=2)
            bus.forward_latency = 0
            bus.hint_wakeup_ahead_cycles = 1
            bus.layer_bandwidth_configs = [
                LayerBandwidthConfig(direction="req", port_index=0, max_per_cycle=2),
                LayerBandwidthConfig(direction="resp", port_index=1, max_per_cycle=2),
            ]
    # Both RTL wrappers toggle rtc_clk_r every 50 SoC cycles.
    system.rtc.frequency = f"{arch.SOC_CLOCK_HZ // 100}Hz"

    config = arch.CPU_CONFIG
    for idx, core in enumerate(system.cpu):
        core.decodeWidth = config["decode_width"]
        core.renameWidth = config["rename_width"]
        core.commitWidth = config["commit_width"]
        core.LQEntries = config["lq_size"]
        core.SQEntries = config["sq_size"]
        core.icache.size = args.l1i_size
        core.dcache.size = args.l1d_size
        core.icache.replacement_policy = TreePLRURP(num_leaves=args.l1i_assoc)
        # CoupledL2 is inclusive. Classic gem5 may silently drop a clean
        # L2 victim while L1 still holds it. Return clean L1D victims to
        # approximate the missing data path into the exclusive LLC.
        core.dcache.writeback_clean = True
        caches = ([system.l2_caches[idx]] if args.classic_l2 else
                  [bank.inner_cache for bank in system.l2_wrappers[idx].slices])
        for cache in caches:
            cache.replacement_policy.num_sets = int(cache.size) // (
                args.l2_assoc * config["cacheline_bytes"]
            )
            cache.replacement_policy.num_ways = args.l2_assoc

    system.l3.replacement_policy = TreePLRURP(num_leaves=args.l3_assoc)
    # Effective delays in cycles, calibrated against Vcpu_only_top.
    # L3 data latency also affects contention in the classic cache model.
    for bus in system.tol2bus_list:
        bus.response_latency = 3
    system.l3.data_latency = 2
    system.l3.response_latency = 2

    # Aggregate CPU-side OpenNCB delay, in CPU cycles.
    system.membus.width = arch.NOC_FLIT_DATA_BYTES
    system.membus.frontend_latency = 0
    system.membus.forward_latency = 7
    system.membus.response_latency = 8
    system.membus.snoop_response_latency = 1
    # Each OpenLLC bank resets one set per cycle, in parallel. Collapse
    # that sweep into a single wake-up event before the first fetch.
    reset_sets = int(system.l3.size) // (
        int(system.l3.num_slices) * args.l3_assoc * args.cacheline_size
    )
    # Effective CPU MMIO round-trip overhead measured with fenced reads
    # and writes. The mesh, when present, adds its own transport latency.
    system.soc_periph = SocPeriphDevice(
        clk_domain=system.clk_domain,
        pio_addr=arch.UART_BASE,
        pio_size=arch.UART_SIZE,
        pio_latency=f"{7 * arch.SOC_CLOCK_PERIOD_NS}ns",
        write_extra_cycles=22,
        cpu_reset_cycles=reset_sets,
        soc_clock_period_ns=arch.SOC_CLOCK_PERIOD_NS,
    )
    return system
