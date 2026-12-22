#include "dev/vortex_simx/vortex_simx_device.hh"

#include <dlfcn.h>

#include <cstring>
#include <cstdlib>
#include <fstream>

#include "base/logging.hh"
#include "mem/packet_access.hh"
#include "mem/physical.hh"

namespace gem5
{

VortexSimXDevice::VortexSimXDevice(const VortexSimXDeviceParams &p)
    : BasicPioDevice(p, p.pio_size),
      dmaPort(p.name + ".dma", *this),
      libPath(p.library),
      dramBase(p.dram_base),
      dramSize(p.dram_size),
      cpuBin(p.cpu_bin),
      cpuLoadAddr(p.cpu_load_addr),
      gpuBin(p.gpu_bin),
      gpuLoadAddr(p.gpu_load_addr),
      requestorId(p.system->getRequestorId(this)),
      // soc_noc_fifo has no write-to-read bypass. Sample the NI before
      // SimX submits this edge's beat. Equal-priority gem5 events can
      // otherwise alternate order from one cycle to the next.
      tickEvent([this] { tick(); }, p.name + ".tick", false,
                Event::Default_Pri + 1),
      stats(this)
{
    dcrShadow.fill(0);
}

VortexSimXDevice::~VortexSimXDevice()
{
    if (vxHandle && fnDestroy) {
        fnDestroy(vxHandle);
        vxHandle = nullptr;
    }
    if (dlHandle) {
        dlclose(dlHandle);
        dlHandle = nullptr;
    }
}

VortexSimXDevice::VortexStats::VortexStats(statistics::Group *parent)
    : statistics::Group(parent),
      ADD_STAT(gpuActiveCycles, statistics::units::Cycle::get(),
               "Vortex GPU active execution cycles"),
      ADD_STAT(gpuLaunches, statistics::units::Count::get(),
               "Number of Vortex GPU kernel launches"),
      ADD_STAT(dmaReads, statistics::units::Count::get(),
               "Vortex GPU 32B AXI read requests issued to NoC"),
      ADD_STAT(dmaWrites, statistics::units::Count::get(),
               "Vortex GPU 32B AXI write requests issued to NoC")
{
}

Port &
VortexSimXDevice::getPort(const std::string &if_name, PortID idx)
{
    if (if_name == "dma") {
        return dmaPort;
    }
    return BasicPioDevice::getPort(if_name, idx);
}

void
VortexSimXDevice::init()
{
    BasicPioDevice::init();
    if (!dmaPort.isConnected()) {
        fatal("VortexSimXDevice dma port must be connected.\n");
    }
}

void
VortexSimXDevice::startup()
{
    if (libPath.empty()) {
        fatal("VortexSimXDevice requires 'library' parameter pointing to libvortex_soc_simx.so\n");
    }

    dlHandle = dlopen(libPath.c_str(), RTLD_NOW | RTLD_LOCAL);
    if (!dlHandle) {
        fatal("Failed to dlopen %s: %s\n", libPath.c_str(), dlerror());
    }

    auto resolve = [&](const char *sym) -> void * {
        void *p = dlsym(dlHandle, sym);
        if (!p) {
            fatal("Failed to resolve symbol %s in %s: %s\n",
                  sym, libPath.c_str(), dlerror());
        }
        return p;
    };

    fnCreate  = reinterpret_cast<create_fn_t>(resolve("vx_soc_create_axi"));
    fnDestroy = reinterpret_cast<destroy_fn_t>(resolve("vx_soc_destroy"));
    fnReset   = reinterpret_cast<reset_fn_t>(resolve("vx_soc_reset"));
    fnDcrWr   = reinterpret_cast<dcr_wr_fn_t>(resolve("vx_soc_dcr_write"));
    fnStart   = reinterpret_cast<start_fn_t>(resolve("vx_soc_start"));
    fnTick    = reinterpret_cast<tick_fn_t>(resolve("vx_soc_tick"));
    fnBusy    = reinterpret_cast<busy_fn_t>(resolve("vx_soc_busy"));
    fnMemRsp  = reinterpret_cast<mem_rsp_fn_t>(resolve("vx_soc_mem_rsp"));

    // Locate the host backing pointer for Shared DRAM [dramBase, dramBase + dramSize)
    uint8_t *dram_host_ptr = nullptr;
    for (const auto &entry : sys->getPhysMem().getBackingStore()) {
        if (entry.range.start() <= dramBase &&
            entry.range.end() >= dramBase + dramSize) {
            dram_host_ptr = entry.pmem + (dramBase - entry.range.start());
            break;
        }
    }
    if (!dram_host_ptr) {
        fatal("VortexSimXDevice: could not locate backing store for DRAM [0x%llx, 0x%llx)\n",
              (unsigned long long)dramBase, (unsigned long long)(dramBase + dramSize));
    }

    auto loadBinary = [&](const std::string &path, Addr addr, const char *label) {
        if (path.empty()) {
            return;
        }
        std::ifstream ifs(path, std::ios::binary | std::ios::ate);
        if (!ifs.is_open()) {
            fatal("VortexSimXDevice: failed to open %s binary '%s'\n", label, path.c_str());
        }
        const std::streamsize fsize = ifs.tellg();
        ifs.seekg(0, std::ios::beg);
        if (fsize < 0 || addr < dramBase ||
            (addr - dramBase) + static_cast<uint64_t>(fsize) > dramSize) {
            fatal("VortexSimXDevice: %s binary '%s' (size %lld) out of DRAM bounds at 0x%llx\n",
                  label, path.c_str(), (long long)fsize, (unsigned long long)addr);
        }
        if (fsize > 0 && !ifs.read(reinterpret_cast<char *>(dram_host_ptr + (addr - dramBase)), fsize)) {
            fatal("VortexSimXDevice: failed reading %s binary '%s'\n", label, path.c_str());
        }
        inform("VortexSimXDevice: preloaded %s binary '%s' (%lld bytes) at 0x%llx\n",
               label, path.c_str(), (long long)fsize, (unsigned long long)addr);
    };

    loadBinary(cpuBin, cpuLoadAddr, "CPU");
    loadBinary(gpuBin, gpuLoadAddr, "GPU");

    vxHandle = fnCreate(dramBase, dramSize, dram_host_ptr,
                        &VortexSimXDevice::memReqCallback, this);
    if (!vxHandle) {
        fatal("vx_soc_create returned null\n");
    }
}

bool
VortexSimXDevice::memReqCallback(void *ctx, uint64_t id, uint64_t addr,
                                 uint8_t write, uint32_t mask, const uint8_t *data)
{
    return static_cast<VortexSimXDevice *>(ctx)->sendBeat(id,addr,write,mask,data);
}

bool
VortexSimXDevice::sendBeat(uint64_t id, uint64_t addr, uint8_t write,
                          uint32_t mask, const uint8_t *data)
{
    if (dmaRetry)
        return false;
    panic_if(addr % 32, "Unaligned Vortex AXI address");
    if (addr < dramBase || addr >= dramBase + dramSize) {
        uint8_t zero[32]{};
        fnMemRsp(vxHandle, id, write ? nullptr : zero);
        return true;
    }
    auto req = std::make_shared<Request>(addr, 32, Request::Flags{}, requestorId);
    auto pkt = std::make_unique<Packet>(req, write ? MemCmd::WriteReq : MemCmd::ReadReq);
    pkt->allocate();
    if (write) {
        pkt->setData(data);
        std::vector<bool> enable(32);
        for (unsigned j=0; j<32; ++j)
            enable[j] = (mask >> j) & 1;
        req->setByteEnable(enable);
    }
    if (!dmaPort.sendTimingReq(pkt.get())) {
        dmaRetry = true;
        return false;
    }
    if (write) stats.dmaWrites++;
    else stats.dmaReads++;
    inflightDma.emplace(pkt.release(), id);
    return true;
}

bool
VortexSimXDevice::onDmaTimingResp(PacketPtr pkt)
{
    const auto it = inflightDma.find(pkt);
    panic_if(it == inflightDma.end(), "Unmatched AXI completion");
    fnMemRsp(vxHandle, it->second, pkt->isWrite() ? nullptr : pkt->getConstPtr<uint8_t>());
    inflightDma.erase(it);
    delete pkt;
    return true;
}

bool
VortexSimXDevice::DmaMasterPort::recvTimingResp(PacketPtr pkt)
{
    return dev.onDmaTimingResp(pkt);
}

void
VortexSimXDevice::DmaMasterPort::recvReqRetry()
{
    dev.dmaRetry = false;
    // The SimX adapter holds the unaccepted beat until the next GPU edge.
}

void
VortexSimXDevice::tick()
{
    if (!busy) {
        return;
    }
    gpuCycles++;
    stats.gpuActiveCycles++;
    int still = fnTick(vxHandle);
    if (still || !inflightDma.empty()) {
        schedule(tickEvent, nextCycle());
    } else {
        busy = false;
        done = true;
    }
}

Tick
VortexSimXDevice::read(PacketPtr pkt)
{
    const Addr offset = pkt->getAddr() - pioAddr;
    const unsigned size = pkt->getSize();
    uint64_t val = 0;

    if ((offset & ~0x7ULL) == 0x0000ULL) {
        val = swReset ? 2ULL : 0ULL;
    } else if ((offset & ~0x7ULL) == 0x0008ULL) {
        val = (launched ? 4ULL : 0ULL) | (done ? 2ULL : 0ULL) | (busy ? 1ULL : 0ULL);
    } else if ((offset & ~0x7ULL) == 0x0010ULL) {
        val = gpuCycles;
    } else if ((offset & ~0x7ULL) == 0x0018ULL) {
        val = irqEn ? 1ULL : 0ULL;
    } else if (offset >= 0x1000ULL && offset < 0x2000ULL) {
        uint32_t dcr_lo = static_cast<uint32_t>(((offset - 0x1000ULL) & ~0x7ULL) >> 2);
        uint32_t lo = (dcr_lo < 64) ? dcrShadow[dcr_lo] : 0;
        uint32_t hi = (dcr_lo + 1 < 64) ? dcrShadow[dcr_lo + 1] : 0;
        val = (uint64_t(hi) << 32) | lo;
    }

    const unsigned shift = static_cast<unsigned>(offset & 0x7ULL);
    uint64_t shifted = val >> (shift * 8);
    if (size == 1)      pkt->setLE<uint8_t>(static_cast<uint8_t>(shifted));
    else if (size == 2) pkt->setLE<uint16_t>(static_cast<uint16_t>(shifted));
    else if (size == 4) pkt->setLE<uint32_t>(static_cast<uint32_t>(shifted));
    else if (size == 8) pkt->setLE<uint64_t>(shifted);
    else std::memset(pkt->getPtr<uint8_t>(), 0, size);

    pkt->makeResponse();
    // Fenced probe 16 isolates the host read completion delay from
    // the following writes. Sample register data before this delay.
    static const bool profile = std::getenv("XS_SOC_MMIO_SERVICE");
    return pioDelay + (profile ? cyclesToTicks(Cycles(16)) : 0);
}

Tick
VortexSimXDevice::write(PacketPtr pkt)
{
    const Addr offset = pkt->getAddr() - pioAddr;
    const unsigned size = pkt->getSize();
    uint64_t val = 0;

    if (size == 1)      val = pkt->getLE<uint8_t>();
    else if (size == 2) val = pkt->getLE<uint16_t>();
    else if (size == 4) val = pkt->getLE<uint32_t>();
    else if (size == 8) val = pkt->getLE<uint64_t>();

    if (offset == 0x0000ULL) {
        swReset = (val & 2ULL) != 0;
        if (swReset) {
            fnReset(vxHandle);
            busy = false;
        } else if ((val & 1ULL) && !busy) {
            busy = true;
            done = false;
            launched = true;
            gpuCycles = 0;
            stats.gpuLaunches++;
            fnStart(vxHandle);
            if (!tickEvent.scheduled()) {
                schedule(tickEvent, nextCycle());
            }
        }
    } else if (offset == 0x0018ULL) {
        irqEn = (val & 1ULL) != 0;
    } else if (offset >= 0x1000ULL && offset < 0x2000ULL) {
        uint32_t dcr_idx = static_cast<uint32_t>((offset - 0x1000ULL) >> 2);
        uint32_t wval32 = static_cast<uint32_t>(val & 0xFFFFFFFFULL);
        fnDcrWr(vxHandle, dcr_idx, wval32);
        if (dcr_idx < 64) {
            dcrShadow[dcr_idx] = wval32;
        }
    }

    pkt->makeResponse();
    // Host-side non-cacheable write completion, measured by fenced probe 16.
    // This is not GPU execution time; the device sees the request now.
    static const bool profile = std::getenv("XS_SOC_MMIO_SERVICE");
    if (profile && (offset == 0 || (offset >= 0x1000 && offset < 0x2000)))
        return pioDelay + cyclesToTicks(Cycles(offset == 0 ? 64 : 41));
    return pioDelay;
}

} // namespace gem5
