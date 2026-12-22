// Device-only configuration probe, independent of the DDR4 SoC controller.
#include "dram/dram.h"
#include <iostream>
#include <memory>
#include <stdexcept>

int main(int argc, char **argv) {
    if (argc != 2) return 2;
    auto cfg = YAML::LoadFile(argv[1]);
    std::unique_ptr<Ramulator::IDRAM> dram(dynamic_cast<Ramulator::IDRAM*>(
        Ramulator::Factory::create_implementation("DRAM", cfg, nullptr)));
    if (!dram) throw std::runtime_error("Unable to instantiate DRAM");
    const auto &org = dram->m_organization;
    const auto channels = org.count.at(0);
    const auto bytes = uint64_t(org.density) * (1ULL<<17) * channels;
    const auto peak = uint64_t(dram->m_timing_vals("rate")) * 1000000 *
                      dram->m_channel_width * channels / 8;
    if (org.dq != 16 || org.count.at(1) != 1 || dram->m_channel_width != 16 ||
        bytes != cfg["capacity"].as<uint64_t>() || peak != cfg["peak_Bps"].as<uint64_t>())
        throw std::runtime_error("Wrong LPDDR5 geometry or data rate");
    for (int ch=0; ch<channels; ++ch) {
        Ramulator::AddrVec_t addr{ch,0,0,0,0,0};
        for (auto name : {"RD16", "WR16"}) {
            const int target=dram->m_commands(name);
            for (int t=0; ; ++t) {
                if (t==512) throw std::runtime_error("LPDDR5 command timeout");
                dram->tick();
                const int cmd=dram->get_preq_command(target,addr);
                if (!dram->check_ready(cmd,addr)) continue;
                dram->issue_command(cmd,addr);
                if (cmd==target) break;
            }
        }
    }
    std::cout << "PASS LPDDR5 device channels=" << channels
              << " capacity=" << bytes << " peak_Bps=" << peak << '\n';
}
