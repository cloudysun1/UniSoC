#include <stdint.h>
#include "soc_runtime.h"

#define VEC_N 1024U

typedef struct {
  uint64_t a_addr;
  uint64_t b_addr;
  uint64_t c_addr;
  uint32_t n;
  uint32_t _pad;
} vecadd_args_t;

int main(void) {
  uart_puts("[BENCH] 02_vortex_vecadd start (N=1024)\n");

  volatile vecadd_args_t *args = (volatile vecadd_args_t *)SOC_SHARED_ARG_BASE;
  uint64_t a_addr = SOC_SHARED_BUF_BASE;
  uint64_t b_addr = SOC_SHARED_BUF_BASE + 0x1000ULL;
  uint64_t c_addr = SOC_SHARED_BUF_BASE + 0x2000ULL;

  volatile int32_t *a = (volatile int32_t *)a_addr;
  volatile int32_t *b = (volatile int32_t *)b_addr;
  volatile int32_t *c = (volatile int32_t *)c_addr;

  for (uint32_t i = 0; i < VEC_N; ++i) {
    a[i] = (int32_t)(i * 3 + 7);
    b[i] = (int32_t)(1000 - (int32_t)i);
    c[i] = -1;
  }

  args->a_addr = a_addr;
  args->b_addr = b_addr;
  args->c_addr = c_addr;
  args->n      = VEC_N;
  args->_pad   = 0;

  /* Evict CPU dirty lines from L3 to Shared DRAM before GPU launch */
  soc_l3_flush_shared();

  noc_snapshot_t snap0, snap1;
  soc_noc_read_snapshot(&snap0);
  uint64_t cpu_t0 = soc_io_rdcycle();

  /* 64 blocks * 16 threads = 1024 GPU threads across 2 Vortex cores */
  vx_launch_kernel(SOC_GPU_KERNEL_BASE, SOC_GPU_KERNEL_ENTRY,
                   SOC_SHARED_ARG_BASE, 64U, 16U);
  uint64_t gpu_cycles = vx_wait_done();

  uint64_t cpu_t1 = soc_io_rdcycle();
  soc_noc_read_snapshot(&snap1);

  /* Displace stale L3 lines so CPU reads fresh GPU-written C[] from DRAM */
  soc_l3_flush_shared();

  uint64_t errors = 0;
  for (uint32_t i = 0; i < VEC_N; ++i) {
    int32_t exp = (int32_t)(i * 3 + 7) + (int32_t)(1000 - (int32_t)i);
    if (c[i] != exp) {
      if (errors < 8) {
        uart_puts("[ERR] idx=");
        uart_put_dec(i);
        uart_puts(" got=");
        uart_put_hex((uint64_t)(uint32_t)c[i]);
        uart_puts(" exp=");
        uart_put_hex((uint64_t)(uint32_t)exp);
        uart_putc('\n');
      }
      errors++;
    }
  }

  soc_emit_metric("gpu_cycles", gpu_cycles);
  soc_emit_metric("offload_wall_cycles", cpu_t1 - cpu_t0);
  soc_emit_metric("total_soc_cycles", soc_periph_cycles());
  soc_emit_noc_delta("gpu", &snap0, &snap1);
  soc_emit_metric("errors", errors);

  if (errors == 0) {
    uart_puts("[PASS] 02_vortex_vecadd (errors=0)\n");
    return 0;
  } else {
    uart_puts("[FAIL] 02_vortex_vecadd\n");
    return 1;
  }
}
