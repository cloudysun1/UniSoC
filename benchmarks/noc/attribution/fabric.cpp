// Diagnostic only. Use the real 2x2 Constellation as the live gem5 fabric.
// In parallel, compare its handshakes against the original PopNet library.
#include "VConstellation_NoC.h"
#include "popnet_api.hh"
#include <dlfcn.h>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <memory>
#include <stdexcept>

namespace {
// gem5 may terminate without destructing the network. Save the final
// successful comparison at exit even in that case.
uint64_t lastStep=0, lastAccepted=0, lastDelivered=0;
struct Fabric : PopNetwork {
    VConstellation_NoC dut;
    std::unique_ptr<PopNetwork> shadow;
    bool deferred = false, external = false;
    uint64_t pending = 0, steps = 0, accepted = 0, delivered = 0;
    void edge(bool high, bool reset=false) {
        dut.clock=high;
        dut.reset=reset;
#define CLK(i) dut.io_router_clocks_##i##_clock=high; dut.io_router_clocks_##i##_reset=reset
        CLK(0); CLK(1); CLK(2); CLK(3);
#undef CLK
        dut.eval();
    }
    explicit Fabric(PopNetwork *p) : shadow(p) {
        PopCycle empty;
        for (int i=0; i<6; ++i) {
            low(empty,true);
            edge(true,true);
        }
    }
    void externalEgress(unsigned d) override {
        if (d!=4) throw std::logic_error("expected DRAM endpoint");
        shadow->externalEgress(d);
        // A serialized final fragment also uses the AXI-owned slot.
        const char *mode=std::getenv("SOC_DDR_EGRESS");
        external = WIDTH_BITS==396 || (mode && !std::strcmp(mode,"shared"));
    }
    bool active() const override { return pending!=0; }
    void low(const PopCycle &c,bool reset=false) {
#define DRIVE(i) { const auto &f=c.in[i]; \
        dut.io_ingress_##i##_flit_valid=f.token!=0; \
        dut.io_ingress_##i##_flit_bits_head=f.head; \
        dut.io_ingress_##i##_flit_bits_tail=f.tail; \
        dut.io_ingress_##i##_flit_bits_egress_id=f.dest; \
        auto &data=dut.io_ingress_##i##_flit_bits_payload; \
        data[0]=f.token; data[1]=f.token>>32; \
        for (int j=2;j<13;++j) data[j]=0; \
        dut.io_egress_##i##_flit_ready=c.ready[i]; }
        DRIVE(0) DRIVE(1) DRIVE(2) DRIVE(3) DRIVE(4)
#undef DRIVE
        edge(false,reset);
    }
    void run(PopCycle &c) {
        // gem5 presents the DRAM flit to AXI after the network call. Only at
        // the next call is the preceding handshake known. Defer that clock
        // edge for the externally owned slot, never add a simulated cycle.
        if (deferred) {
            dut.io_egress_4_flit_ready=c.ready[4];
            edge(false);
            edge(true);
        }
        low(c);
#define SAMPLE(i) c.accepted[i]=c.in[i].token && dut.io_ingress_##i##_flit_ready; \
        if (dut.io_egress_##i##_flit_valid && c.ready[i]) { \
            auto &data=dut.io_egress_##i##_flit_bits_payload; \
            c.out[i]=uint64_t(data[1])<<32 | data[0]; \
            if (!c.out[i]) throw std::logic_error("empty token"); }
        SAMPLE(0) SAMPLE(1) SAMPLE(2) SAMPLE(3) SAMPLE(4)
#undef SAMPLE
        deferred=external && dut.io_egress_4_flit_valid;
        if (!deferred) edge(true);
        ++steps;
        for (int i=0;i<5;++i) {
            accepted+=c.accepted[i];
            delivered+=bool(c.out[i]);
        }
        pending=accepted-delivered;
    }
    void idle(uint64_t n) override {
        if (pending) throw std::logic_error("skipped active fabric");
        shadow->idle(n);
        while(n--) {
            PopCycle c;
            for(auto &v:c.ready) v=true;
            run(c);
            if (pending) throw std::logic_error("unexpected idle transfer");
        }
    }
    void step(PopCycle &c) override {
        PopCycle ref=c;
        shadow->step(ref);
        run(c);
        for(int i=0;i<5;++i) {
            if (c.accepted[i]!=ref.accepted[i] || c.out[i]!=ref.out[i]) {
                std::fprintf(stderr,"NOC_DIFF step=%lu terminal=%d accept=%d/%d out=%lu/%lu\n",
                    steps,i,c.accepted[i],ref.accepted[i],c.out[i],ref.out[i]);
                throw std::logic_error("PopNet and Constellation differ");
            }
        }
        if (active()!=shadow->active()) throw std::logic_error("fabric occupancy differs");
        lastStep=steps; lastAccepted=accepted; lastDelivered=delivered;
        if (steps%10000==0) std::fprintf(stderr,"NOC_MATCH %lu %lu %lu\n",steps,accepted,delivered);
    }
    ~Fabric() override {
        dut.final();
        std::fprintf(stderr,"NOC_END %lu %lu %lu\n",steps,accepted,delivered);
    }
};
}
extern "C" PopNetwork *popnet_create(unsigned depth,unsigned vcs,bool y,unsigned bits,
                                     bool combine,unsigned cols,unsigned rows) {
    if (depth!=FIFO_DEPTH || vcs!=2 || y!=Y_FIRST || bits!=WIDTH_BITS || !combine || cols!=2 || rows!=2) return nullptr;
    const char *lib=std::getenv("POP_REFERENCE");
    if (!lib) return nullptr;
    void *handle=dlopen(lib,RTLD_NOW|RTLD_LOCAL);
    if (!handle) throw std::runtime_error(dlerror());
    auto factory=reinterpret_cast<CreatePopNetwork>(dlsym(handle,"popnet_create"));
    if (!factory || factory==popnet_create) return nullptr;
    static const char *args[]={"fabric"};
    Verilated::commandArgs(1,args);
    Verilated::threadContextp()->threads(1);
    std::atexit([] {
        std::fprintf(stderr,"NOC_TOTAL %lu %lu %lu\n",lastStep,lastAccepted,lastDelivered);
    });
    auto p=factory(depth,vcs,y,bits,combine,cols,rows);
    return p ? new Fabric(p) : nullptr;
}
