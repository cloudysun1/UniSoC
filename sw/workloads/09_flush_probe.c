#include <stdint.h>
#include "soc_runtime.h"

/* Same 16 KiB handoff window as the GPU tests. Time fenced operations and
 * emit the measurements only after the last timed interval. */
static uint64_t measure_flush(void) {
    uint64_t start = soc_rdcycle();
    soc_l3_flush_shared();
    return soc_rdcycle() - start;
}

int main(void) {
    volatile uint64_t *p = (volatile uint64_t *)SOC_SHARED_ARG_BASE;
    uart_puts("[BENCH] 09_flush_probe start\n");
    uint64_t t0 = soc_rdcycle();
    for (unsigned i=0; i<256; ++i) p[i*8] = 17ULL*i + 1;
    __asm__ volatile("fence rw, rw" ::: "memory");
    uint64_t init = soc_rdcycle()-t0;
    uint64_t dirty = measure_flush();
    uint64_t absent = measure_flush();
    uint64_t errors = 0;
    t0 = soc_rdcycle();
    for (unsigned i=0; i<256; ++i) errors += p[i*8] != 17ULL*i+1;
    uint64_t reload = soc_rdcycle()-t0;
    uint64_t clean = measure_flush();
    uint64_t absent2 = measure_flush();
    soc_emit_metric("init_cycles",init);
    soc_emit_metric("dirty_cycles",dirty);
    soc_emit_metric("absent_cycles",absent);
    soc_emit_metric("reload_cycles",reload);
    soc_emit_metric("clean_cycles",clean);
    soc_emit_metric("absent2_cycles",absent2);
    soc_emit_metric("total_soc_cycles",soc_periph_cycles());
    soc_emit_metric("errors",errors);
    uart_puts(errors ? "[FAIL] 09_flush_probe\n" : "[PASS] 09_flush_probe\n");
    return errors != 0;
}
