#include <stdint.h>
#include "soc_runtime.h"

#define STREAM_N    32768ULL /* 256 KB per array, 768 KB total (> 64KB L1D, < 2MB L2) */
#define STREAM_A    0x82000000ULL
#define STREAM_B    0x82040000ULL
#define STREAM_C    0x82080000ULL

static __attribute__((noinline)) void stream_init(uint64_t *a, uint64_t *b, uint64_t n) {
  for (uint64_t i = 0; i < n; ++i) {
    a[i] = i * 3ULL + 7ULL;
    b[i] = i * 5ULL + 11ULL;
  }
}

static __attribute__((noinline)) void stream_copy(const uint64_t * restrict a,
                                                uint64_t * restrict c,
                                                uint64_t n) {
  for (uint64_t i = 0; i < n; ++i) {
    c[i] = a[i];
  }
}

static __attribute__((noinline)) void stream_triad(const uint64_t * restrict a,
                                                 const uint64_t * restrict b,
                                                 uint64_t * restrict c,
                                                 uint64_t n) {
  for (uint64_t i = 0; i < n; ++i) {
    c[i] = a[i] + 3ULL * b[i];
  }
}

int main(void) {
  uart_puts("[BENCH] cpu_04_stream_prefetch start (256KB x 3 arrays)\n");

  uint64_t *a = (uint64_t *)STREAM_A;
  uint64_t *b = (uint64_t *)STREAM_B;
  uint64_t *c = (uint64_t *)STREAM_C;

  uint64_t t0 = soc_rdcycle();
  stream_init(a, b, STREAM_N);
  __asm__ volatile("fence rw, rw" ::: "memory");
  uint64_t t1 = soc_rdcycle();

  uint64_t t2 = soc_rdcycle();
  stream_copy(a, c, STREAM_N);
  __asm__ volatile("fence rw, rw" ::: "memory");
  uint64_t t3 = soc_rdcycle();

  uint64_t errors = 0;
  for (uint64_t i = 0; i < STREAM_N; i += 64ULL) {
    if (c[i] != (i * 3ULL + 7ULL)) {
      errors++;
    }
  }

  uint64_t t4 = soc_rdcycle();
  stream_triad(a, b, c, STREAM_N);
  __asm__ volatile("fence rw, rw" ::: "memory");
  uint64_t t5 = soc_rdcycle();

  for (uint64_t i = 0; i < STREAM_N; i += 64ULL) {
    uint64_t exp = (i * 3ULL + 7ULL) + 3ULL * (i * 5ULL + 11ULL);
    if (c[i] != exp) {
      errors++;
    }
  }

  soc_emit_metric("stream_cold_init_cycles", t1 - t0);
  soc_emit_metric("stream_copy_256k_cycles", t3 - t2);
  soc_emit_metric("stream_triad_256k_cycles", t5 - t4);
  soc_emit_metric("total_soc_cycles", soc_periph_cycles());
  soc_emit_metric("errors", errors);

  if (errors == 0) {
    uart_puts("[PASS] cpu_04_stream_prefetch (errors=0)\n");
    return 0;
  } else {
    uart_puts("[FAIL] cpu_04_stream_prefetch\n");
    return 1;
  }
}
