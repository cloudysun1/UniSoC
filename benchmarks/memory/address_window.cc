// Write distinct values at the beginning and end of the entire AXI window.
// Access both before reading either so that truncation of high bits is visible.
#include "controller.hh"
#include "ddr_api.hh"
#include <dlfcn.h>
#include <cstdio>
#include <cstring>
#include <memory>
#include <stdexcept>

static void test(const char *library) {
    auto *lib = dlopen(library, RTLD_NOW | RTLD_LOCAL);
    if (!lib) throw std::runtime_error(dlerror());
    auto create = reinterpret_cast<NewDDR>(dlsym(lib, "create_ddr"));
    if (!create) throw std::runtime_error(dlerror());
    std::unique_ptr<uint8_t[]> store(new uint8_t[cfg::address_window]);
    std::unique_ptr<DDRController> ctrl(create(store.get()));
    if (strcmp(ctrl->signature(),cfg::digest)!=0) throw std::runtime_error("wrong memory point");
    for (int step=0; step<4; ++step) {
        bool high = step%2, write = step<2;
        DDRInput in;
        in.id = step+1;
        in.addr = 0x80000000ULL + (high ? cfg::address_window-32 : 0);
        in.aw = in.w = in.last = write;
        in.ar = !write;
        in.strb = 0xffffffff;
        memset(in.data, high ? 0xa5 : 0x5a, 32);
        for (int t=0;; ++t) {
            if (t==10000) throw std::runtime_error("AXI timed out");
            auto out = ctrl->step(in);
            if (out.awready) in.aw = false;
            if (out.wready) in.w = false;
            if (out.arready) in.ar = false;
            if (write && out.b && out.bid==in.id) break;
            if (!write && out.r && out.rid==in.id && out.last) {
                if (memcmp(out.data,in.data,32)) throw std::runtime_error("Address wrap or data mismatch");
                break;
            }
        }
    }
    std::printf("PASS %u bytes, %s\n",cfg::address_window,library);
}

int main(int argc, char **argv) {
    if (argc!=3) return 2;
    test(argv[1]);
    test(argv[2]);
}
