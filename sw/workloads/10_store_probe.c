#include <stdint.h>
#include "soc_runtime.h"

/* Each sweep uses a separate cold address range. Keep the loop body and
 * fence identical across sizes, and verify after all timed stores. */
static const char *const metrics[] = {
    "write_4k_cycles", "write_8k_cycles", "write_16k_cycles",
    "write_32k_cycles", "write_64k_cycles"
};
static volatile uint64_t *buffer(unsigned i) {
    return (volatile uint64_t *)(SOC_SHARED_BUF_BASE + i * 0x40000ULL);
}
static uint64_t value(uint64_t i) {
    return (i * 0x9E3779B97F4A7C15ULL) ^ 0xA5A55A5A12345678ULL;
}
int main(void) {
    uint64_t elapsed[5], errors = 0;
    for (unsigned k = 0; k < 5; ++k) {
        volatile uint64_t *p = buffer(k);
        uint64_t count = 512ULL << k;
        uint64_t start = soc_rdcycle();
        for (uint64_t i = 0; i < count; ++i)
            p[i] = value(i);
        __asm__ volatile("fence rw, rw" ::: "memory");
        elapsed[k] = soc_rdcycle() - start;
    }
    for (unsigned k = 0; k < 5; ++k) {
        volatile uint64_t *p = buffer(k);
        for (uint64_t i = 0; i < (512ULL << k); ++i)
            errors += p[i] != value(i);
    }
    uint64_t total = soc_periph_cycles();
    for (unsigned k = 0; k < 5; ++k)
        soc_emit_metric(metrics[k], elapsed[k]);
    soc_emit_metric("total_soc_cycles", total);
    soc_emit_metric("errors", errors);
    uart_puts(errors ? "[FAIL] 10_store_probe\n" : "[PASS] 10_store_probe\n");
    return errors != 0;
}
