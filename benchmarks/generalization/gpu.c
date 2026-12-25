#include <stdint.h>
#include "soc_mmap.h"

void kernel_main(void) {
    uintptr_t block, lane;
    __asm__ volatile("csrr %0, 0xCD6" : "=r"(block));
    __asm__ volatile("csrr %0, 0xCD3" : "=r"(lane));
    unsigned gid = 16*block + lane;
#ifdef MATMUL
    const float *a = (const float *)SOC_SHARED_BUF_BASE;
    const float *b = (const float *)(SOC_SHARED_BUF_BASE + 4096);
    volatile float *c = (volatile float *)(SOC_SHARED_BUF_BASE + 8192);
    float sum = 0;
    for (unsigned k=0; k<32; ++k)
        sum += a[block*32+k] * b[k*16+lane];
    c[gid] = sum;
#else
    const uint32_t *x = (const uint32_t *)SOC_SHARED_BUF_BASE;
    const uint32_t *index = (const uint32_t *)(SOC_SHARED_BUF_BASE + 4096);
    volatile uint32_t *z = (volatile uint32_t *)(SOC_SHARED_BUF_BASE + 8192);
    z[gid] = x[index[gid]] ^ (gid*7);
#endif
}
