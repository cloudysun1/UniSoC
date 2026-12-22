from m5.params import *
from m5.proxy import *
from m5.objects.Device import BasicPioDevice


class SocPeriphDevice(BasicPioDevice):
    type = 'SocPeriphDevice'
    cxx_header = "mem/soc_noc/soc_periph_device.hh"
    cxx_class = 'gem5::SocPeriphDevice'

    pio_addr = 0x40600000
    pio_latency = '1ns'
    pio_size = Param.Addr(0x00001000, "Size of UART/SimCtrl MMIO aperture")
    soc_clock_period_ns = Param.Unsigned(1, "SoC clock period in ns")
    cpu_reset_cycles = Param.Cycles(0, "Cold boot hold for CPU cache initialization")
    write_extra_cycles = Param.Cycles(0, "Additional MMIO write completion delay")
