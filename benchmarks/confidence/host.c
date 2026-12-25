#include "soc_runtime.h"
#include "case.h"
#if STREAM==4
#define USE_CHAIN
#include "chain.h"
#endif
int main(void) {
    unsigned errors=0;
    uint64_t start=soc_io_rdcycle();
    vx_launch_kernel(SOC_GPU_KERNEL_BASE,SOC_GPU_KERNEL_ENTRY,SOC_SHARED_ARG_BASE,N/16,16);
#if STREAM
    volatile uint64_t *a=(volatile uint64_t *)0x90000000ULL;
    volatile uint64_t *b=(volatile uint64_t *)0x90200000ULL;
    uint64_t sum=0,t=soc_io_rdcycle();
#if STREAM==1
    for(unsigned i=0;i<384;i++) sum+=a[i*8];
#elif STREAM==2
    for(unsigned i=0;i<128;i++) b[24*i]=17*i+5;
#elif STREAM==3
    for(unsigned i=0;i<256;i++) b[8*i]=a[40*i]+17*i+5;
#elif STREAM==4
    sum=walk(256);
#endif
    __asm__ volatile(""::"r"(sum):"memory");
    uint64_t cpu=soc_io_rdcycle()-t;
#endif
    uint64_t gpu=vx_wait_done();
    uint64_t elapsed=soc_io_rdcycle()-start;
    volatile uint32_t *dst=(volatile uint32_t *)SOC_SHARED_BUF_BASE;
    for(unsigned i=0;i<N;i++) errors+=dst[i]!=expected[i];
#if STREAM
    errors+=sum!=(STREAM==4?32640u:0u);
#if STREAM==2 || STREAM==3
    for(unsigned i=0;i<(STREAM==2?128:256);i++)
        errors+=b[(STREAM==2?24:8)*i]!=17*i+5;
#endif
    soc_emit_metric("cpu_cycles",cpu);
#endif
    soc_emit_metric("roi_cycles",elapsed);
    soc_emit_metric("gpu_cycles",gpu);
    soc_emit_metric("errors",errors);
    uart_puts(errors?"[FAIL] " NAME "\n":"[PASS] " NAME "\n");
    return errors!=0;
}
