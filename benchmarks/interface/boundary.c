#include "soc_runtime.h"
/* Count the cost of draining reads on each side of a timer sample. */
#define FENCE() __asm__ volatile("fence iorw,iorw" ::: "memory")
static __attribute__((noinline)) uint64_t sample(unsigned n, unsigned sync, uint64_t *elapsed) {
    uint64_t sum=0;
    FENCE();
    uint64_t a=soc_rdcycle();
    for(unsigned i=0;i<n;i++) sum+=mmio_read64(SOC_NOC_PERF_BASE+SOC_NOC_MEM_RD_OFF);
    if(sync) FENCE();
    uint64_t b=soc_rdcycle();
    FENCE();
    uint64_t c=soc_rdcycle();
    elapsed[0]=b-a; elapsed[1]=c-b;
    return sum;
}
int main(void){
    uint64_t t[5][2];
    uint64_t s=sample(4,1,t[0]);
    s+=sample(8,0,t[1]);
    s+=sample(8,1,t[2]);
    s+=sample(18,0,t[3]);
    s+=sample(18,1,t[4]);
    const char *keys[]={"raw8","sync8","raw18","sync18"};
    for(int i=1;i<=4;i++){
        soc_emit_metric(keys[i-1],t[i][0]);
        soc_emit_metric(i==1?"drain8":i==2?"done8":i==3?"drain18":"done18",t[i][1]);
    }
    soc_emit_metric("errors",s==0);
    uart_puts(s?"[PASS] boundary\n":"[FAIL] boundary\n");
    return !s;
}
