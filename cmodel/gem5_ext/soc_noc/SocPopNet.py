from m5.params import *
from m5.proxy import Parent
from m5.objects.ClockedObject import ClockedObject


class SocPopNet(ClockedObject):
    type = 'SocPopNet'
    cxx_header = "mem/soc_noc/soc_popnet.hh"
    cxx_class = 'gem5::SocPopNet'

    # Initiator ports (masters connect to these ResponsePorts)
    xs_mem_port     = ResponsePort("XiangShan CPU memory port at Node (0,0)")
    xs_pio_port     = ResponsePort("XiangShan CPU peripheral MMIO port at Node (0,0)")
    vortex_mem_port = ResponsePort("Vortex GPU memory port at Node (1,0)")

    # Target ports (slaves connect to these RequestPorts)
    vortex_pio_port = RequestPort("Vortex GPU MMIO port at Node (1,0)")
    periph_port     = RequestPort("SoC peripheral port at Node (0,1)")
    dram_port       = RequestPort("Shared DRAM controller port at Node (1,1)")

    # The port contract stays stable. All timing traffic uses embedded PopNet.
    system = Param.System(Parent.any, "Backing store for AXI DRAM")
    memory_library = Param.String("", "Fast or RTL DDR4 engine (empty for legacy)")
    memory_signature = Param.String("", "Expected DDR configuration digest")
    popnet_library = Param.String("Path to libpopnet_soc.so")
    cols = Param.Unsigned(2, "Physical routers per row")
    rows = Param.Unsigned(2, "Physical router rows")
    vcs = Param.Unsigned(2, "Dedicated virtual channels per directed link, total")
    y_first = Param.Bool(False, "Route along Y before X")
    router_bits = Param.Unsigned(396, "Router flit payload bits including packed AXI metadata")
    combine_rcva = Param.Bool(True, "Combine routing and VC allocation")
    dram_latency = Param.Unsigned(20, "No-response write retirement latency")
    fifo_depth = Param.Unsigned(8, "Router input FIFO depth in flits")
    flit_bytes = Param.Unsigned(32, "Flit payload width in bytes (256-bit)")
    dram_base  = Param.Addr(0x80000000, "DRAM base physical address")
    dram_size  = Param.Addr(0x20000000, "DRAM size in bytes")
    vortex_mmio_base = Param.Addr(0x50010000, "Vortex MMIO base address")
    vortex_mmio_size = Param.Addr(0x00010000, "Vortex MMIO size in bytes")
    noc_perf_base    = Param.Addr(0x50000000, "NoC telemetry MMIO base address")
    noc_perf_size    = Param.Addr(0x00001000, "NoC telemetry MMIO size in bytes")
    uart_base        = Param.Addr(0x40600000, "UART/SimCtrl MMIO base address")
    uart_size        = Param.Addr(0x00001000, "UART/SimCtrl MMIO size in bytes")
