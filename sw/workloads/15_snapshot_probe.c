#include <stdint.h>
#include "soc_runtime.h"

/* Compare steady-state uncached read spacing at the NoC performance page.
 * The two sample lengths remove the fixed costs of the fences and timer. */
__attribute__((noinline)) static uint64_t sample(unsigned n, uint64_t *acc) {
    uint64_t sum = 0;
    __asm__ volatile("fence iorw, iorw" ::: "memory");
    uint64_t start = soc_rdcycle();
    for (unsigned k = 0; k < n; ++k)
        sum += mmio_read64(SOC_NOC_PERF_BASE + SOC_NOC_MEM_RD_OFF);
    __asm__ volatile("fence iorw, iorw" ::: "memory");
    uint64_t end = soc_rdcycle();
    *acc += sum;
    return end - start;
}
int main(void) {
    uint64_t acc = 0;
    sample(16, &acc);
    uint64_t short_run = sample(32, &acc);
    uint64_t long_run = sample(64, &acc);
    uint64_t errors = !acc || long_run <= short_run;
    uint64_t total = soc_periph_cycles();
    soc_emit_metric("snapshot_32_cycles", short_run);
    soc_emit_metric("snapshot_64_cycles", long_run);
    soc_emit_metric("total_soc_cycles", total);
    soc_emit_metric("errors", errors);
    uart_puts(errors ? "[FAIL] 15_snapshot_probe\n" : "[PASS] 15_snapshot_probe\n");
    return errors != 0;
}
