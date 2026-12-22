#include "mem/soc_noc/soc_popnet.hh"

#include "mem/soc_noc/traffic.hh"
#include <algorithm>
#include <cstring>
#include <cstdlib>
#include <dlfcn.h>

#include "base/logging.hh"
#include "mem/packet_access.hh"
#include "mem/physical.hh"
#include "sim/system.hh"

namespace gem5
{

static SocTraffic traffic;

SocPopNet::SocPopNet(const SocPopNetParams &p)
    : ClockedObject(p),
      xsMemPort(p.name + ".xs_mem_port", *this, MST_XS_MEM),
      xsPioPort(p.name + ".xs_pio_port", *this, MST_XS_PIO),
      vortexMemPort(p.name + ".vortex_mem_port", *this, MST_VORTEX),
      vortexPioPort(p.name + ".vortex_pio_port", *this, SLV_VORTEX_PIO),
      periphPort(p.name + ".periph_port", *this, SLV_PERIPH),
      dramPort(p.name + ".dram_port", *this, SLV_DRAM),
      flitBytes(p.flit_bytes),
      dramLatency(p.dram_latency),
      dramBase(p.dram_base),
      dramSize(p.dram_size),
      vortexMmioBase(p.vortex_mmio_base),
      vortexMmioSize(p.vortex_mmio_size),
      nocPerfBase(p.noc_perf_base),
      nocPerfSize(p.noc_perf_size),
      uartBase(p.uart_base),
      uartSize(p.uart_size),
      tickEvent([this] { tick(); }, p.name + ".tick"),
      stats(this)
{
    // Retain the library for the simulator lifetime, like the SimX bridge.
    void *lib = dlopen(p.popnet_library.c_str(), RTLD_NOW | RTLD_LOCAL);
    fatal_if(!lib, "Cannot load PopNet: %s", dlerror());
    auto create = reinterpret_cast<CreatePopNetwork>(dlsym(lib, "popnet_create"));
    fatal_if(!create, "Missing popnet_create in %s", p.popnet_library);
    network.reset(create(p.fifo_depth, p.vcs, p.y_first, p.router_bits,
                         p.combine_rcva, p.cols, p.rows));
    fatal_if(!network, "Invalid PopNet configuration or duplicate instance");
    inform("Embedded PopNet: %ux%u, %s, %u VCs, depth %u, %u bits, combineRCVA=%d",
           p.cols, p.rows, p.y_first ? "YX" : "XY", p.vcs, p.fifo_depth, p.router_bits, p.combine_rcva);
    mstReqRetry.fill(false);
    mstRespRetry.fill(false);
    slvReqRetry.fill(false);
}

SocPopNet::NocStats::NocStats(statistics::Group *parent)
    : statistics::Group(parent),
      ADD_STAT(vnReqFlits, statistics::units::Count::get(),
               "Terminal flits accepted on VN_REQ per logical node"),
      ADD_STAT(vnRspFlits, statistics::units::Count::get(),
               "Terminal flits accepted on VN_RSP per logical node"),
      ADD_STAT(stallCycles, statistics::units::Count::get(),
               "Blocked injection terminal-cycles per node"),
      ADD_STAT(pktInjected, statistics::units::Count::get(),
               "Packets injected locally per logical node"),
      ADD_STAT(memReads, statistics::units::Count::get(),
               "DRAM read requests served via Node (1,1)"),
      ADD_STAT(memWrites, statistics::units::Count::get(),
               "DRAM write requests served via Node (1,1)")
{
    vnReqFlits.init(NUM_LOGICAL_NODES);
    vnRspFlits.init(NUM_LOGICAL_NODES);
    stallCycles.init(NUM_LOGICAL_NODES);
    pktInjected.init(NUM_LOGICAL_NODES);
}

Port &
SocPopNet::getPort(const std::string &if_name, PortID idx)
{
    if (if_name == "xs_mem_port") {
        return xsMemPort;
    } else if (if_name == "xs_pio_port") {
        return xsPioPort;
    } else if (if_name == "vortex_mem_port") {
        return vortexMemPort;
    } else if (if_name == "vortex_pio_port") {
        return vortexPioPort;
    } else if (if_name == "periph_port") {
        return periphPort;
    } else if (if_name == "dram_port") {
        return dramPort;
    }
    return ClockedObject::getPort(if_name, idx);
}

void
SocPopNet::init()
{
    if (!xsMemPort.isConnected() || !xsPioPort.isConnected() ||
        !vortexMemPort.isConnected() || !vortexPioPort.isConnected() ||
        !periphPort.isConnected() || !dramPort.isConnected()) {
        fatal("All 6 ports of SocPopNet must be connected.\n");
    }
    xsMemPort.sendRangeChange();
    xsPioPort.sendRangeChange();
    vortexMemPort.sendRangeChange();
}

void
SocPopNet::startup()
{
    const auto &p = static_cast<const SocPopNetParams &>(params());
    if (p.memory_library.empty()) return;
    void *lib = dlopen(p.memory_library.c_str(), RTLD_NOW | RTLD_LOCAL);
    fatal_if(!lib, "DDR4 load failed: %s", dlerror());
    auto create = reinterpret_cast<NewDDR>(dlsym(lib, "create_ddr"));
    fatal_if(!create, "DDR4 library has no create_ddr");
    for (const auto &e : p.system->getPhysMem().getBackingStore()) {
        if (e.range.start() <= dramBase && e.range.end() >= dramBase + dramSize) {
            ddr.reset(create(e.pmem + (dramBase - e.range.start())));
            break;
        }
    }
    fatal_if(!ddr || p.memory_signature != ddr->signature(),
             "Missing or stale DDR4 controller. Rebuild memory.");
    // slvReqOutQ is the EgressUnit flow-through slot at the DRAM
    // endpoint. soc_axi_ni_slv drives AXI combinationally from this slot.
    network->externalEgress(2 + SLV_DRAM);
    inform("DDR4 controller: %s, signature=%s", p.memory_library, p.memory_signature);
    scheduleIfActive();
}

void
SocPopNet::stepMemory()
{
    auto &q = slvReqOutQ[SLV_DRAM];
    auto &rd = slvRspFlitQ[SLV_DRAM];
    DDRInput in;
    // The clock bridge samples output occupancy before this edge's
    // packetizer handshake, even if a response is consumed on this edge.
    in.rready = readSlotFree;
    in.bready = writeSlotFree;
    if (!q.empty()) {
        const auto &f = q.front();
        const auto pkt = f.pkt;
        const unsigned size = pkt->getSize();
        panic_if(!size || size > 64 || (size & (size-1)) ||
                 (pkt->getAddr() % size) || pkt->isRead() == pkt->isWrite() ||
                 pkt->isLLSC(), "Unsupported DDR transaction: %s", pkt->print());
        in.addr = pkt->getAddr();
        in.id = ((f.mst_idx == MST_VORTEX) << 16) | (nextId & 0xffff);
        in.len = (size-1) / 32;
        in.size = size >= 32 ? 5 : __builtin_ctz(size);
        in.ar = f.head && pkt->isRead();
        in.aw = f.head && pkt->isWrite();
        in.w = !f.head;
        in.last = f.tail;
        if (in.w) {
            for (unsigned j=0; j<32 && writeBeat*32+j<size; ++j) {
                const unsigned k = writeBeat*32+j;
                const unsigned b = (in.addr & 31) + j;
                if (!pkt->isMaskedWrite() || pkt->req->getByteEnable()[k])
                    in.strb |= 1u << b;
                in.data[b] = pkt->getConstPtr<uint8_t>()[k];
            }
        }
    }
    const auto out = ddr->step(in);
    if ((in.ar && out.arready) || (in.aw && out.awready)) {
        const auto &f = q.front();
        panic_if(!ddrPackets.emplace(in.id, DDRPacket{f.pkt, f.mst_idx, 0}).second,
                 "AXI ID collision");
        traffic.record(curTick()/clockPeriod(), 'M', f.mst_idx == MST_VORTEX,
                       in.aw, in.addr, in.len+1, in.id);
        static const char *originPath = std::getenv("SOC_ORIGIN");
        if (originPath && f.mst_idx == MST_XS_MEM && in.ar) {
            static auto *origin = std::fopen(originPath, "w");
            panic_if(!origin, "Cannot open SOC_ORIGIN");
            std::fprintf(origin, "%llu,%llx,%s,%u,%u\n",
                (unsigned long long)(curTick()/clockPeriod()),
                (unsigned long long)in.addr, f.pkt->cmdString().c_str(),
                unsigned(f.pkt->getPFSource()),
                f.pkt->req->hasXsMetadata() ?
                    unsigned(f.pkt->req->getXsMetadata().prefetchSource) : 0u);
        }
        ++nextId;
        if (in.ar) {
            ++memReadReqs;
            stats.memReads++;
            ++dramInflightReads;
        } else {
            ++memWriteReqs;
            stats.memWrites++;
            ++dramInflightWrites;
            writeBeat = 0;
        }
        q.pop_front();
    } else if (in.w && out.wready) {
        ++writeBeat;
        q.pop_front();
    }
    auto deliver = [&](unsigned id, bool write, bool last) {
        auto it = ddrPackets.find(id);
        panic_if(it == ddrPackets.end(), "Unknown AXI response");
        auto &meta = it->second;
        auto pkt = meta.pkt;
        panic_if(write != pkt->isWrite(), "Unexpected AXI channel");
        Flit f;
        f.mst_idx = meta.master;
        f.slv_idx = SLV_DRAM;
        f.is_rsp = true;
        f.pkt = pkt->needsResponse() ? pkt : nullptr;
        if (!write) {
            panic_if(last != (meta.beat == (pkt->getSize()-1)/32),
                     "Incorrect AXI burst length");
            if (!meta.beat) {
                f.head = true;
                rd.push_back(f);
            }
            std::memcpy(pkt->getPtr<uint8_t>() + 32*meta.beat++,
                        out.data + (pkt->getAddr() & 31),
                        std::min<unsigned>(32, pkt->getSize()));
        }
        f.head = write;
        f.tail = last;
        (write ? dramWriteRespQ : rd).push_back(f);
        if (last) {
            traffic.record(curTick()/clockPeriod(), 'D', meta.master == MST_VORTEX,
                           write, 0, 0, id);
            if (f.pkt) pkt->makeResponse();
            else delete pkt;
            ddrPackets.erase(it);
        }
    };
    if (out.r && in.rready) deliver(out.rid, false, out.last);
    if (out.b && in.bready) deliver(out.bid, true, true);
}

SocPopNet::SlaveNode
SocPopNet::routeAddr(Addr addr) const
{
    if (addr >= dramBase && addr < dramBase + dramSize)
        return SLV_DRAM;
    if (addr >= vortexMmioBase && addr < vortexMmioBase + vortexMmioSize)
        return SLV_VORTEX_PIO;
    return SLV_PERIPH;
}

unsigned
SocPopNet::reqFlitCount(const PacketPtr pkt) const
{
    if (pkt->isRead() || !pkt->hasData()) {
        return 1;
    }
    unsigned beats = (pkt->getSize() + flitBytes - 1) / flitBytes;
    if (beats == 0) beats = 1;
    return 1 + beats;
}

unsigned
SocPopNet::rspFlitCount(const PacketPtr pkt) const
{
    if (pkt->isRead()) {
        unsigned beats = (pkt->getSize() + flitBytes - 1) / flitBytes;
        if (beats == 0) beats = 1;
        return 1 + beats;
    }
    return 1;
}

uint64_t
SocPopNet::readPerfReg64(Addr addr) const
{
    Addr off = (addr - nocPerfBase) & ~0x7ULL;
    if (off < 0x080ULL) {
        int r = static_cast<int>(off >> 5);
        int field = static_cast<int>((off >> 3) & 0x3);
        if (r >= 0 && r < NUM_LOGICAL_NODES) {
            const auto &rt = counters[r];
            switch (field) {
                case 0: return rt.requests;
                case 1: return rt.responses;
                case 2: return rt.blocked;
                case 3: return rt.injected;
            }
        }
    } else if (off == 0x100ULL) {
        return memReadReqs;
    } else if (off == 0x108ULL) {
        return memWriteReqs;
    }
    return 0;
}

void
SocPopNet::handlePerfMmio(PacketPtr pkt)
{
    if (pkt->isRead()) {
        uint64_t val = readPerfReg64(pkt->getAddr());
        unsigned shift = static_cast<unsigned>(pkt->getAddr() & 0x7ULL);
        uint64_t shifted = val >> (shift * 8);
        unsigned sz = pkt->getSize();
        if (sz == 1)      pkt->setLE<uint8_t>(static_cast<uint8_t>(shifted));
        else if (sz == 2) pkt->setLE<uint16_t>(static_cast<uint16_t>(shifted));
        else if (sz == 4) pkt->setLE<uint32_t>(static_cast<uint32_t>(shifted));
        else if (sz == 8) pkt->setLE<uint64_t>(shifted);
        else std::memset(pkt->getPtr<uint8_t>(), 0, sz);
    }
    pkt->makeResponse();
}

bool
SocPopNet::canEnqueue(unsigned m, unsigned beats) const
{
    // The two OpenNCB bridges have separate transaction tables.
    if ((m == MST_XS_MEM && outstanding[m] >= 64) ||
        (m == MST_XS_PIO && outstanding[m] >= 32))
        return false;
    const auto &port = ni[m == MST_VORTEX];
    return beats ? port.aw < 8 && port.w + beats <= 16 :
        port.reads.size() < 8;
}

bool
SocPopNet::handleTimingReq(MasterNode mst, PacketPtr pkt)
{
    const unsigned nflits = reqFlitCount(pkt);
    const bool write = nflits > 1;
    const unsigned beats = nflits - 1;
    panic_if(beats > 16, "AXI burst exceeds the packet-level W queue");
    if (!canEnqueue(mst, beats)) {
        mstReqRetry[mst] = true;
        retryBeats[mst] = beats;
        return false;
    }
    auto &port = ni[mst == MST_VORTEX];
    if (write) {
        ++port.aw;
        port.w += beats;
    }
    const SlaveNode slv = routeAddr(pkt->getAddr());
    const bool needs_rsp = pkt->needsResponse();

    if (needs_rsp || (slv == SLV_DRAM && pkt->isWrite()))
        ++outstanding[mst];
    if (needs_rsp && !(ddr && slv == SLV_DRAM)) {
        inflightMeta[pkt] = PacketMeta{
            static_cast<uint8_t>(mst), pkt->isRead()
        };
    }

    for (unsigned i = 0; i < nflits; ++i) {
        Flit f;
        f.head = (i == 0);
        f.tail = (i + 1 == nflits);
        f.is_rsp = false;
        f.mst_idx = static_cast<uint8_t>(mst);
        f.slv_idx = static_cast<uint8_t>(slv);
        f.pkt = pkt;
        (write ? port.writes : port.reads).push_back(f);
    }

    scheduleIfActive();
    return true;
}

bool
SocPopNet::handleTimingResp(SlaveNode slv, PacketPtr pkt)
{
    auto it = inflightMeta.find(pkt);
    panic_if(it == inflightMeta.end(),
             "SocPopNet: response for unknown packet %#llx",
             (unsigned long long)pkt->getAddr());

    PacketMeta meta = it->second;
    inflightMeta.erase(it);

    auto &respQ = slv == SLV_DRAM && !meta.is_read ?
        dramWriteRespQ : slvRspFlitQ[slv];
    const unsigned nflits = rspFlitCount(pkt);
    for (unsigned i = 0; i < nflits; ++i) {
        Flit f;
        f.head = (i == 0);
        f.tail = (i + 1 == nflits);
        f.is_rsp = true;
        f.mst_idx = meta.mst_idx;
        f.slv_idx = static_cast<uint8_t>(slv);
        f.pkt = pkt;
        respQ.push_back(f);
    }

    scheduleIfActive();
    return true;
}

Tick
SocPopNet::handleAtomic(PacketPtr pkt)
{
    const SlaveNode slv = routeAddr(pkt->getAddr());
    if (slv == SLV_PERIPH &&
        pkt->getAddr() >= nocPerfBase && pkt->getAddr() < nocPerfBase + nocPerfSize) {
        handlePerfMmio(pkt);
        return clockPeriod();
    }
    if (slv == SLV_DRAM)        return dramPort.sendAtomic(pkt);
    if (slv == SLV_VORTEX_PIO)  return vortexPioPort.sendAtomic(pkt);
    return periphPort.sendAtomic(pkt);
}

void
SocPopNet::handleFunctional(PacketPtr pkt)
{
    const SlaveNode slv = routeAddr(pkt->getAddr());
    if (slv == SLV_PERIPH &&
        pkt->getAddr() >= nocPerfBase && pkt->getAddr() < nocPerfBase + nocPerfSize) {
        handlePerfMmio(pkt);
        return;
    }
    if (slv == SLV_DRAM)        dramPort.sendFunctional(pkt);
    else if (slv == SLV_VORTEX_PIO) vortexPioPort.sendFunctional(pkt);
    else                        periphPort.sendFunctional(pkt);
}

void
SocPopNet::stepPopNet()
{
    PopCycle cycle;
    // soc_axi_ni_slv alternates complete R packets and B responses
    // when both are available. A read header locks its data beats.
    auto &reads = slvRspFlitQ[SLV_DRAM];
    const bool sendB = !readLocked && !dramWriteRespQ.empty() &&
        (reads.empty() || (reads.front().head && preferWriteResp));
    std::deque<Flit> *queues[] = {&ni[0].select(), &ni[1].select(),
        &slvRspFlitQ[SLV_VORTEX_PIO], &slvRspFlitQ[SLV_PERIPH],
        sendB ? &dramWriteRespQ : &reads};
    cycle.ready[0] = mstRespOutQ[MST_XS_MEM].empty() && mstRespOutQ[MST_XS_PIO].empty();
    cycle.ready[1] = mstRespOutQ[MST_VORTEX].empty();
    for (unsigned s = 0; s < NUM_SLAVES; ++s)
        cycle.ready[s + 2] = slvReqOutQ[s].empty();

    for (unsigned i = 0; i < 5; ++i) {
        if (queues[i]->empty()) continue;
        const auto &f = queues[i]->front();
        unsigned dest = f.is_rsp ? unsigned(f.mst_idx == MST_VORTEX) : 2u + f.slv_idx;
        cycle.in[i] = {token++, dest, f.head, f.tail};
    }
    // Skip inactive network cycles while preserving rotating idle masks.
    const Tick elapsed = (curTick() - lastStep) / clockPeriod();
    if (elapsed > 1) network->idle(elapsed - 1);
    lastStep = curTick();
    network->step(cycle);
    for (unsigned i = 0; i < 5; ++i) {
        if (!cycle.in[i].token) continue;
        const unsigned r = i < 2 ? i : i - 1;
        auto &c = counters[r];
        if (!cycle.accepted[i]) {
            ++c.blocked;
            stats.stallCycles[r]++;
            continue;
        }
        const Flit f = queues[i]->front();
        queues[i]->pop_front();
        inNetwork.emplace(cycle.in[i].token, f);
        if (f.head) {
            if (!f.is_rsp && f.slv_idx == SLV_DRAM)
                traffic.record(curTick()/clockPeriod(), 'I', i == 1, !f.tail,
                               f.pkt->getAddr(), (f.pkt->getSize()+31)/32, 0);
            ++c.injected;
            stats.pktInjected[r]++;
        }
        if (f.is_rsp) {
            ++c.responses;
            stats.vnRspFlits[r]++;
        } else {
            ++c.requests;
            stats.vnReqFlits[r]++;
        }
        if (!f.is_rsp) {
            auto &port = ni[i];
            const bool write = queues[i] == &port.writes;
            if (write) {
                if (f.head) --port.aw;
                else --port.w;
            }
            if (f.tail) port.preferWrite = !write;
        }
        if (i == SLV_DRAM + 2 && !sendB) readLocked = !f.tail;
        if (i == SLV_DRAM + 2 && f.tail) {
            auto &count = sendB ? dramInflightWrites : dramInflightReads;
            panic_if(count == 0, "Unexpected DRAM response");
            --count;
            preferWriteResp = !sendB;
        }
    }
    for (unsigned i = 0; i < 5; ++i) {
        if (!cycle.out[i]) continue;
        auto it = inNetwork.find(cycle.out[i]);
        panic_if(it == inNetwork.end(), "Unknown PopNet flit");
        const Flit f = it->second;
        inNetwork.erase(it);
        panic_if(i != (f.is_rsp ? unsigned(f.mst_idx == MST_VORTEX) : f.slv_idx + 2u),
                 "PopNet delivered a flit to the wrong terminal");
        if (ddr && !f.is_rsp && f.slv_idx == SLV_DRAM) {
            slvReqOutQ[SLV_DRAM].push_back(f);
            continue;
        }
        if (!f.tail) continue;
        if (f.is_rsp) {
            panic_if(!outstanding[f.mst_idx], "Unexpected NI response");
            --outstanding[f.mst_idx];
            // A synthetic B for a CPU writeback terminates at its NI.
            if (f.pkt) mstRespOutQ[f.mst_idx].push_back(f.pkt);
        } else if (f.slv_idx == SLV_PERIPH && f.pkt->getAddr() >= nocPerfBase &&
                   f.pkt->getAddr() < nocPerfBase + nocPerfSize) {
            // Sample counters at request acceptance. Probe 15 measures
            // the incremental read service missing on this direct path.
            static const bool profile = std::getenv("XS_SOC_PERF_SERVICE");
            const bool delay = ddr && profile && f.pkt->isRead();
            handlePerfMmio(f.pkt);
            if (delay) {
                auto *reply = new EventFunctionWrapper(
                    [this, pkt = f.pkt] { handleTimingResp(SLV_PERIPH, pkt); },
                    name() + ".counterResponse", true);
                schedule(reply, clockEdge(Cycles(15)));
            } else {
                handleTimingResp(SLV_PERIPH, f.pkt);
            }
        } else {
            slvReqOutQ[f.slv_idx].push_back(f);
        }
    }
    NocResponsePort *ports[] = {&xsMemPort, &xsPioPort, &vortexMemPort};
    for (unsigned m = 0; m < NUM_MASTERS; ++m) {
        if (mstReqRetry[m] && canEnqueue(m, retryBeats[m])) {
            mstReqRetry[m] = false;
            ports[m]->sendRetryReq();
        }
    }
}

void
SocPopNet::tick()
{
    // Retire completed no-response DRAM writes (e.g., WritebackDirty)
    while (!dramNoRespWrDone.empty() && dramNoRespWrDone.front().first <= curTick()) {
        const auto src = dramNoRespWrDone.front().second;
        dramNoRespWrDone.pop_front();
        // SimpleMemory consumes the original non-responding packet.
        // Keep its AXI B traffic without retaining a dangling pointer.
        Flit ack;
        ack.head = ack.tail = ack.is_rsp = true;
        ack.mst_idx = src;
        ack.slv_idx = SLV_DRAM;
        dramWriteRespQ.push_back(ack);
    }

    readSlotFree = slvRspFlitQ[SLV_DRAM].empty();
    writeSlotFree = dramWriteRespQ.empty();
    stepPopNet();

    // Deliver at most 1 ready packet per NI per cycle (matches RTL AXI handshake)
    auto sendSlv = [&](SlaveNode s, NocRequestPort &port) {
        if (!slvReqOutQ[s].empty() && !slvReqRetry[s]) {
            PacketPtr pkt = slvReqOutQ[s].front().pkt;
            const auto src = slvReqOutQ[s].front().mst_idx;
            bool is_rd = pkt->isRead();
            bool is_wr = pkt->isWrite() && !is_rd;
            bool needs_rsp = pkt->needsResponse();
            if (s == SLV_DRAM) {
                if ((is_rd && dramInflightReads >= DRAM_MAX_OUT) ||
                    (is_wr && dramInflightWrites >= DRAM_MAX_OUT)) {
                    return;
                }
            }
            pkt->headerDelay = 0;
            pkt->payloadDelay = 0;
            if (port.sendTimingReq(pkt)) {
                slvReqOutQ[s].pop_front();
                if (s == SLV_DRAM) {
                    if (is_rd) {
                        memReadReqs++;
                        stats.memReads++;
                        if (needs_rsp) dramInflightReads++;
                    }
                    if (is_wr) {
                        memWriteReqs++;
                        stats.memWrites++;
                        dramInflightWrites++;
                        if (!needs_rsp) {
                            dramNoRespWrDone.emplace_back(
                                curTick() + dramLatency * clockPeriod(), src);
                        }
                    }
                }
            } else {
                slvReqRetry[s] = true;
            }
        }
    };
    sendSlv(SLV_VORTEX_PIO, vortexPioPort);
    sendSlv(SLV_PERIPH, periphPort);
    if (ddr) {
        if ((curTick() / clockPeriod()) % ddr->divisor() == 0)
            stepMemory();
    } else {
        sendSlv(SLV_DRAM, dramPort);
    }

    auto sendMst = [&](MasterNode m, NocResponsePort &port) {
        if (!mstRespOutQ[m].empty() && !mstRespRetry[m]) {
            PacketPtr pkt = mstRespOutQ[m].front();
            pkt->headerDelay = 0;
            pkt->payloadDelay = 0;
            if (port.sendTimingResp(pkt)) {
                mstRespOutQ[m].pop_front();
            } else {
                mstRespRetry[m] = true;
            }
        }
    };
    sendMst(MST_XS_MEM, xsMemPort);
    sendMst(MST_XS_PIO, xsPioPort);
    sendMst(MST_VORTEX, vortexMemPort);

    scheduleIfActive();
}

bool
SocPopNet::hasPendingWork() const
{
    if (network->active() || !ni[0].empty() || !ni[1].empty()) return true;
    for (int m = 0; m < NUM_MASTERS; ++m) {
        if (!mstRespOutQ[m].empty() && !mstRespRetry[m]) {
            return true;
        }
    }
    for (int s = 0; s < NUM_SLAVES; ++s) {
        if ((!slvReqOutQ[s].empty() && !slvReqRetry[s]) ||
            !slvRspFlitQ[s].empty()) {
            return true;
        }
    }
    if (!dramNoRespWrDone.empty() || !dramWriteRespQ.empty()) return true;
    return false;
}

void
SocPopNet::scheduleIfActive()
{
    if ((ddr || hasPendingWork()) && !tickEvent.scheduled()) {
        schedule(tickEvent, nextCycle());
    }
}

Tick
SocPopNet::NocResponsePort::recvAtomic(PacketPtr pkt)
{
    return noc.handleAtomic(pkt);
}

void
SocPopNet::NocResponsePort::recvFunctional(PacketPtr pkt)
{
    noc.handleFunctional(pkt);
}

bool
SocPopNet::NocResponsePort::recvTimingReq(PacketPtr pkt)
{
    return noc.handleTimingReq(mstId, pkt);
}

void
SocPopNet::NocResponsePort::recvRespRetry()
{
    noc.mstRespRetry[mstId] = false;
    noc.scheduleIfActive();
}

AddrRangeList
SocPopNet::NocResponsePort::getAddrRanges() const
{
    AddrRangeList ranges;
    if (mstId == MST_XS_MEM) {
        ranges.push_back(RangeSize(noc.dramBase, noc.dramSize));
    } else if (mstId == MST_XS_PIO) {
        ranges.push_back(RangeSize(noc.uartBase, noc.uartSize));
        ranges.push_back(RangeSize(noc.nocPerfBase, noc.nocPerfSize));
        ranges.push_back(RangeSize(noc.vortexMmioBase, noc.vortexMmioSize));
    } else {
        ranges.push_back(RangeSize(noc.dramBase, noc.dramSize));
    }
    return ranges;
}

bool
SocPopNet::NocRequestPort::recvTimingResp(PacketPtr pkt)
{
    return noc.handleTimingResp(slvId, pkt);
}

void
SocPopNet::NocRequestPort::recvReqRetry()
{
    noc.slvReqRetry[slvId] = false;
    noc.scheduleIfActive();
}

void
SocPopNet::NocRequestPort::recvRangeChange()
{
    noc.xsMemPort.sendRangeChange();
    noc.xsPioPort.sendRangeChange();
    noc.vortexMemPort.sendRangeChange();
}

} // namespace gem5
