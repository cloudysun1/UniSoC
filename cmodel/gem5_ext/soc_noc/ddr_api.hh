#pragma once
#include <cstdint>

// Shared ABI for the standalone test, gem5, and the two independent engines.
// Sample the five AXI channels before one controller rising edge.
struct DDRInput {
    uint64_t addr = 0;
    uint32_t id = 0, strb = 0;
    uint8_t data[32]{};
    uint8_t len = 0, size = 5, burst = 1;
    bool ar = false, aw = false, w = false, last = false;
    bool rready = true, bready = true;
};
struct DDROutput {
    uint32_t rid = 0, bid = 0;
    uint8_t data[32]{};
    bool arready = false, awready = false, wready = false;
    bool r = false, b = false, last = false;
    bool activate = false, precharge = false, read = false, write = false, refresh = false;
};
class DDRController {
  public:
    virtual ~DDRController() = default;
    virtual DDROutput step(const DDRInput &) = 0;
    virtual unsigned divisor() const = 0;
    virtual const char *signature() const = 0;
};
using NewDDR = DDRController *(*)(uint8_t *);
extern "C" __attribute__((visibility("default"))) DDRController *create_ddr(uint8_t *);
