#include <stdint.h>

typedef struct {
  uint64_t a_addr;
  uint64_t b_addr;
  uint64_t c_addr;
  uint32_t n;
  uint32_t _pad;
} vecadd_args_t;

static inline uint32_t vx_tid_x(void) {
  uint64_t v;
  __asm__ volatile("csrr %0, 0xCD3" : "=r"(v));
  return (uint32_t)v;
}

static inline uint32_t vx_bid_x(void) {
  uint64_t v;
  __asm__ volatile("csrr %0, 0xCD6" : "=r"(v));
  return (uint32_t)v;
}

static inline uint32_t vx_bdim_x(void) {
  uint64_t v;
  __asm__ volatile("csrr %0, 0xCD9" : "=r"(v));
  return (uint32_t)v;
}

void kernel_main(const vecadd_args_t *args) {
  uint32_t gid = vx_bid_x() * vx_bdim_x() + vx_tid_x();
  if (gid < args->n) {
    const volatile int32_t *a = (const volatile int32_t *)(uintptr_t)args->a_addr;
    const volatile int32_t *b = (const volatile int32_t *)(uintptr_t)args->b_addr;
    volatile int32_t *c = (volatile int32_t *)(uintptr_t)args->c_addr;
    c[gid] = a[gid] + b[args->n - 1 - gid];
  }
}
