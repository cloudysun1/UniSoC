// Verilated controller reference. The simulation PHY calls these functions
// with the actual DFI transfer after column/row decoding, not at AXI admission.
#include "ddr_api.hh"
#include "controller.hh"
#include "Vddr4_sim.h"
#include "svdpi.h"
#include <cstring>
#include <stdexcept>

namespace {
thread_local uint8_t *store;
uint8_t *address(uint64_t addr) {
    if (addr < 0x80000000 || addr >= 0x80000000ULL + cfg::address_window || addr % 32)
        throw std::runtime_error("Invalid DFI access");
    return store + (addr - 0x80000000);
}
}

extern "C" void dpi_dram_read256(uint64_t addr, svBitVecVal *data) {
    std::memcpy(data, address(addr), 32);
}
extern "C" void dpi_dram_write256(uint64_t addr, const svBitVecVal *data, uint32_t mask) {
    uint8_t *p = address(addr);
    for (unsigned j=0; j<32; ++j)
        if ((mask>>j)&1) p[j] = reinterpret_cast<const uint8_t *>(data)[j];
}

class Reference final : public DDRController {
    uint8_t *base;
    VerilatedContext context;
    std::unique_ptr<Vddr4_sim> top;
  public:
    unsigned divisor() const override { return cfg::controller_div; }
    const char *signature() const override { return cfg::digest; }
    Reference(uint8_t *p): base(p) {
        context.threads(1);
        top = std::make_unique<Vddr4_sim>(&context);
        top->sys_rst = 1;
        for (int i=0;i<4;i++) step({});
        top->sys_rst = 0;
    }
    DDROutput step(const DDRInput &i) override {
        store = base;
        auto &d = *top;
        d.sys_clk = 0;
        d.awvalid=i.aw; d.arvalid=i.ar; d.wvalid=i.w; d.wlast=i.last;
        d.araddr=d.awaddr=i.addr; d.arid=d.awid=i.id;
        d.arsize=d.awsize=i.size; d.arlen=d.awlen=i.len;
        d.arburst=d.awburst=i.burst;
        d.wstrb=i.strb; std::memcpy(&d.wdata[0],i.data,32);
        d.rready=i.rready; d.bready=i.bready;
        d.eval();
        DDROutput o;
        o.arready=d.arready; o.awready=d.awready; o.wready=d.wready;
        o.r=d.rvalid; o.rid=d.rid; o.last=d.rlast;
        o.b=d.bvalid; o.bid=d.bid;
        std::memcpy(o.data,&d.rdata[0],32);
        o.refresh=d.refresh; o.read=d.read_cmd; o.write=d.write_cmd;
        o.activate=d.activate; o.precharge=d.precharge;
        if ((o.r && d.rresp) || (o.b && d.bresp)) throw std::runtime_error("AXI error");
        d.sys_clk=1;
        d.eval();
        return o;
    }
};
DDRController *create_ddr(uint8_t *p) { return new Reference(p); }
