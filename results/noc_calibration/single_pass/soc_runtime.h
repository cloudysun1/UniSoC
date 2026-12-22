#ifndef SOC_RUNTIME_H
#define SOC_RUNTIME_H

#include <stdint.h>
#include "soc_mmap.h"

#define SOC_GPU_KERNEL_ENTRY (SOC_GPU_KERNEL_BASE + 0x100ULL)

#ifdef __cplusplus
extern "C" {
#endif

static inline void mmio_write64(uint64_t addr, uint64_t val) {
  *(volatile uint64_t *)addr = val;
}

static inline uint64_t mmio_read64(uint64_t addr) {
  return *(volatile uint64_t *)addr;
}

static inline void mmio_write32(uint64_t addr, uint32_t val) {
  *(volatile uint32_t *)addr = val;
}

static inline uint32_t mmio_read32(uint64_t addr) {
  return *(volatile uint32_t *)addr;
}

static inline void uart_putc(char c) {
  mmio_write32(SOC_UART_BASE + SOC_UART_TX_OFF, (uint32_t)(uint8_t)c);
}

static inline void uart_puts(const char *s) {
  while (*s) {
    uart_putc(*s++);
  }
}

static inline void uart_put_dec(uint64_t val) {
  char buf[24];
  int idx = 0;
  if (val == 0) {
    uart_putc('0');
    return;
  }
  while (val > 0) {
    buf[idx++] = (char)('0' + (val % 10));
    val /= 10;
  }
  while (idx > 0) {
    uart_putc(buf[--idx]);
  }
}

static inline void uart_put_hex(uint64_t val) {
  const char hex[] = "0123456789abcdef";
  uart_puts("0x");
  for (int shift = 60; shift >= 0; shift -= 4) {
    uart_putc(hex[(val >> shift) & 0xf]);
  }
}

static inline void soc_emit_metric(const char *key, uint64_t val) {
  uart_puts("[METRIC] ");
  uart_puts(key);
  uart_putc('=');
  uart_put_dec(val);
  uart_putc('\n');
}

static inline uint64_t soc_rdcycle(void) {
  uint64_t c;
  __asm__ volatile("rdcycle %0" : "=r"(c));
  return c;
}

static inline uint64_t soc_periph_cycles(void) {
  return mmio_read64(SOC_UART_BASE + SOC_CYCLE_COUNT_OFF);
}

static inline __attribute__((noreturn)) void soc_sim_exit(uint32_t code) {
  mmio_write64(SOC_UART_BASE + SOC_SIM_EXIT_OFF, (((uint64_t)code) << 1) | 1ULL);
  __asm__ volatile("fence ow, ow" ::: "memory");
  for (;;) {
    __asm__ volatile("wfi");
  }
}

typedef struct {
  uint64_t vn_req_flits[4];
  uint64_t vn_rsp_flits[4];
  uint64_t stall_cycles[4];
  uint64_t pkt_injected[4];
  uint64_t mem_rd_reqs;
  uint64_t mem_wr_reqs;
} noc_snapshot_t;

static inline void soc_noc_read_snapshot(noc_snapshot_t *snap) {
  for (int r = 0; r < 4; ++r) {
    uint64_t base = SOC_NOC_PERF_BASE + (uint64_t)r * SOC_NOC_ROUTER_STRIDE;
    snap->vn_req_flits[r] = mmio_read64(base + SOC_NOC_VN_REQ_OFF);
    snap->vn_rsp_flits[r] = mmio_read64(base + SOC_NOC_VN_RSP_OFF);
    snap->stall_cycles[r] = mmio_read64(base + SOC_NOC_STALL_OFF);
    snap->pkt_injected[r] = mmio_read64(base + SOC_NOC_INJECT_OFF);
  }
  snap->mem_rd_reqs = mmio_read64(SOC_NOC_PERF_BASE + SOC_NOC_MEM_RD_OFF);
  snap->mem_wr_reqs = mmio_read64(SOC_NOC_PERF_BASE + SOC_NOC_MEM_WR_OFF);
}

static inline void soc_emit_noc_delta(const char *prefix,
                                        const noc_snapshot_t *a,
                                        const noc_snapshot_t *b) {
  uint64_t tot_req = 0, tot_rsp = 0, tot_stall = 0, tot_inj = 0;
  for (int r = 0; r < 4; ++r) {
    tot_req += (b->vn_req_flits[r] - a->vn_req_flits[r]);
    tot_rsp += (b->vn_rsp_flits[r] - a->vn_rsp_flits[r]);
    tot_stall += (b->stall_cycles[r] - a->stall_cycles[r]);
    tot_inj += (b->pkt_injected[r] - a->pkt_injected[r]);
  }
  char kbuf[64];
  const char *sfx[6] = {"_noc_req_flits", "_noc_rsp_flits", "_noc_stall_cycles",
                        "_noc_pkt_injected", "_dram_rd_reqs", "_dram_wr_reqs"};
  uint64_t vals[6] = {
    tot_req, tot_rsp, tot_stall, tot_inj,
    b->mem_rd_reqs - a->mem_rd_reqs,
    b->mem_wr_reqs - a->mem_wr_reqs
  };
  for (int i = 0; i < 6; ++i) {
    int p = 0;
    while (prefix[p] && p < 30) { kbuf[p] = prefix[p]; p++; }
    int q = 0;
    while (sfx[i][q] && p < 62) { kbuf[p++] = sfx[i][q++]; }
    kbuf[p] = '\0';
    soc_emit_metric(kbuf, vals[i]);
  }
}

/*
 * Non-coherent CPU/GPU handoff. Visit all conflicting lines of each set
 * together so prefetching across a 16 KiB sweep cannot hide a dirty victim.
 * Keep the same 24 read and 32 write aliases, all within the 128 MiB scratch.
 * This is a software eviction heuristic for the current cache hierarchy.
 */
static inline void soc_l3_flush_shared(void) {
  __asm__ volatile("fence rw, rw" ::: "memory");
  volatile uint64_t *scratch = (volatile uint64_t *)SOC_FLUSH_SCRATCH_BASE;
  const uint64_t window_bytes  = 16ULL * 1024ULL;           /* covers [0x8200_0000, 0x8200_4000) */
  const uint64_t l3_way_stride = 2ULL * 1024ULL * 1024ULL;  /* 32 MB L3 / 16 ways = 2 MB/way */
  const uint64_t clean_aliases = 24ULL;
  const uint64_t dirty_aliases = 32ULL;
  uint64_t sink = 0;
  for (uint64_t off = 0; off < window_bytes; off += 64ULL) {
    for (uint64_t a = 0; a < clean_aliases; ++a)
      sink += scratch[(a * l3_way_stride + off) >> 3];
    __asm__ volatile("fence rw, rw" ::: "memory");
    for (uint64_t a = clean_aliases; a < clean_aliases + dirty_aliases; ++a)
      scratch[(a * l3_way_stride + off) >> 3] = a + off + sink;
  }
  __asm__ volatile("fence rw, rw" ::: "memory");
}

static inline void vx_dcr_write(uint32_t dcr_addr, uint32_t val) {
  mmio_write32(SOC_VORTEX_BASE + VX_MMIO_DCR_BASE + ((uint64_t)dcr_addr << 2), val);
}

static inline void vx_launch_kernel(uint64_t startup_addr,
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
  mmio_write64(SOC_VORTEX_BASE + VX_MMIO_CTRL, VX_CTRL_START);
}

static inline uint64_t vx_wait_done(void) {
  for (;;) {
    uint64_t st = mmio_read64(SOC_VORTEX_BASE + VX_MMIO_STATUS);
    if (st & VX_STATUS_DONE) {
      break;
    }
  }
  return mmio_read64(SOC_VORTEX_BASE + VX_MMIO_GPU_CYCLES);
}

#ifdef __cplusplus
}
#endif

#endif // SOC_RUNTIME_H
