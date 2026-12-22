#pragma once
#include <cstdio>
#include <cstdlib>
#include <stdexcept>

// Optional passive trace. Source FIFO order is preserved per direction.
// NoC injection has no AXI transaction number until the DRAM boundary.
class SocTraffic
{
    std::FILE *fp = nullptr;
  public:
    SocTraffic()
    {
        if (const auto path = std::getenv("SOC_TRAFFIC")) {
            fp = std::fopen(path, "w");
            if (!fp)
                throw std::runtime_error("Cannot open SOC_TRAFFIC");
            std::fprintf(fp,"cycle,point,src,op,addr,beats,id\n");
        }
    }
    ~SocTraffic() { if (fp) std::fclose(fp); }
    void record(unsigned long long t, char point, bool gpu, bool write,
                unsigned long long addr, unsigned beats, unsigned id)
    {
        if (fp)
            std::fprintf(fp,"%llu,%c,%d,%c,%llx,%u,%u\n", t, point, gpu,
                         write ? 'W' : 'R', addr, beats, id & 0xffff);
    }
};
