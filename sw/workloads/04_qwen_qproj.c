#include "qwen_fixture.h"
#include "soc_runtime.h"

__asm__(".pushsection .rodata\n.balign 64\nqref:\n"
        ".incbin \"" QDIR "output.f32\"\n.popsection");
extern const float qref[QROWS];

int main(void) {
    uart_puts("[BENCH] " QBENCH " " QSHAPE " FP32\n");
    volatile float *partials = (volatile float *)SOC_SHARED_BUF_BASE;
    for (unsigned i = 0; i < QROWS * 16; ++i) partials[i] = __builtin_nanf("");
    soc_l3_flush_shared();
    noc_snapshot_t s0, s1;
    soc_noc_read_snapshot(&s0);
    uint64_t start = soc_io_rdcycle();
    vx_launch_kernel(SOC_GPU_KERNEL_BASE, SOC_GPU_KERNEL_ENTRY, SOC_SHARED_ARG_BASE, QROWS, 16);
    uint64_t gpu = vx_wait_done();
    uint64_t done = soc_io_rdcycle();
    soc_noc_read_snapshot(&s1);
    soc_l3_flush_shared();
    float outputs[QROWS];
    for (unsigned r = 0; r < QROWS; ++r) {
        float sum = 0;
        for (unsigned l = 0; l < 16; ++l) sum += partials[r * 16 + l];
        outputs[r] = sum;
    }
    __asm__ volatile("" ::: "memory");
    uint64_t end = soc_rdcycle();
    unsigned errors = 0;
    for (unsigned r = 0; r < QROWS; ++r) {
        if (!(__builtin_fabsf(outputs[r] - qref[r]) <= 1e-5f)) ++errors;
        union { float f; uint32_t u; } bits = { .f = outputs[r] };
        uart_puts("[QROW] ");
        uart_put_dec(bits.u);
        uart_putc('\n');
    }
    soc_emit_metric("gpu_cycles", gpu);
    soc_emit_metric("offload_wall_cycles", done - start);
    soc_emit_metric("projection_cycles", end - start);
    soc_emit_noc_delta("gpu", &s0, &s1);
    soc_emit_metric("errors", errors);
    uart_puts(errors ? "[FAIL] " QBENCH "\n" : "[PASS] " QBENCH "\n");
    return errors != 0;
}
