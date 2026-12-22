#include "soc_mmap.h"

#define VX_CSR_MSCRATCH   0x340
#define VX_CSR_MHARTID    0xF14
#define VX_CSR_CTA_ENTRY  0xCE1
#define RISCV_CUSTOM0     0x0B

.section .init, "ax"
.global _start
.type   _start, @function
.global __vx_cta_entry
.type   __vx_cta_entry, @function

_start:
__vx_cta_entry:
  .option push
  .option norelax
  la    gp, __global_pointer$
  .option pop

  /* Set per-hart stack pointer: 0x81FF0000 - (mhartid << 13) [8 KB per thread] */
  li    sp, 0x81FF0000
  csrr  t0, VX_CSR_MHARTID
  slli  t1, t0, 13
  sub   sp, sp, t1

  /*
   * Mandatory 5-instruction (20-byte) KMU per-CTA dispatch & rewind window:
   * KMU re-enters the start of this 20-byte window for subsequent CTAs.
   */
  .option push
  .option norvc
  csrr  s11, VX_CSR_CTA_ENTRY
  csrr  a0, VX_CSR_MSCRATCH
  jalr  ra, s11, 0
  .insn r RISCV_CUSTOM0, 7, 0, x0, x0, x0  /* wsync */
  .insn r RISCV_CUSTOM0, 0, 0, x0, x0, x0  /* tmc x0 */
  .option pop

.size _start, .-_start

.section .text.trampoline, "ax"
.global __vx_kernel_trampoline
.type   __vx_kernel_trampoline, @function
__vx_kernel_trampoline:
  tail kernel_main
.size __vx_kernel_trampoline, .-__vx_kernel_trampoline
