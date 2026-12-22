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

static inline void launch_at(uint64_t when, uint64_t startup_addr,
                                    uint64_t kernel_entry,
                                    uint64_t arg_addr,
                                    uint32_t grid_x,
                                    uint32_t block_x) {
  /* Reset GPU cleanly before programming DCRs (account for VX_CFG_RESET_DELAY=8 + reset relay) */
  mmio_write64(SOC_VORTEX_BASE + VX_MMIO_CTRL, VX_CTRL_RESET);
  __asm__ volatile("fence ow, ow" ::: "memory");
  for (volatile int d = 0; d < 32; ++d) {
    __asm__ volatile("nop");
  }
  mmio_write64(SOC_VORTEX_BASE + VX_MMIO_CTRL, 0ULL);
  __asm__ volatile("fence ow, ow" ::: "memory");
  for (volatile int d = 0; d < 32; ++d) {
    __asm__ volatile("nop");
  }

  vx_dcr_write(VX_DCR_KMU_STARTUP_ADDR0, (uint32_t)(startup_addr & 0xFFFFFFFFU));
  vx_dcr_write(VX_DCR_KMU_STARTUP_ADDR1, (uint32_t)(startup_addr >> 32));
  vx_dcr_write(VX_DCR_KMU_KERNEL_ENTRY0, (uint32_t)(kernel_entry & 0xFFFFFFFFU));
  vx_dcr_write(VX_DCR_KMU_KERNEL_ENTRY1, (uint32_t)(kernel_entry >> 32));
  vx_dcr_write(VX_DCR_KMU_STARTUP_ARG0,  (uint32_t)(arg_addr & 0xFFFFFFFFU));
  vx_dcr_write(VX_DCR_KMU_STARTUP_ARG1,  (uint32_t)(arg_addr >> 32));

  vx_dcr_write(VX_DCR_KMU_BLOCK_DIM_X, block_x);
  vx_dcr_write(VX_DCR_KMU_BLOCK_DIM_Y, 1U);
  vx_dcr_write(VX_DCR_KMU_BLOCK_DIM_Z, 1U);
  vx_dcr_write(VX_DCR_KMU_GRID_DIM_X,  grid_x);
  vx_dcr_write(VX_DCR_KMU_GRID_DIM_Y,  1U);
  vx_dcr_write(VX_DCR_KMU_GRID_DIM_Z,  1U);

  vx_dcr_write(VX_DCR_KMU_LMEM_SIZE,   0U);
  vx_dcr_write(VX_DCR_KMU_BLOCK_SIZE,  block_x);
  vx_dcr_write(VX_DCR_KMU_WARP_STEP_X, (block_x > 0U) ? (4U % block_x) : 0U);
  vx_dcr_write(VX_DCR_KMU_WARP_STEP_Y, 0U);
  vx_dcr_write(VX_DCR_KMU_WARP_STEP_Z, 0U);
  vx_dcr_write(VX_DCR_KMU_CLUSTER_DIM_X, 1U);
  vx_dcr_write(VX_DCR_KMU_CLUSTER_DIM_Y, 1U);
  vx_dcr_write(VX_DCR_KMU_CLUSTER_DIM_Z, 1U);

  __asm__ volatile("fence ow, ow" ::: "memory");
  for (volatile int d = 0; d < 16; ++d) {
    __asm__ volatile("nop");
  }
  while (soc_periph_cycles() < when) {}
  mmio_write64(SOC_VORTEX_BASE + VX_MMIO_CTRL, VX_CTRL_START);
}

int main(void) {
  uart_puts("[BENCH] 13_timed_launch start\n");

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
    /* Allow 11 refresh intervals between launches, alternating two phases. */
    const uint64_t target = (6 + 11 * k) * 7815ULL + (k & 1 ? 6500 : 2400);
    if (soc_periph_cycles() >= target) ++errors;
    launch_at(target, SOC_GPU_KERNEL_BASE, SOC_GPU_KERNEL_ENTRY,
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
  uart_puts(errors ? "[FAIL] 13_timed_launch\n" : "[PASS] 13_timed_launch\n");
  return errors != 0;
}
