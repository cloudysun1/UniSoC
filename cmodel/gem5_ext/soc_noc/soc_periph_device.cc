#include "mem/soc_noc/soc_periph_device.hh"

#include <cstdio>
#include <cstring>

#include "cpu/base.hh"
#include "cpu/thread_context.hh"
#include "mem/packet_access.hh"
#include "sim/sim_exit.hh"
#include "sim/system.hh"

namespace gem5
{

SocPeriphDevice::SocPeriphDevice(const SocPeriphDeviceParams &p)
    : BasicPioDevice(p, p.pio_size),
      socClockPeriodTicks(p.soc_clock_period_ns * sim_clock::as_int::ns),
      cpuResetCycles(p.cpu_reset_cycles),
      writeExtraCycles(p.write_extra_cycles)
{
}

void
SocPeriphDevice::startup()
{
    BasicPioDevice::startup();
    // SimCtrl holds the CPU during the parallel LLC directory reset.
    // Keep the SoC counter running and skip this on checkpoint resume.
    if (curTick() == 0 && cpuResetCycles != 0) {
        for (auto *tc : sys->threads) {
            if (tc->status() != ThreadContext::Active)
                continue;
            // Hold the O3 pipeline, leaving the architectural context
            // active. A quiesced thread would wake on the first RTC IRQ.
            auto *cpu = tc->getCpuPtr();
            const auto tid = tc->threadId();
            cpu->suspendContext(tid);
            auto *release = new EventFunctionWrapper(
                [cpu, tid] { cpu->activateContext(tid); },
                name() + ".releaseCpu", true);
            schedule(release, clockEdge(cpuResetCycles));
        }
    }
}

Tick
SocPeriphDevice::read(PacketPtr pkt)
{
    const Addr offset = pkt->getAddr() - pioAddr;
    const unsigned size = pkt->getSize();
    uint64_t val = 0;

    if ((offset & ~0x7ULL) == 0x008ULL) {
        // UART_STAT at +0x008: TX FIFO empty (bit 2 = 1)
        val = 0x4ULL;
    } else if ((offset & ~0x7ULL) == 0xFF8ULL) {
        // SOC_CYCLE_COUNT at +0xFF8
        val = static_cast<uint64_t>(curTick() / socClockPeriodTicks);
    }

    const unsigned shift = static_cast<unsigned>(offset & 0x7ULL);
    uint64_t shifted = val >> (shift * 8);
    if (size == 1) {
        pkt->setLE<uint8_t>(static_cast<uint8_t>(shifted));
    } else if (size == 2) {
        pkt->setLE<uint16_t>(static_cast<uint16_t>(shifted));
    } else if (size == 4) {
        pkt->setLE<uint32_t>(static_cast<uint32_t>(shifted));
    } else if (size == 8) {
        pkt->setLE<uint64_t>(shifted);
    } else {
        std::memset(pkt->getPtr<uint8_t>(), 0, size);
    }

    pkt->makeResponse();
    return pioDelay;
}

Tick
SocPeriphDevice::write(PacketPtr pkt)
{
    const Addr offset = pkt->getAddr() - pioAddr;
    const unsigned size = pkt->getSize();
    uint64_t val = 0;

    if (size == 1) {
        val = pkt->getLE<uint8_t>();
    } else if (size == 2) {
        val = pkt->getLE<uint16_t>();
    } else if (size == 4) {
        val = pkt->getLE<uint32_t>();
    } else if (size == 8) {
        val = pkt->getLE<uint64_t>();
    }

    if (offset == 0x004ULL) {
        // UART TX character at +0x004
        std::putchar(static_cast<unsigned char>(val & 0xFF));
        std::fflush(stdout);
    } else if (offset == 0xFF0ULL) {
        // SIM_EXIT at +0xFF0: bit0=1 triggers clean termination with code=(val >> 1)
        if (val & 1ULL) {
            int exit_code = static_cast<int>((val >> 1) & 0x7FFFFFFFULL);
            std::fflush(stdout);
            exitSimLoop("SoC SIM_EXIT", exit_code);
        }
    }

    pkt->makeResponse();
    return pioDelay + cyclesToTicks(writeExtraCycles);
}

} // namespace gem5
