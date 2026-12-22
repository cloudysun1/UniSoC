#include "qwen_fixture.h"
#include <stdint.h>
#include "soc_mmap.h"

// Preload immutable fixture data together with the kernel in shared DRAM.
__asm__(".pushsection .rodata\n.balign 64\nqweights:\n"
        ".incbin \"" QDIR "weights.f32\"\n"
        "qinput:\n.incbin \"" QDIR "input.f32\"\n.popsection");
extern const float qweights[QROWS][4096], qinput[QINPUTS][4096];

void kernel_main(void) {
    uintptr_t row, lane;
    __asm__ volatile("csrr %0, 0xCD6" : "=r"(row));
    __asm__ volatile("csrr %0, 0xCD3" : "=r"(lane));
    float sum = 0;
    #pragma GCC unroll 8
    for (unsigned i = lane; i < 4096; i += 16)
        sum += qweights[row][i] * qinput[row % QINPUTS][i];
    ((volatile float *)SOC_SHARED_BUF_BASE)[16 * row + lane] = sum;
}
