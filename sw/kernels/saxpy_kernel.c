#include <stdint.h>

typedef struct {
  uint64_t x_addr;
  uint64_t y_addr;
  int32_t alpha;
  uint32_t n;
} saxpy_args_t;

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

void kernel_main(const saxpy_args_t *args) {
  uint32_t gid = vx_bid_x() * vx_bdim_x() + vx_tid_x();
  if (gid < args->n) {
    const volatile int32_t *x = (const volatile int32_t *)(uintptr_t)args->x_addr;
    volatile int32_t *y = (volatile int32_t *)(uintptr_t)args->y_addr;
    y[gid] = args->alpha * x[gid] + y[gid];
  }
}
