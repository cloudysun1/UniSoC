#include <stdint.h>
#include "soc_runtime.h"

#define VEC_N         1024U
#define SAXPY_ALPHA   3

typedef struct {
  uint64_t x_addr;
  uint64_t y_addr;
  int32_t alpha;
  uint32_t n;
} saxpy_args_t;

static void init_saxpy_buffers(volatile int32_t *x, volatile int32_t *y,
                               volatile saxpy_args_t *args,
                               uint64_t x_addr, uint64_t y_addr) {
  for (uint32_t i = 0; i < VEC_N; ++i) {
    x[i] = (int32_t)(i + 1);
    y[i] = (int32_t)(i * 2 + 5);
  }
  args->x_addr = x_addr;
  args->y_addr = y_addr;
  args->alpha  = SAXPY_ALPHA;
  args->n      = VEC_N;
}

int main(void) {
  uart_puts("[BENCH] 11_launch_probe start\n");

  volatile saxpy_args_t *args = (volatile saxpy_args_t *)SOC_SHARED_ARG_BASE;
  uint64_t x_addr = SOC_SHARED_BUF_BASE;
  uint64_t y_addr = SOC_SHARED_BUF_BASE + 0x1000ULL;
  volatile int32_t *x = (volatile int32_t *)x_addr;
  volatile int32_t *y = (volatile int32_t *)y_addr;

  const char *const names[] = {"launch_a_cycles", "launch_b_cycles",
                               "launch_c_cycles", "launch_d_cycles"};
  uint64_t elapsed[4], errors = 0;
  for (unsigned k = 0; k < 4; ++k) {
    init_saxpy_buffers(x, y, args, x_addr, y_addr);
    soc_l3_flush_shared();
    /* Vary the time relative to controller refresh without changing the kernel. */
    for (unsigned n = 0; n < k * 251; ++n)
      __asm__ volatile("nop");
    vx_launch_kernel(SOC_GPU_KERNEL_BASE, SOC_GPU_KERNEL_ENTRY,
                     SOC_SHARED_ARG_BASE, 64U, 16U);
    elapsed[k] = vx_wait_done();
    soc_l3_flush_shared();
    for (uint32_t i = 0; i < VEC_N; ++i) {
      int32_t expected = SAXPY_ALPHA * (int32_t)(i + 1) + (int32_t)(i * 2 + 5);
      errors += y[i] != expected;
    }
  }
  uint64_t total = soc_periph_cycles();
  for (unsigned k = 0; k < 4; ++k)
    soc_emit_metric(names[k], elapsed[k]);
  soc_emit_metric("total_soc_cycles", total);
  soc_emit_metric("errors", errors);
  uart_puts(errors ? "[FAIL] 11_launch_probe\n" : "[PASS] 11_launch_probe\n");
  return errors != 0;
}
