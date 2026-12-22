#ifndef __MEM_SOC_NOC_SOC_PERIPH_DEVICE_HH__
#define __MEM_SOC_NOC_SOC_PERIPH_DEVICE_HH__

#include <cstdint>
#include "dev/io_device.hh"
#include "params/SocPeriphDevice.hh"

namespace gem5
{

class SocPeriphDevice : public BasicPioDevice
{
  private:
    const Tick socClockPeriodTicks;
    const Cycles cpuResetCycles;
    const Cycles writeExtraCycles;

  public:
    SocPeriphDevice(const SocPeriphDeviceParams &p);
    void startup() override;

    Tick read(PacketPtr pkt) override;
    Tick write(PacketPtr pkt) override;
};

} // namespace gem5

#endif // __MEM_SOC_NOC_SOC_PERIPH_DEVICE_HH__
