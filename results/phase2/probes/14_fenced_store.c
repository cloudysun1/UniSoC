#include <stdint.h>
#include "soc_runtime.h"

#define SEQ_BYTES      (32ULL * 1024ULL)            /* 512 cache lines */
#define SEQ_WORDS      (SEQ_BYTES / 8ULL)
#define CHASE_BASE     0x8C000000ULL                /* Disjoint from [0x8400_0000, 0x8C00_0000) flush scratch */
#define CHASE_STRIDE   (2ULL * 1024ULL * 1024ULL)   /* 2 MB per node (> L3 way stride) */
#define CHASE_NODES    48ULL                        /* 48 * 2 MB = 96 MB (3x 32 MB L3) */
#define CHASE_STEPS    528ULL                       /* 11 * 48 full cycle returns to node 0 */

int main(void) {
  uart_puts("[BENCH] 14_fenced_store start\n");

  noc_snapshot_t snap0, snap1, snap2;
  soc_noc_read_snapshot(&snap0);

  /* 1. NoC MMIO round-trip test (Node 0,0 -> Node 0,1) */
  uint64_t t_mmio0 = soc_rdcycle();
  volatile uint64_t mmio_acc = 0;
  for (int i = 0; i < 64; ++i) {
    mmio_acc += soc_periph_cycles();
  }
  uint64_t t_mmio1 = soc_rdcycle();
  (void)mmio_acc;

  /* 2. Sequential 32 KB write + read-verify in Shared DRAM */
  volatile uint64_t *seq_buf = (volatile uint64_t *)SOC_SHARED_BUF_BASE;
  __asm__ volatile("fence iorw, iorw" ::: "memory");
  uint64_t t_seq_w0 = soc_rdcycle();
  for (uint64_t i = 0; i < SEQ_WORDS; ++i) {
    seq_buf[i] = (i * 0x9E3779B97F4A7C15ULL) ^ 0xA5A55A5A12345678ULL;
  }
  __asm__ volatile("fence rw, rw" ::: "memory");
  uint64_t t_seq_w1 = soc_rdcycle();

  uint64_t errors = 0;
  uint64_t t_seq_r0 = soc_rdcycle();
  for (uint64_t i = 0; i < SEQ_WORDS; ++i) {
    uint64_t exp = (i * 0x9E3779B97F4A7C15ULL) ^ 0xA5A55A5A12345678ULL;
    if (seq_buf[i] != exp) {
      errors++;
    }
  }
  uint64_t t_seq_r1 = soc_rdcycle();

  soc_noc_read_snapshot(&snap1);

  /* 3. 2 MB-strided cyclic pointer-chase across 96 MB (3x 32 MB L3) to force L3-miss DRAM/NoC latency */
  uint64_t order[CHASE_NODES];
  for (uint64_t i = 0; i < CHASE_NODES; ++i) {
    order[i] = (i * 19ULL) % CHASE_NODES; /* gcd(19, 48) = 1 -> non-constant-stride full cycle */
  }
  for (uint64_t i = 0; i < CHASE_NODES; ++i) {
    uint64_t cur = order[i];
    uint64_t next = order[(i + 1ULL) % CHASE_NODES];
    *(volatile uint64_t *)(CHASE_BASE + cur * CHASE_STRIDE) = next;
  }
  __asm__ volatile("fence rw, rw" ::: "memory");

  uint64_t cur = 0;
  uint64_t t_chase0 = soc_rdcycle();
  for (uint64_t s = 0; s < CHASE_STEPS; ++s) {
    cur = *(volatile uint64_t *)(CHASE_BASE + cur * CHASE_STRIDE);
  }
  uint64_t t_chase1 = soc_rdcycle();
  if (cur != 0) {
    errors++;
  }

  soc_noc_read_snapshot(&snap2);

  /* Verify NoC actually observed traffic to Periph & DRAM */
  uint64_t req_delta = 0, rsp_delta = 0;
  for (int r = 0; r < 4; ++r) {
    req_delta += (snap2.vn_req_flits[r] - snap0.vn_req_flits[r]);
    rsp_delta += (snap2.vn_rsp_flits[r] - snap0.vn_rsp_flits[r]);
  }
  uint64_t rd_delta = snap2.mem_rd_reqs - snap0.mem_rd_reqs;
  if (req_delta == 0 || rsp_delta == 0 || rd_delta == 0) {
    errors++;
  }

  soc_emit_metric("mmio_64reads_cycles", t_mmio1 - t_mmio0);
  soc_emit_metric("seq_32k_wr_cycles", t_seq_w1 - t_seq_w0);
  soc_emit_metric("seq_32k_rd_cycles", t_seq_r1 - t_seq_r0);
  soc_emit_metric("dram_528_chase_cycles", t_chase1 - t_chase0);
  soc_emit_metric("total_soc_cycles", soc_periph_cycles());
  soc_emit_noc_delta("total", &snap0, &snap2);
  soc_emit_metric("errors", errors);

  if (errors == 0) {
    uart_puts("[PASS] 14_fenced_store (errors=0)\n");
    return 0;
  } else {
    uart_puts("[FAIL] 14_fenced_store\n");
    return 1;
  }
}
