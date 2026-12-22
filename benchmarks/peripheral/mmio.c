#include "soc_runtime.h"

int main(void) {
    unsigned errors = 0;
    noc_snapshot_t before, after;
    soc_noc_read_snapshot(&before);
    uint64_t start = soc_periph_cycles(), prev = start;
    for (unsigned i = 0; i < 16; ++i) {
        uint32_t status = mmio_read32(SOC_UART_BASE + SOC_UART_STAT_OFF);
        uint64_t now = soc_periph_cycles();
        if (status != 4 || now <= prev) ++errors;
        prev = now;
    }
    soc_noc_read_snapshot(&after);
    // CPU (0,0) -> peripheral (0,1), with responses on the reverse path.
    if (after.vn_req_flits[0] <= before.vn_req_flits[0] ||
        after.vn_rsp_flits[2] <= before.vn_rsp_flits[2]) ++errors;
    soc_emit_metric("poll_cycles", prev - start);
    soc_emit_metric("errors", errors);
    uart_puts(errors ? "[FAIL] mmio\n" : "[PASS] mmio\n");
    return errors != 0;
}
