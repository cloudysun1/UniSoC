#include "soc_runtime.h"
#ifdef CONCURRENT
#define NAME "stride"
#define BLOCKS 24
#else
#define NAME "affine"
#define BLOCKS 12
#endif
int main(void) {
    volatile uint32_t *v=(volatile uint32_t *)SOC_SHARED_BUF_BASE;
    for (unsigned i=0;i<BLOCKS*16;i++) v[i]=i*17+9;
    soc_l3_flush_shared();
    uint64_t start=soc_rdcycle();
    vx_launch_kernel(SOC_GPU_KERNEL_BASE,SOC_GPU_KERNEL_ENTRY,SOC_SHARED_ARG_BASE,BLOCKS,16);
#ifdef CONCURRENT
    volatile uint64_t *src=(volatile uint64_t *)0x90000000ULL;
    volatile uint64_t *dst=(volatile uint64_t *)0x90200000ULL;
    uint64_t t=soc_rdcycle();
    for (unsigned i=0;i<128;i++) dst[8*i]=src[16*i]+i+7;
    __asm__ volatile("fence rw,rw":::"memory");
    uint64_t cpu=soc_rdcycle()-t;
#endif
    uint64_t gpu=vx_wait_done();
    uint64_t wall=soc_rdcycle()-start;
    soc_l3_flush_shared();
    unsigned errors=0;
    for (unsigned i=0;i<BLOCKS*16;i++) errors+=v[1024+i]!=(i*17+9)*13+55;
#ifdef CONCURRENT
    for (unsigned i=0;i<128;i++) errors+=dst[8*i]!=i+7;
    soc_emit_metric("cpu_cycles",cpu);
#endif
    soc_emit_metric("gpu_cycles",gpu);
    soc_emit_metric("roi_cycles",wall);
    soc_emit_metric("errors",errors);
    uart_puts(errors ? "[FAIL] " NAME "\n":"[PASS] " NAME "\n");
    return errors!=0;
}
