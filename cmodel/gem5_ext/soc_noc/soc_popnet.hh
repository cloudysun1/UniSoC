#ifndef __MEM_SOC_NOC_SOC_POPNET_HH__
#define __MEM_SOC_NOC_SOC_POPNET_HH__

#include <array>
#include <cstdint>
#include <deque>
#include <unordered_map>
#include <memory>
#include <utility>
#include "mem/soc_noc/popnet_api.hh"
#include "mem/soc_noc/ddr_api.hh"

#include "base/addr_range.hh"
#include "base/statistics.hh"
#include "mem/port.hh"
#include "params/SocPopNet.hh"
#include "sim/clocked_object.hh"

namespace gem5
{

class SocPopNet : public ClockedObject
{
  public:
    static constexpr int NUM_LOGICAL_NODES = 4;
    static constexpr unsigned DRAM_MAX_OUT = 64;

    enum MasterNode {
        MST_XS_MEM = 0,
        MST_XS_PIO = 1,
        MST_VORTEX = 2,
        NUM_MASTERS = 3
    };

    enum SlaveNode {
        SLV_VORTEX_PIO = 0,
        SLV_PERIPH     = 1,
        SLV_DRAM       = 2,
        NUM_SLAVES     = 3
    };

    struct Flit {
        bool head = false;
        bool tail = false;
        bool is_rsp = false;
        uint8_t mst_idx = 0;
        uint8_t slv_idx = 0;
        PacketPtr pkt = nullptr;
    };

    struct TerminalStats {
        uint64_t requests = 0, responses = 0, blocked = 0, injected = 0;
    };

    struct PacketMeta {
        uint8_t mst_idx = 0;
        bool is_read = false;
    };

    class NocResponsePort : public ResponsePort
    {
      private:
        SocPopNet &noc;
        MasterNode mstId;

      public:
        NocResponsePort(const std::string &_name, SocPopNet &_noc,
                        MasterNode _id)
            : ResponsePort(_name), noc(_noc), mstId(_id) {}

      protected:
        Tick recvAtomic(PacketPtr pkt) override;
        void recvFunctional(PacketPtr pkt) override;
        bool recvTimingReq(PacketPtr pkt) override;
        void recvRespRetry() override;
        AddrRangeList getAddrRanges() const override;
    };

    class NocRequestPort : public RequestPort
    {
      private:
        SocPopNet &noc;
        SlaveNode slvId;

      public:
        NocRequestPort(const std::string &_name, SocPopNet &_noc,
                       SlaveNode _id)
            : RequestPort(_name), noc(_noc), slvId(_id) {}

      protected:
        bool recvTimingResp(PacketPtr pkt) override;
        void recvReqRetry() override;
        void recvRangeChange() override;
    };

    SocPopNet(const SocPopNetParams &p);

    Port &getPort(const std::string &if_name,
                  PortID idx = InvalidPortID) override;
    void init() override;
    void startup() override;

  private:
    NocResponsePort xsMemPort;
    NocResponsePort xsPioPort;
    NocResponsePort vortexMemPort;

    NocRequestPort vortexPioPort;
    NocRequestPort periphPort;
    NocRequestPort dramPort;

    std::unique_ptr<PopNetwork> network;
    std::unique_ptr<DDRController> ddr;
    struct DDRPacket {
        PacketPtr pkt;
        unsigned master, beat;
    };
    std::unordered_map<unsigned, DDRPacket> ddrPackets;
    unsigned nextId = 0, writeBeat = 0;
    bool readLocked = false;
    bool readSlotFree = true, writeSlotFree = true;
    void stepMemory();
    std::unordered_map<uint64_t, Flit> inNetwork;
    uint64_t token = 1;
    const unsigned flitBytes;
    const unsigned dramLatency;
    const Addr dramBase;
    const Addr dramSize;
    const Addr vortexMmioBase;
    const Addr vortexMmioSize;
    const Addr nocPerfBase;
    const Addr nocPerfSize;
    const Addr uartBase;
    const Addr uartSize;

    std::array<TerminalStats, NUM_LOGICAL_NODES> counters{};

    // Two physical AXI initiators. CPU memory and PIO share one NI.
    // The queues store whole packets but account AR, AW and W separately.
    struct Initiator {
        std::deque<Flit> reads, writes;
        unsigned aw = 0, w = 0;
        bool preferWrite = false;
        std::deque<Flit> &select()
        {
            if (!writes.empty() &&
                (!writes.front().head || reads.empty() || preferWrite))
                return writes;
            return reads;
        }
        bool empty() const { return reads.empty() && writes.empty(); }
    };
    std::array<Initiator, 2> ni;
    std::array<unsigned, NUM_MASTERS> retryBeats{};
    std::array<unsigned, NUM_MASTERS> outstanding{};
    bool canEnqueue(unsigned m, unsigned beats) const;
    std::array<bool, NUM_MASTERS> mstReqRetry;
    std::array<std::deque<PacketPtr>, NUM_MASTERS> mstRespOutQ;
    std::array<bool, NUM_MASTERS> mstRespRetry;

    // Slave-side request packets waiting to be sent downstream
    // and response flit queues (waiting to inject to VN_RSP LOCAL)
    std::array<std::deque<Flit>, NUM_SLAVES> slvReqOutQ;
    std::array<bool, NUM_SLAVES> slvReqRetry;
    std::array<std::deque<Flit>, NUM_SLAVES> slvRspFlitQ;

    std::unordered_map<PacketPtr, PacketMeta> inflightMeta;
    Tick lastStep = 0;

    // Local NoC telemetry counters
    uint64_t memReadReqs = 0;
    uint64_t memWriteReqs = 0;

    // Shared DRAM outstanding request tracking (matches soc_axi_ram MAX_OUT=64)
    unsigned dramInflightReads = 0;
    unsigned dramInflightWrites = 0;
    // Separate AXI R and B slots. The outstanding count includes
    // completed transactions waiting for their final terminal transfer.
    std::deque<Flit> dramWriteRespQ;
    bool preferWriteResp = false;
    std::deque<std::pair<Tick, uint8_t>> dramNoRespWrDone;

    EventFunctionWrapper tickEvent;

    SlaveNode routeAddr(Addr addr) const;
    unsigned reqFlitCount(const PacketPtr pkt) const;
    unsigned rspFlitCount(const PacketPtr pkt) const;
    uint64_t readPerfReg64(Addr addr) const;
    void handlePerfMmio(PacketPtr pkt);

    bool handleTimingReq(MasterNode mst, PacketPtr pkt);
    bool handleTimingResp(SlaveNode slv, PacketPtr pkt);
    Tick handleAtomic(PacketPtr pkt);
    void handleFunctional(PacketPtr pkt);

    void stepPopNet();
    void tick();
    bool hasPendingWork() const;
    void scheduleIfActive();

    struct NocStats : public statistics::Group
    {
        NocStats(statistics::Group *parent);
        statistics::Vector vnReqFlits;
        statistics::Vector vnRspFlits;
        statistics::Vector stallCycles;
        statistics::Vector pktInjected;
        statistics::Scalar memReads;
        statistics::Scalar memWrites;
    } stats;
};

} // namespace gem5

#endif // __MEM_SOC_NOC_SOC_POPNET_HH__
