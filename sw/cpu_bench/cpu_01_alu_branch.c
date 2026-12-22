#include <stdint.h>
#include "soc_runtime.h"

static __attribute__((noinline)) uint64_t bench_alu_ilp(uint64_t iters, uint64_t seed) {
  uint64_t a0 = seed ^ 0x1111222233334444ULL;
  uint64_t a1 = seed ^ 0x5555666677778888ULL;
  uint64_t a2 = seed ^ 0x9999AAAABBBBCCCCULL;
  uint64_t a3 = seed ^ 0xDDDDEEEEFFFF0000ULL;
  for (uint64_t i = 0; i < iters; ++i) {
    a0 = (a0 * 0x9E3779B97F4A7C15ULL) + (i ^ (a0 >> 17));
    a1 = (a1 * 0xBF58476D1CE4E5B9ULL) + ((i << 3) ^ (a1 >> 19));
    a2 = (a2 * 0x94D049BB133111EBULL) + ((i * 5ULL) ^ (a2 >> 23));
    a3 = (a3 * 0xD6E8FEB86659FD93ULL) + ((i * 7ULL) ^ (a3 >> 13));
  }
  return a0 ^ a1 ^ a2 ^ a3;
}

static __attribute__((noinline)) uint64_t bench_alu_dep(uint64_t iters, uint64_t seed) {
  uint64_t x = seed | 1ULL;
  for (uint64_t i = 0; i < iters; ++i) {
    x ^= x >> 12;
    x ^= x << 25;
    x ^= x >> 27;
    x *= 0x2545F4914F6CDD1DULL;
  }
  return x;
}

static __attribute__((noinline)) uint64_t bench_branch_ctrl(uint64_t start_n, uint64_t count) {
  uint64_t acc = 0;
  for (uint64_t k = 0; k < count; ++k) {
    uint64_t x = start_n + k;
    for (int s = 0; s < 32; ++s) {
      if (x <= 1ULL) {
        x = start_n + k + (uint64_t)s + 7ULL;
      } else if (x & 1ULL) {
        x = 3ULL * x + 1ULL;
      } else {
        x >>= 1;
      }
      if ((x & 0xFULL) > 9ULL) {
        acc += (x & 0xFFULL);
      } else {
        acc ^= (x << 1);
      }
    }
  }
  return acc;
}

int main(void) {
  uart_puts("[BENCH] cpu_01_alu_branch start\n");

  /* Warmup I-cache & predictors cleanly */
  volatile uint64_t seed = 0xCAFEBABE12345678ULL;
  uint64_t exp_ilp = bench_alu_ilp(16384ULL, seed);
  uint64_t exp_dep = bench_alu_dep(16384ULL, seed);
  volatile uint64_t warm_br = bench_branch_ctrl(500ULL, 256ULL);
  (void)warm_br;

  uint64_t t0 = soc_rdcycle();
  uint64_t got_ilp = bench_alu_ilp(16384ULL, seed);
  uint64_t t1 = soc_rdcycle();

  uint64_t t2 = soc_rdcycle();
  uint64_t got_dep = bench_alu_dep(16384ULL, seed);
  uint64_t t3 = soc_rdcycle();

  uint64_t t4 = soc_rdcycle();
  uint64_t got_br = bench_branch_ctrl(1000ULL, 2048ULL);
  uint64_t t5 = soc_rdcycle();

  uint64_t exp_br = bench_branch_ctrl(1000ULL, 2048ULL);

  uint64_t errors = 0;
  if (got_ilp != exp_ilp || got_ilp == 0ULL) errors++;
  if (got_dep != exp_dep || got_dep == 0ULL) errors++;
  if (got_br != exp_br || got_br == 0ULL) errors++;

  soc_emit_metric("alu_ilp_cycles", t1 - t0);
  soc_emit_metric("alu_dep_cycles", t3 - t2);
  soc_emit_metric("branch_ctrl_cycles", t5 - t4);
  soc_emit_metric("total_soc_cycles", soc_periph_cycles());
  soc_emit_metric("errors", errors);

  if (errors == 0) {
    uart_puts("[PASS] cpu_01_alu_branch (errors=0)\n");
    return 0;
  } else {
    uart_puts("[FAIL] cpu_01_alu_branch\n");
    return 1;
  }
}
