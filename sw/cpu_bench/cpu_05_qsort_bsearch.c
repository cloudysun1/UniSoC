#include <stdint.h>
#include "soc_runtime.h"

#define ARR_N    4096
#define SEARCH_N 2048

static int32_t arr[ARR_N] __attribute__((aligned(64)));

static __attribute__((noinline)) void quicksort_i32(int32_t *a, int lo, int hi) {
  if (lo >= hi) return;
  int32_t pivot = a[lo + ((hi - lo) >> 1)];
  int i = lo;
  int j = hi;
  while (i <= j) {
    while (a[i] < pivot) i++;
    while (a[j] > pivot) j--;
    if (i <= j) {
      int32_t tmp = a[i];
      a[i] = a[j];
      a[j] = tmp;
      i++;
      j--;
    }
  }
  if (lo < j) quicksort_i32(a, lo, j);
  if (i < hi) quicksort_i32(a, i, hi);
}

static __attribute__((noinline)) int bsearch_i32(const int32_t *a, int n, int32_t key) {
  int lo = 0, hi = n - 1;
  while (lo <= hi) {
    int mid = lo + ((hi - lo) >> 1);
    int32_t v = a[mid];
    if (v == key) return mid;
    if (v < key) lo = mid + 1;
    else hi = mid - 1;
  }
  return -1;
}

int main(void) {
  uart_puts("[BENCH] cpu_05_qsort_bsearch start (N=4096)\n");

  uint64_t rng = 0xDEADBEEF12345679ULL;
  for (int i = 0; i < ARR_N; ++i) {
    rng ^= rng >> 12;
    rng ^= rng << 25;
    rng ^= rng >> 27;
    arr[i] = (int32_t)((rng * 0x2545F4914F6CDD1DULL) & 0x7FFFFFFFULL);
  }
  __asm__ volatile("fence rw, rw" ::: "memory");

  uint64_t t0 = soc_rdcycle();
  quicksort_i32(arr, 0, ARR_N - 1);
  uint64_t t1 = soc_rdcycle();

  uint64_t errors = 0;
  for (int i = 1; i < ARR_N; ++i) {
    if (arr[i - 1] > arr[i]) {
      errors++;
    }
  }

  uint64_t t2 = soc_rdcycle();
  uint64_t found_sum = 0;
  for (int k = 0; k < SEARCH_N; ++k) {
    int32_t target = arr[(k * 13 + 7) % ARR_N];
    int idx = bsearch_i32(arr, ARR_N, target);
    if (idx < 0 || arr[idx] != target) {
      errors++;
    }
    found_sum += (uint64_t)idx;
  }
  uint64_t t3 = soc_rdcycle();

  if (found_sum == 0ULL) errors++;

  soc_emit_metric("qsort_4k_cycles", t1 - t0);
  soc_emit_metric("bsearch_2k_cycles", t3 - t2);
  soc_emit_metric("total_soc_cycles", soc_periph_cycles());
  soc_emit_metric("errors", errors);

  if (errors == 0) {
    uart_puts("[PASS] cpu_05_qsort_bsearch (errors=0)\n");
    return 0;
  } else {
    uart_puts("[FAIL] cpu_05_qsort_bsearch\n");
    return 1;
  }
}
