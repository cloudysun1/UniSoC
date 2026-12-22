from m5.params import *
from m5.objects.Device import BasicPioDevice


class VortexSimXDevice(BasicPioDevice):
    type = 'VortexSimXDevice'
    cxx_header = "dev/vortex_simx/vortex_simx_device.hh"
    cxx_class = 'gem5::VortexSimXDevice'

    dma = RequestPort("Vortex memory master port to NoC Node (1,0)")
    library = Param.String("", "Path to libvortex_soc_simx.so")
    pio_addr = 0x50010000
    pio_latency = '1ns'
    pio_size = Param.Addr(0x00010000, "Vortex MMIO/DCR aperture size")
    dram_base = Param.Addr(0x80000000, "Shared DRAM base address")
    dram_size = Param.Addr(0x20000000, "Shared DRAM size in bytes")
    cpu_bin = Param.String("", "Optional raw CPU firmware binary to preload into DRAM")
    cpu_load_addr = Param.Addr(0x80000000, "Load address for cpu_bin")
    gpu_bin = Param.String("", "Optional raw GPU kernel binary to preload into DRAM")
    gpu_load_addr = Param.Addr(0x81000000, "Load address for gpu_bin")
