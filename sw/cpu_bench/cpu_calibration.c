#include "soc_runtime.h"

/* Read the same peripheral counter on both simulators. A trailing rdcycle
 * alone can retire before outstanding UART stores reach the device. */
int main(void) {
  uart_puts("start\n");
  uint64_t t0 = soc_periph_cycles();
  for (unsigned i = 0; i < 128; ++i)
    uart_putc('w');
  __asm__ volatile("fence iorw, iorw" ::: "memory");
  uint64_t t1 = soc_periph_cycles();
  for (unsigned i = 0; i < 128; ++i)
    (void)soc_periph_cycles();
  uint64_t t2 = soc_periph_cycles();
  uart_puts("\n");
  soc_emit_metric("boot_to_first_read_cycles", t0);
  soc_emit_metric("uart_write_cycles", t1 - t0);
  soc_emit_metric("mmio_read_cycles", t2 - t1);

  uint32_t result[4];
  uintptr_t vl;
  __asm__ volatile(
      "li t0, 0x600\n"
      "csrs mstatus, t0\n"
      "vsetivli %0, 4, e32, m1, ta, ma\n"
      "vmv.v.i v8, 7\n"
      "vadd.vi v9, v8, 4\n"
      "vse32.v v9, (%1)\n"
      : "=&r"(vl) : "r"(result) : "t0", "v8", "v9", "memory");
  soc_emit_metric("vl", vl);
  unsigned errors = vl != 4;
  if (!errors) {
    for (unsigned i = 0; i < 4; ++i)
      errors += result[i] != 11;
  }
  soc_emit_metric("errors", errors);
  uart_puts(errors ? "[FAIL] cpu_calibration\n" : "[PASS] cpu_calibration\n");
  return errors != 0;
}
