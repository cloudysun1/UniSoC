#define DEVICE
#include "soc_mmap.h"
#include <stdint.h>
#include "case.h"

void kernel_main(void) {
    uintptr_t block,lane;
    __asm__ volatile("csrr %0,0xCD6":"=r"(block));
    __asm__ volatile("csrr %0,0xCD3":"=r"(lane));
    unsigned i=16u*block+lane;
    uint32_t z;
#if OP == 8
    z=x[i];
#elif OP == 9
    z=x[(i%16)*16+i/16];
#elif OP == 10
    z=x[idx[i]];
#elif OP == 11
    z=x[i]+7*y[i];
#elif OP == 12
    float a=x[i],b=y[i];
    for(unsigned k=0;k<64;k++) a=a+b*3.0f;
    z=(uint32_t)a;
#elif OP == 13
    float acc=0;
    for(unsigned k=0;k<16;k++) acc+=(float)x[block*16+k]*(float)y[k*16+lane];
    z=(uint32_t)acc;
#elif OP == 14
    z=x[i]+2*x[i+1]+x[i+2];
#elif OP == 15
    z=x[i];
    for(unsigned k=0;k<32;k++) z=((z<<5)|(z>>27))^(0x9e3779b9u+k);
#endif
    ((volatile uint32_t *)SOC_SHARED_BUF_BASE)[i]=z;
}
