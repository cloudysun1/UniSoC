#include "soc_mmap.h"

.section .text.init, "ax"
.global _start
.type _start, @function
_start:
#if SOC_CPU_CORES > 1
  /* The existing single-thread tests own one stack and one exit register. */
  csrr t0, mhartid
  bnez t0, 3f
#endif
  /* Disable interrupts cleanly */
  csrw mie, zero
  csrw mip, zero

  /* Enable floating-point unit: mstatus.FS = Dirty (3 << 13 = 0x6000) */
  li t0, 0x6000
  csrs mstatus, t0

  /* Initialize global pointer and stack pointer */
  .option push
  .option norelax
  la gp, __global_pointer$
  .option pop

  li sp, SOC_CPU_STACK_TOP

  /* Clear .bss */
  la t0, __bss_start
  la t1, __bss_end
1:
  bgeu t0, t1, 2f
  sd zero, 0(t0)
  addi t0, t0, 8
  j 1b
2:

  /* Call C entry point */
  call main

  /* Write ((exit_code << 1) | 1) to simulation exit register */
  li t0, SOC_UART_BASE
  li t1, SOC_SIM_EXIT_OFF
  add t0, t0, t1
  slli a0, a0, 1
  ori a0, a0, 1
  sd a0, 0(t0)
  fence ow, ow

3:
  wfi
  j 3b
.size _start, .-_start
