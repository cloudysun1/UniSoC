// Drive a pending opposite-direction transfer across the first refresh.
// The default 200 MHz profile is checked against the generated RTL cycle by cycle.
#include "controller.hh"
#include "ddr_api.hh"
#include <dlfcn.h>
#include <cstdio>
#include <memory>
#include <stdexcept>
#include <vector>

static NewDDR engine(const char *path) {
    auto *lib = dlopen(path, RTLD_NOW | RTLD_LOCAL);
    if (!lib) throw std::runtime_error(dlerror());
    auto create = reinterpret_cast<NewDDR>(dlsym(lib, "create_ddr"));
    if (!create) throw std::runtime_error(dlerror());
    return create;
}

static bool same(const DDROutput &a, const DDROutput &b, const DDRInput &i) {
    return a.activate == b.activate && a.precharge == b.precharge &&
           a.refresh == b.refresh && a.read == b.read && a.write == b.write &&
           (!i.ar || a.arready == b.arready) && (!i.aw || a.awready == b.awready) &&
           (!i.w || a.wready == b.wready) && a.r == b.r && a.b == b.b &&
           (!a.r || (a.rid == b.rid && a.last == b.last)) && (!a.b || a.bid == b.bid);
}

int main(int argc, char **argv) {
    if (argc != 3) return 2;
    const auto rtl = engine(argv[1]), fast = engine(argv[2]);
    unsigned failures = 0;
    for (unsigned order = 0; order < 2; ++order) {
        for (unsigned lead = 1; lead <= 16; ++lead) {
            std::vector<uint8_t> mem[2] = {std::vector<uint8_t>(4096),std::vector<uint8_t>(4096)};
            std::unique_ptr<DDRController> a(rtl(mem[0].data())), b(fast(mem[1].data()));
            unsigned issued = 0, done = 0, refresh = 0;
            DDRInput i;
            for (unsigned t = 0; t < cfg::tREFI + cfg::tRFC + 120; ++t) {
                if (!i.ar && !i.aw && !i.w && issued < 3 &&
                    t >= (issued == 0 ? cfg::tREFI - 80 : cfg::tREFI - lead)) {
                    const bool write = (issued == 2) != bool(order);
                    i.ar = !write;
                    i.aw = i.w = i.last = write;
                    i.addr = 0x80000000 + issued * 64;
                    i.strb = 0xffffffff;
                    i.id = ++issued;
                }
                const auto x = a->step(i), y = b->step(i);
                if (!same(x,y,i)) {
                    std::printf("Divergence order=%u lead=%u cycle=%u\n",order,lead,t);
                    ++failures;
                    break;
                }
                if (x.arready) i.ar = false;
                if (x.awready) i.aw = false;
                if (x.wready) i.w = false;
                done += unsigned(x.r && x.last) + unsigned(x.b);
                refresh += x.refresh;
            }
            if (done!=3 || refresh!=1) return 1;
        }
    }
    std::printf("32 turnaround/refresh cases, %u mismatches\n",failures);
    return failures != 0;
}
