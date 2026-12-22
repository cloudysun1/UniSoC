#include <stdint.h>
#include "soc_runtime.h"

#define MAT_N 24

static double mat_a[MAT_N][MAT_N] __attribute__((aligned(64)));
static double mat_b[MAT_N][MAT_N] __attribute__((aligned(64)));
static double mat_c[MAT_N][MAT_N] __attribute__((aligned(64)));
static double mat_warm[MAT_N][MAT_N] __attribute__((aligned(64)));

static __attribute__((noinline)) void dgemm_24(const double a[MAT_N][MAT_N],
                                             const double b[MAT_N][MAT_N],
                                             double c[MAT_N][MAT_N]) {
  for (int i = 0; i < MAT_N; ++i) {
    for (int j = 0; j < MAT_N; ++j) {
      double sum = 0.0;
      for (int k = 0; k < MAT_N; ++k) {
        sum += a[i][k] * b[k][j];
      }
      c[i][j] = sum;
    }
  }
}

int main(void) {
  uart_puts("[BENCH] cpu_02_fp_compute start (DGEMM 24x24)\n");

  for (int i = 0; i < MAT_N; ++i) {
    for (int j = 0; j < MAT_N; ++j) {
      mat_a[i][j] = (double)(((i + j) % 7) + 1);
      mat_b[i][j] = (double)(((i * 3 + j) % 5) + 1);
      mat_c[i][j] = 0.0;
      mat_warm[i][j] = 0.0;
    }
  }

  /* Warmup FPU + I-cache + L1D (total working set ~13.5 KB < 64 KB L1D) */
  dgemm_24(mat_a, mat_b, mat_warm);
  __asm__ volatile("fence rw, rw" ::: "memory");

  uint64_t t0 = soc_rdcycle();
  dgemm_24(mat_a, mat_b, mat_c);
  uint64_t t1 = soc_rdcycle();

  uint64_t errors = 0;
  for (int i = 0; i < MAT_N; ++i) {
    for (int j = 0; j < MAT_N; ++j) {
      int64_t exp = 0;
      for (int k = 0; k < MAT_N; ++k) {
        exp += (int64_t)(((i + k) % 7) + 1) * (int64_t)(((k * 3 + j) % 5) + 1);
      }
      if ((int64_t)mat_c[i][j] != exp) {
        errors++;
      }
    }
  }

  soc_emit_metric("fpu_dgemm_cycles", t1 - t0);
  soc_emit_metric("total_soc_cycles", soc_periph_cycles());
  soc_emit_metric("errors", errors);

  if (errors == 0) {
    uart_puts("[PASS] cpu_02_fp_compute (errors=0)\n");
    return 0;
  } else {
    uart_puts("[FAIL] cpu_02_fp_compute\n");
    return 1;
  }
}
