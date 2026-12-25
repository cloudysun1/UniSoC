#include "soc_runtime.h"

// The input image has one next pointer per cache line, in a single cycle.
__asm__(".pushsection .rodata\n.balign 64\nlinks:\n"
        ".incbin \"out/generalization/fw/links.bin\"\n.popsection");
extern const volatile uint32_t links[1024][16];

int main(void) {
    uint64_t errors = 0, elapsed[2];
    for (int pass=0; pass<2; ++pass) {
        uint32_t p = 0, sum = 0;
        __asm__ volatile("fence rw,rw" ::: "memory");
        uint64_t start = soc_rdcycle();
        for (int i=0; i<1024; ++i) {
            p = links[p][0];
            sum += p;
        }
        __asm__ volatile("fence rw,rw" ::: "memory");
        elapsed[pass] = soc_rdcycle() - start;
        if (p || sum != 1024*1023/2) ++errors;
    }
    uint64_t total = soc_periph_cycles();
    soc_emit_metric("cold_cycles",elapsed[0]);
    soc_emit_metric("warm_cycles",elapsed[1]);
    soc_emit_metric("roi_cycles",elapsed[0]+elapsed[1]);
    soc_emit_metric("total_soc_cycles",total);
    soc_emit_metric("errors",errors);
    uart_puts(errors ? "[FAIL] chase\n" : "[PASS] chase\n");
    return errors != 0;
}
