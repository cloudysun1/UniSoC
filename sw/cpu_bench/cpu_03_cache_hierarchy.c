#include <stdint.h>
#include "soc_runtime.h"

static uint32_t perm_buf[256];

static uintptr_t build_random_cycle(uint64_t base_addr, uint64_t stride,
                                    uint32_t n_nodes, uint64_t seed) {
  for (uint32_t i = 0; i < n_nodes; ++i) {
    perm_buf[i] = i;
  }
  uint64_t rng = seed | 1ULL;
  for (uint32_t i = n_nodes - 1; i > 0; --i) {
    rng ^= rng >> 12;
    rng ^= rng << 25;
    rng ^= rng >> 27;
    uint32_t j = (uint32_t)((rng * 0x2545F4914F6CDD1DULL) % (uint64_t)(i + 1));
    uint32_t tmp = perm_buf[i];
    perm_buf[i] = perm_buf[j];
    perm_buf[j] = tmp;
  }
  for (uint32_t i = 0; i < n_nodes; ++i) {
    uint32_t cur = perm_buf[i];
    uint32_t nxt = perm_buf[(i + 1U) % n_nodes];
    volatile uintptr_t *slot = (volatile uintptr_t *)(base_addr + (uint64_t)cur * stride);
    *slot = (uintptr_t)(base_addr + (uint64_t)nxt * stride);
  }
  __asm__ volatile("fence rw, rw" ::: "memory");
  return (uintptr_t)(base_addr + (uint64_t)perm_buf[0] * stride);
}

static __attribute__((noinline)) uint64_t run_chase(uintptr_t start_ptr,
                                                    uint32_t steps,
                                                    uint32_t expect_cycle_len,
                                                    uint64_t *errors_out) {
  /* Warmup exactly one full cycle to populate the target cache level */
  uintptr_t p = start_ptr;
  for (uint32_t i = 0; i < expect_cycle_len; ++i) {
    p = *(const volatile uintptr_t *)p;
  }
  if (p != start_ptr) {
    (*errors_out)++;
  }
  __asm__ volatile("fence rw, rw" ::: "memory");

  uint64_t t0 = soc_rdcycle();
  p = start_ptr;
  for (uint32_t i = 0; i < steps; ++i) {
    p = *(const volatile uintptr_t *)p;
  }
  uint64_t t1 = soc_rdcycle();

  /* Ensure p is live and matches start_ptr when steps is a multiple of cycle len */
  if (p != start_ptr) {
    (*errors_out)++;
  }
  return t1 - t0;
}

int main(void) {
  uart_puts("[BENCH] cpu_03_cache_hierarchy start (KmhV3 L1D/L2/L3/DRAM ladder)\n");

  uint64_t errors = 0;

  /* Level 1: 256 lines * 64B = 16 KB (< 64 KB L1D) */
  uintptr_t p_l1 = build_random_cycle(0x82000000ULL, 64ULL, 256U, 0x1111ULL);
  uint64_t l1d_hit_cycles = run_chase(p_l1, 4096U, 256U, &errors);

  /* Level 2: 64 lines * 4 KB = 256 KB (> 64 KB L1D 4-way; fits 2 MB L2 8-way across 64 sets) */
  uintptr_t p_l2 = build_random_cycle(0x82100000ULL, 4096ULL, 64U, 0x2222ULL);
  uint64_t l2_hit_cycles = run_chase(p_l2, 2048U, 64U, &errors);

  /* Level 3: 48 lines * 256 KB = 12 MB (all collide in 1 L2 set > 8w; fit 32 MB L3 16w) */
  uintptr_t p_l3 = build_random_cycle(0x84000000ULL, 262144ULL, 48U, 0x3333ULL);
  uint64_t l3_hit_cycles = run_chase(p_l3, 1056U, 48U, &errors);

  /* Level 4: 48 lines * 2 MB = 96 MB (all collide in 1 L3 set > 16w -> 20-cyc DRAM) */
  uintptr_t p_dram = build_random_cycle(0x88000000ULL, 2097152ULL, 48U, 0x4444ULL);
  uint64_t dram_miss_cycles = run_chase(p_dram, 528U, 48U, &errors);

  soc_emit_metric("l1d_hit_cycles", l1d_hit_cycles);
  soc_emit_metric("l2_hit_cycles", l2_hit_cycles);
  soc_emit_metric("l3_hit_cycles", l3_hit_cycles);
  soc_emit_metric("dram_miss_cycles", dram_miss_cycles);
  soc_emit_metric("total_soc_cycles", soc_periph_cycles());
  soc_emit_metric("errors", errors);

  if (errors == 0) {
    uart_puts("[PASS] cpu_03_cache_hierarchy (errors=0)\n");
    return 0;
  } else {
    uart_puts("[FAIL] cpu_03_cache_hierarchy\n");
    return 1;
  }
}
