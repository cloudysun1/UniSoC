#pragma once
#include <cstdint>

// Endpoints: XS, Vortex master, Vortex slave, peripheral, DRAM.
// A cycle samples offers and sink readiness together. An unaccepted offer
// stays at its NI. Tokens are opaque to the network and unique per flit.
struct PopOffer {
    uint64_t token = 0;
    unsigned dest = 0;
    bool head = false;
    bool tail = false;
};
struct PopCycle {
    PopOffer in[5]{};
    bool ready[5]{};
    bool accepted[5]{};
    uint64_t out[5]{};
};
class PopNetwork {
  public:
    virtual ~PopNetwork() = default;
    virtual void step(PopCycle &cycle) = 0;
    virtual void idle(uint64_t cycles) = 0;
    virtual bool active() const = 0;
    // Transfer ownership of the flow-through output slot to an external
    // consumer. Its ready signal then means the slot was empty at this edge.
    virtual void externalEgress(unsigned dest) = 0;
};
using CreatePopNetwork = PopNetwork *(*)(unsigned depth, unsigned vcs, bool yFirst,
                                        unsigned routerBits, bool combineRCVA,
                                        unsigned cols, unsigned rows);
extern "C" __attribute__((visibility("default")))
PopNetwork *popnet_create(unsigned depth, unsigned vcs, bool yFirst,
                                        unsigned routerBits, bool combineRCVA,
                                        unsigned cols, unsigned rows);
