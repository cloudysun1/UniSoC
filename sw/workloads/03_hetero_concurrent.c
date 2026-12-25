#include <stdint.h>
#include "soc_runtime.h"

#define VEC_N         1024U
#define SAXPY_ALPHA   3
#define CPU_LINES     4096ULL
#define CPU_BUF_A     0x90000000ULL /* 256 KB cold untouched DRAM (outside flush & chase regions) */
#define CPU_BUF_B     0x90100000ULL /* 256 KB cold untouched DRAM */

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
  uart_puts("[BENCH] 03_hetero_concurrent start (SAXPY N=1024 + CPU 4096-line DRAM stream)\n");

  volatile saxpy_args_t *args = (volatile saxpy_args_t *)SOC_SHARED_ARG_BASE;
  uint64_t x_addr = SOC_SHARED_BUF_BASE;
  uint64_t y_addr = SOC_SHARED_BUF_BASE + 0x1000ULL;
  volatile int32_t *x = (volatile int32_t *)x_addr;
  volatile int32_t *y = (volatile int32_t *)y_addr;

  volatile uint64_t *cpu_a = (volatile uint64_t *)CPU_BUF_A;
  volatile uint64_t *cpu_b = (volatile uint64_t *)CPU_BUF_B;

  /* Do NOT pre-populate cpu_a/cpu_b so Phase 2 streams cold DRAM lines instead of hitting 2 MB L2 */
  uint64_t errors = 0;

  /* ---------------- Phase 1: Solo Vortex GPU Baseline ---------------- */
  init_saxpy_buffers(x, y, args, x_addr, y_addr);
  soc_l3_flush_shared();

  noc_snapshot_t solo0, solo1;
  soc_noc_read_snapshot(&solo0);
  uint64_t solo_t0 = soc_io_rdcycle();

  vx_launch_kernel(SOC_GPU_KERNEL_BASE, SOC_GPU_KERNEL_ENTRY,
                   SOC_SHARED_ARG_BASE, 64U, 16U);
  /* Light polling to avoid stealing NoC bandwidth in solo baseline */
  uint64_t solo_gpu_cycles = 0;
  for (;;) {
    for (volatile int d = 0; d < 32; ++d) {
      __asm__ volatile("nop");
    }
    if (mmio_read64(SOC_VORTEX_BASE + VX_MMIO_STATUS) & VX_STATUS_DONE) {
      solo_gpu_cycles = mmio_read64(SOC_VORTEX_BASE + VX_MMIO_GPU_CYCLES);
      break;
    }
  }

  uint64_t solo_t1 = soc_io_rdcycle();
  soc_noc_read_snapshot(&solo1);
  soc_l3_flush_shared();

  for (uint32_t i = 0; i < VEC_N; ++i) {
    int32_t exp = SAXPY_ALPHA * (int32_t)(i + 1) + (int32_t)(i * 2 + 5);
    if (y[i] != exp) {
      errors++;
    }
  }

  /* -------- Phase 2: Concurrent Vortex GPU + CPU DRAM Stream -------- */
  init_saxpy_buffers(x, y, args, x_addr, y_addr);
  soc_l3_flush_shared();

  noc_snapshot_t conc0, conc1;
  soc_noc_read_snapshot(&conc0);
  uint64_t conc_t0 = soc_io_rdcycle();

  vx_launch_kernel(SOC_GPU_KERNEL_BASE, SOC_GPU_KERNEL_ENTRY,
                   SOC_SHARED_ARG_BASE, 64U, 16U);

  /* Concurrent CPU 64B-strided cold DRAM sweep (8192 lines miss 32 MB L3 -> NoC/DRAM contention) */
  uint64_t cpu_s0 = soc_rdcycle();
  uint64_t cpu_sum = 0;
  for (uint64_t l = 0; l < CPU_LINES; ++l) {
    uint64_t val = cpu_a[l * 8ULL];
    cpu_b[l * 8ULL] = ((l + 1ULL) * 17ULL) ^ 0x55555555ULL;
    cpu_sum += val;
  }
  __asm__ volatile("fence rw, rw" ::: "memory");
  uint64_t cpu_s1 = soc_rdcycle();

  uint64_t conc_gpu_cycles = vx_wait_done();
  uint64_t conc_t1 = soc_io_rdcycle();
  soc_noc_read_snapshot(&conc1);
  soc_l3_flush_shared();

  for (uint32_t i = 0; i < VEC_N; ++i) {
    int32_t exp = SAXPY_ALPHA * (int32_t)(i + 1) + (int32_t)(i * 2 + 5);
    if (y[i] != exp) {
      errors++;
    }
  }
  if (cpu_sum != 0ULL) {
    errors++;
  }
  for (uint64_t l = 0; l < CPU_LINES; ++l) {
    if (cpu_b[l * 8ULL] != (((l + 1ULL) * 17ULL) ^ 0x55555555ULL)) {
      errors++;
    }
  }

  soc_emit_metric("solo_gpu_cycles", solo_gpu_cycles);
  soc_emit_metric("solo_wall_cycles", solo_t1 - solo_t0);
  soc_emit_noc_delta("solo", &solo0, &solo1);

  soc_emit_metric("concurrent_gpu_cycles", conc_gpu_cycles);
  soc_emit_metric("cpu_stream_cycles", cpu_s1 - cpu_s0);
  soc_emit_metric("concurrent_total_cycles", conc_t1 - conc_t0);
  soc_emit_noc_delta("conc", &conc0, &conc1);

  soc_emit_metric("total_soc_cycles", soc_periph_cycles());
  soc_emit_metric("errors", errors);

  if (errors == 0) {
    uart_puts("[PASS] 03_hetero_concurrent (errors=0)\n");
    return 0;
  } else {
    uart_puts("[FAIL] 03_hetero_concurrent\n");
    return 1;
  }
}
