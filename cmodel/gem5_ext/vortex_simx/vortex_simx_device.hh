#ifndef __DEV_VORTEX_SIMX_VORTEX_SIMX_DEVICE_HH__
#define __DEV_VORTEX_SIMX_VORTEX_SIMX_DEVICE_HH__

#include <array>
#include <cstdint>
#include <deque>
#include <string>
#include <unordered_map>

#include "base/statistics.hh"
#include "dev/io_device.hh"
#include "mem/port.hh"
#include "params/VortexSimXDevice.hh"
#include "sim/system.hh"

namespace gem5
{

class VortexSimXDevice : public BasicPioDevice
{
  public:
    VortexSimXDevice(const VortexSimXDeviceParams &p);
    ~VortexSimXDevice() override;

    Port &getPort(const std::string &if_name,
                  PortID idx = InvalidPortID) override;
    void init() override;
    void startup() override;

    Tick read(PacketPtr pkt) override;
    Tick write(PacketPtr pkt) override;

  private:
    class DmaMasterPort : public RequestPort
    {
      private:
        VortexSimXDevice &dev;

      public:
        DmaMasterPort(const std::string &_name, VortexSimXDevice &_dev)
            : RequestPort(_name), dev(_dev) {}

      protected:
        bool recvTimingResp(PacketPtr pkt) override;
        void recvReqRetry() override;
    };

    DmaMasterPort dmaPort;
    const std::string libPath;
    const Addr dramBase;
    const Addr dramSize;
    const std::string cpuBin;
    const Addr cpuLoadAddr;
    const std::string gpuBin;
    const Addr gpuLoadAddr;
    RequestorID requestorId;

    void *dlHandle = nullptr;
    void *vxHandle = nullptr;

    // Resolved C ABI function pointers from libvortex_soc_simx.so
    using create_fn_t  = void *(*)(uint64_t, uint64_t, uint8_t *,
                                   bool (*)(void *, uint64_t, uint64_t, uint8_t, uint32_t, const uint8_t *),
                                   void *);
    using destroy_fn_t = void (*)(void *);
    using reset_fn_t   = void (*)(void *);
    using dcr_wr_fn_t  = int (*)(void *, uint32_t, uint32_t);
    using start_fn_t   = void (*)(void *);
    using tick_fn_t    = int (*)(void *);
    using busy_fn_t    = int (*)(void *);
    using mem_rsp_fn_t = void (*)(void *, uint64_t, const uint8_t *);

    create_fn_t  fnCreate  = nullptr;
    destroy_fn_t fnDestroy = nullptr;
    reset_fn_t   fnReset   = nullptr;
    dcr_wr_fn_t  fnDcrWr   = nullptr;
    start_fn_t   fnStart   = nullptr;
    tick_fn_t    fnTick    = nullptr;
    busy_fn_t    fnBusy    = nullptr;
    mem_rsp_fn_t fnMemRsp  = nullptr;

    bool swReset = false;
    bool busy = false;
    bool done = false;
    bool launched = false;
    bool irqEn = false;
    uint64_t gpuCycles = 0;
    std::array<uint32_t, 64> dcrShadow{};

    bool dmaRetry = false;
    std::unordered_map<PacketPtr, uint64_t> inflightDma;
    EventFunctionWrapper tickEvent;

    static bool memReqCallback(void *ctx, uint64_t req_id, uint64_t addr,
                               uint8_t write, uint32_t mask, const uint8_t *data);
    bool sendBeat(uint64_t req_id, uint64_t addr, uint8_t write,
                  uint32_t mask, const uint8_t *data);
    bool onDmaTimingResp(PacketPtr pkt);
    void tick();

    struct VortexStats : public statistics::Group
    {
        VortexStats(statistics::Group *parent);
        statistics::Scalar gpuActiveCycles;
        statistics::Scalar gpuLaunches;
        statistics::Scalar dmaReads;
        statistics::Scalar dmaWrites;
    } stats;
};

} // namespace gem5

#endif // __DEV_VORTEX_SIMX_VORTEX_SIMX_DEVICE_HH__
