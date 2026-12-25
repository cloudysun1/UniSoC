#include <stdint.h>
#include "soc_mmap.h"
void kernel_main(void) {
    uintptr_t block,lane;
    __asm__ volatile("csrr %0, 0xCD6":"=r"(block));
    __asm__ volatile("csrr %0, 0xCD3":"=r"(lane));
    unsigned i=block*16+lane;
    volatile uint32_t *v=(volatile uint32_t *)SOC_SHARED_BUF_BASE;
    v[1024+i]=v[i]*13u+55u;
}
