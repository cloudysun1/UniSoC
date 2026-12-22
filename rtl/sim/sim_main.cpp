#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <iostream>
#include <memory>
#include <string>
#include <vector>

#include "soc_arch_config.hh"
#include "Vsoc_top.h"
#include "svdpi.h"
#include "verilated.h"

namespace {

constexpr uint64_t DRAM_BASE = 0x80000000ULL;
constexpr uint64_t DRAM_SIZE = soc_arch::DRAM_SIZE;

std::vector<uint8_t> g_dram;
std::ofstream g_uart_ofs;

} // namespace

extern "C" {

void dpi_dram_read256(uint64_t addr, svBitVecVal *data) {
    uint64_t aligned = addr & ~0x1FULL;
    if (aligned >= DRAM_BASE && (aligned - DRAM_BASE) + 32ULL <= DRAM_SIZE) {
        std::memcpy(data, g_dram.data() + (aligned - DRAM_BASE), 32);
    } else {
        std::memset(data, 0, 32);
    }
}

void dpi_dram_write256(uint64_t addr, const svBitVecVal *data, uint32_t wstrb) {
    uint64_t aligned = addr & ~0x1FULL;
    if (aligned >= DRAM_BASE && (aligned - DRAM_BASE) + 32ULL <= DRAM_SIZE) {
        const uint8_t *src = reinterpret_cast<const uint8_t *>(data);
        uint8_t *dst = g_dram.data() + (aligned - DRAM_BASE);
        for (int b = 0; b < 32; ++b) {
            if ((wstrb >> b) & 1U) {
                dst[b] = src[b];
            }
        }
    }
}

void dpi_uart_putc(char ch) {
    std::putchar(static_cast<unsigned char>(ch));
    std::fflush(stdout);
    if (g_uart_ofs.is_open()) {
        g_uart_ofs.put(ch);
        g_uart_ofs.flush();
    }
}

} // extern "C"

bool sim_trace_enabled() {
    return false;
}

static void load_bin(const std::string &path, uint64_t addr, const char *label) {
    if (path.empty()) {
        return;
    }
    std::ifstream ifs(path, std::ios::binary | std::ios::ate);
    if (!ifs.is_open()) {
        std::fprintf(stderr, "ERROR: Cannot open %s binary: %s\n", label, path.c_str());
        std::exit(2);
    }
    std::streamsize sz = ifs.tellg();
    ifs.seekg(0, std::ios::beg);
    if (sz < 0 || addr < DRAM_BASE || (addr - DRAM_BASE) + static_cast<uint64_t>(sz) > DRAM_SIZE) {
        std::fprintf(stderr, "ERROR: %s binary out of DRAM bounds: %s\n", label, path.c_str());
        std::exit(2);
    }
    if (sz > 0 && !ifs.read(reinterpret_cast<char *>(g_dram.data() + (addr - DRAM_BASE)), sz)) {
        std::fprintf(stderr, "ERROR: Failed reading %s binary: %s\n", label, path.c_str());
        std::exit(2);
    }
    std::fprintf(stderr, "[Vsoc_top] Preloaded %s (%lld bytes) at 0x%llx\n",
                 label, static_cast<long long>(sz), static_cast<unsigned long long>(addr));
}

int main(int argc, char **argv) {
    Verilated::commandArgs(argc, argv);

    std::string cpu_bin;
    std::string gpu_bin;
    std::string uart_log;
    std::string stats_json;
    uint64_t max_cycles = 5000000ULL;

    for (int i = 1; i < argc; ++i) {
        std::string arg = argv[i];
        if (arg == "--cpu-bin" && i + 1 < argc) {
            cpu_bin = argv[++i];
        } else if (arg == "--gpu-bin" && i + 1 < argc) {
            gpu_bin = argv[++i];
        } else if (arg == "--uart-log" && i + 1 < argc) {
            uart_log = argv[++i];
        } else if (arg == "--stats-json" && i + 1 < argc) {
            stats_json = argv[++i];
        } else if (arg == "--max-cycles" && i + 1 < argc) {
            max_cycles = std::strtoull(argv[++i], nullptr, 0);
        }
    }

    if (cpu_bin.empty()) {
        std::fprintf(stderr, "Usage: %s --cpu-bin <path> [--gpu-bin <path>] [--max-cycles N] [--uart-log <path>] [--stats-json <path>]\n", argv[0]);
        return 2;
    }

    g_dram.assign(DRAM_SIZE, 0);
    load_bin(cpu_bin, 0x80000000ULL, "CPU");
    load_bin(gpu_bin, 0x81000000ULL, "GPU");

    if (!uart_log.empty()) {
        g_uart_ofs.open(uart_log, std::ios::out | std::ios::trunc);
    }

    auto contextp = std::make_unique<VerilatedContext>();
    contextp->commandArgs(argc, argv);
    auto top = std::make_unique<Vsoc_top>(contextp.get(), "TOP");

    top->clk = 0;
    top->rst_n = 0;
    top->eval();

    // Hold reset low for 100 clock cycles
    for (uint64_t c = 0; c < 100; ++c) {
        top->clk = 1;
        top->eval();
        top->clk = 0;
        top->eval();
    }

    top->rst_n = 1;
    top->eval();

    uint64_t sim_cycles = 0;
    bool exited = false;
    uint32_t exit_code = 0;

    while (sim_cycles < max_cycles && !Verilated::gotFinish()) {
        top->clk = 1;
        top->eval();
        top->clk = 0;
        top->eval();
        sim_cycles++;

        if (top->sim_exit_valid) {
            exited = true;
            exit_code = static_cast<uint32_t>(top->sim_exit_code);
            break;
        }
    }

    top->final();

    if (!stats_json.empty()) {
        std::ofstream ofs(stats_json, std::ios::out | std::ios::trunc);
        ofs << "{\n"
            << "  \"sim_cycles\": " << sim_cycles << ",\n"
            << "  \"soc_cycles_reg\": " << static_cast<uint64_t>(top->soc_cycles) << ",\n"
            << "  \"mem_read_reqs\": " << static_cast<uint64_t>(top->stat_mem_read_reqs) << ",\n"
            << "  \"mem_write_reqs\": " << static_cast<uint64_t>(top->stat_mem_write_reqs) << ",\n"
            << "  \"exited\": " << (exited ? "true" : "false") << ",\n"
            << "  \"exit_code\": " << exit_code << "\n"
            << "}\n";
    }

    std::fprintf(stderr, "[Vsoc_top] exited=%d exit_code=%u sim_cycles=%llu\n",
                 exited ? 1 : 0, exit_code, static_cast<unsigned long long>(sim_cycles));

    if (!exited) {
        return 3;
    }
    return static_cast<int>(exit_code);
}
