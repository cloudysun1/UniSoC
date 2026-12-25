// Distinct, deterministic data for read addresses. The test drives writes to
// disjoint lines and checks write commands, masks and payloads at DFI.
#include "svdpi.h"
#include <cstdint>
extern "C" void dpi_dram_read256(uint64_t addr, svBitVecVal *data) {
    for (unsigned i = 0; i < 8; ++i) data[i] = addr + 4*i;
}
extern "C" void dpi_dram_write256(uint64_t, const svBitVecVal*, uint32_t) {}
