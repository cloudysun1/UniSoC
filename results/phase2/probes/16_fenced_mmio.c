#include <stdint.h>
#include "soc_runtime.h"

/* No kernel is running. DCR shadow and idle status are stable. */
int main(void) {
    uint64_t errors = 0;
    const uint64_t dcr = SOC_VORTEX_BASE + VX_MMIO_DCR_BASE +
                         4 * VX_DCR_KMU_GRID_DIM_X;
    const uint64_t status = SOC_VORTEX_BASE + VX_MMIO_STATUS;
    uint64_t times[2][4];
    for (unsigned pass = 0; pass < 2; ++pass) {
        uint64_t t0 = soc_rdcycle();
        for (unsigned i = 0; i < 32; ++i)
            mmio_write32(dcr, i + 1);
        __asm__ volatile("fence ow, ow" ::: "memory");
        uint64_t t1 = soc_rdcycle();
        for (unsigned i = 0; i < 32; ++i)
            errors += (mmio_read64(status) & 1) != 0;
        __asm__ volatile("fence iorw, iorw" ::: "memory");
        uint64_t t2 = soc_rdcycle();
        for (unsigned i = 0; i < 32; ++i) {
            mmio_write64(SOC_VORTEX_BASE + VX_MMIO_CTRL, 0);
            __asm__ volatile("fence ow, ow" ::: "memory");
        }
        uint64_t t3 = soc_rdcycle();
        for (volatile int d = 0; d < 32; ++d)
            __asm__ volatile("nop");
        uint64_t t4 = soc_rdcycle();
        times[pass][0] = t1 - t0;
        times[pass][1] = t2 - t1;
        times[pass][2] = t3 - t2;
        times[pass][3] = t4 - t3;
        errors += mmio_read32(dcr) != 32;
    }
    uint64_t total = soc_periph_cycles();
    soc_emit_metric("cold_dcr_cycles", times[0][0]);
    soc_emit_metric("cold_status_cycles", times[0][1]);
    soc_emit_metric("cold_ctrl_cycles", times[0][2]);
    soc_emit_metric("cold_spin_cycles", times[0][3]);
    soc_emit_metric("dcr_cycles", times[1][0]);
    soc_emit_metric("status_cycles", times[1][1]);
    soc_emit_metric("ctrl_cycles", times[1][2]);
    soc_emit_metric("spin_cycles", times[1][3]);
    soc_emit_metric("total_soc_cycles", total);
    soc_emit_metric("errors", errors);
    uart_puts(errors ? "[FAIL] 16_fenced_mmio\n" : "[PASS] 16_fenced_mmio\n");
    return errors != 0;
}
