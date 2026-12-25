#include "soc_runtime.h"

#ifdef MATMUL
#define NAME "gemm"
#define BLOCKS 16
#else
#ifdef MIXED
#define NAME "mixed"
#else
#define NAME "gather"
#endif
#define BLOCKS 64
static unsigned perm(unsigned x) {
    unsigned y = 0;
    for (int i=0; i<10; ++i) y = (y<<1) | ((x>>i)&1);
    return y;
}
#endif
int main(void) {
    unsigned errors = 0;
#ifdef MATMUL
    volatile float *a = (volatile float *)SOC_SHARED_BUF_BASE;
    volatile float *b = (volatile float *)(SOC_SHARED_BUF_BASE+4096);
    volatile float *c = (volatile float *)(SOC_SHARED_BUF_BASE+8192);
    for (int i=0; i<512; ++i) {
        a[i] = (i/32+1) + (i%32)%5;
        b[i] = (i%16-7) + (i/16)%3;
    }
    for (int i=0; i<256; ++i) c[i] = __builtin_nanf("");
#else
    volatile uint32_t *a = (volatile uint32_t *)SOC_SHARED_BUF_BASE;
    volatile uint32_t *b = (volatile uint32_t *)(SOC_SHARED_BUF_BASE+4096);
    volatile uint32_t *c = (volatile uint32_t *)(SOC_SHARED_BUF_BASE+8192);
    for (unsigned i=0; i<1024; i++) {
        a[i] = i*31+17;
        b[i] = perm(i);
        c[i] = ~0U;
    }
#endif
    soc_l3_flush_shared();
    noc_snapshot_t s0,s1;
    soc_noc_read_snapshot(&s0);
    uint64_t t0 = soc_io_rdcycle();
    vx_launch_kernel(SOC_GPU_KERNEL_BASE,SOC_GPU_KERNEL_ENTRY,SOC_SHARED_ARG_BASE,BLOCKS,16);
#ifdef MIXED
    volatile uint64_t *r = (volatile uint64_t *)0x90000000ULL;
    volatile uint64_t *w = (volatile uint64_t *)0x90200000ULL;
    uint64_t t1 = soc_rdcycle();
    for (unsigned i=0; i<768; ++i) w[8*i] = r[8*5*i] + 3*i+1;
    __asm__ volatile("fence rw,rw" ::: "memory");
    uint64_t cpu_cycles = soc_rdcycle()-t1;
#endif
    uint64_t gpu = vx_wait_done();
    uint64_t elapsed = soc_io_rdcycle()-t0;
    soc_noc_read_snapshot(&s1);
    soc_l3_flush_shared();
#ifdef MATMUL
    for (int i=0; i<256; ++i) {
        int ref = 0;
        for (int k=0; k<32; ++k)
            ref += (i/16+1+k%5)*(i%16-7+k%3);
        errors += (c[i] != (float)ref);
    }
#else
    for (unsigned i=0; i<1024; ++i)
        errors += (c[i] != ((perm(i)*31+17) ^ (i*7)));
#ifdef MIXED
    for (unsigned i=0; i<768; ++i) errors += (w[8*i] != 3*i+1);
#endif
#endif
    uint64_t total = soc_periph_cycles();
    soc_emit_metric("gpu_cycles",gpu);
    soc_emit_metric("roi_cycles",elapsed);
    soc_emit_metric("total_soc_cycles",total);
#ifdef MIXED
    soc_emit_metric("cpu_stream_cycles",cpu_cycles);
#endif
    soc_emit_noc_delta("gpu",&s0,&s1);
    soc_emit_metric("errors",errors);
    uart_puts(errors ? "[FAIL] " NAME "\n" : "[PASS] " NAME "\n");
    return errors != 0;
}
