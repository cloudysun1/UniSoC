#include "soc_runtime.h"
#include "case.h"
#include "chain.h"

static __attribute__((noinline)) uint32_t compute(void) {
    uint32_t v=17;
#if OP == 0
    for(unsigned i=0;i<4096;i++) {
        v=(v^i)*1664525u+1013904223u;
        v^=v>>13;
    }
#elif OP == 1
    for(unsigned i=0;i<1536;i++)
        v=(v+0x7031ab7u)/(3u+(i&63u)) ^ (v<<7);
#elif OP == 2
    for(unsigned i=0;i<3072;i++) {
        if ((v>>11)&1u) v=v*5u+7u+i;
        else v=(v>>1)^0x885431d5u;
    }
#elif OP == 3
    float acc=0;
    for(unsigned i=0;i<2048;i++) acc+=arr[i]*arr[2047-i];
    v=(uint32_t)acc;
#elif OP == 4 || OP == 5
    v=walk(OP==4?256:2048);
#elif OP == 6
    for(unsigned i=0;i<4096;i++) v+=scan[i];
#elif OP == 7
    volatile uint32_t *d=(volatile uint32_t *)0x90000000ULL;
    for(unsigned i=0;i<192;i++) d[48*i]=i*17+13;
    __asm__ volatile("fence rw,rw":::"memory");
    for(unsigned i=0;i<192;i++) v+=d[48*i];
#endif
    return v;
}
int main(void) {
    unsigned errors=0;
#if OP == 5
    errors+=walk(256)!=32640u;
    __asm__ volatile("fence rw,rw" ::: "memory");
#endif
    uint64_t start=soc_io_rdcycle();
    uint32_t value=compute();
    __asm__ volatile(""::"r"(value):"memory");
    uint64_t elapsed=soc_io_rdcycle()-start;
    errors+=value!=REF;
    soc_emit_metric("roi_cycles",elapsed);
    soc_emit_metric("check",value);
    soc_emit_metric("errors",errors);
    uart_puts(errors?"[FAIL] " NAME "\n":"[PASS] " NAME "\n");
    return errors!=0;
}
