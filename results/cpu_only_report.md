# XiangShan Kunminghu V3 (`DefaultConfig`) CPU-Only: CModel vs. Verilator RTL Report

## 1. 1:1 Aligned Kunminghu V3 Hardware Parameters

| Parameter | XS-GEM5 CModel (`kmhv3.py`) | Verilator RTL (`XSTop DefaultConfig`) |
|---|---|---|
| ISA / Width | RV64IMAFDC, 8-wide Decode / Rename / Commit | RV64IMAFDC, 8-wide Decode / Rename / Commit |
| ROB / RAB | Compressed ROB=160 (8/grp), RAB=352 | Compressed ROB=160 (8/grp), RAB=352 |
| PRF / LSQ | IntPRF=224, FpPRF=256, LQ=120, SQ=64, Sbuffer=16 | IntPRF=224, FpPRF=256, LQ=120, SQ=64, Sbuffer=16 |
| BPU / Frontend | `DecoupledBPUWithBTB` (`FTQ=64`, UBTB/ABTB/mTAGE/MBTB/TAGE/ITTAGE/MGSC/RAS) | `DecoupledBPUWithBTB` (`FTQ=64`, UBTB/ABTB/mTAGE/MBTB/TAGE/ITTAGE/MGSC/RAS) |
| L1I / L1D | `L1I=64kB` 4-way, `L1D=64kB` 4-way (`mshrs=16`, `XSCompositePrefetcher`) | `L1I=64kB` 4-way, `L1D=64kB` 4-way (`nMissEntries=16`, VIPT) |
| L2 Cache | `2MB` 8-way, 4 slices (`512kB`/slice), `XSDRRIPRP`, `L2CompositeWithWorkerPrefetcher` | `CoupledL2` `2MB` 8-way, 4 banks (`512kB`/bank), DRRIP, `tp=false` |
| L3 Cache | `32MB` 16-way, 4 slices, `mshrs=64` | `OpenLLC` `32MB` 16-way, 4 banks, `OpenNCB` `outstandingDepth=64` |
| L3 Exit Bridge | `membus`: `width=32B`, `forward=7`, `response=8` | `XSTop` internal `OpenNCB` (CHI-to-AXI4 bridge) |
| External DRAM | `SimpleMemory` 512MB, 20ns (20 cycles @ 1GHz), 32GB/s | `soc_axi_ram` 512MB, 20-cycle latency, 256-bit/cyc, `MAX_OUT=64` |

## 2. Execution Summary

| Workload | CModel Status | CModel Wall (s) | RTL Status | RTL Wall (s) |
|---|---|---:|---|---:|
| `cpu_01_alu_branch` | PASS | 40.871 | PASS | 981.738 |
| `cpu_02_fp_compute` | PASS | 12.216 | PASS | 107.147 |
| `cpu_03_cache_hierarchy` | PASS | 5.943 | PASS | 132.738 |
| `cpu_04_stream_prefetch` | PASS | 12.512 | PASS | 139.429 |
| `cpu_05_qsort_bsearch` | PASS | 47.356 | PASS | 815.205 |

## 3. Per-Workload Cycle Comparison

### `cpu_01_alu_branch` — Core integer ILP, dependent ALU/MUL latency, and DecoupledBPU branch control

| Metric Key | Description | CModel (`gem5.opt`) | RTL (`Vcpu_only_top`) | Rel. Diff (CModel vs RTL) |
|---|---|---:|---:|---:|
| `alu_ilp_cycles` | 4-Wide Independent Int ALU/MUL Loop (16,384 iters) | 81780 | 85389 | -4.23% |
| `alu_dep_cycles` | Dependent xorshift64* ALU/MUL Chain (16,384 iters) | 147468 | 147363 | +0.07% |
| `branch_ctrl_cycles` | Data-Dependent Branch Control Loop (2,048 x 32 steps) | 564181 | 571069 | -1.21% |
| `total_soc_cycles` | Total SoC Wall Cycles | 1103161 | 1132772 | -2.61% |

### `cpu_02_fp_compute` — Double-precision FPU pipeline & L1D bandwidth (24x24 DGEMM)

| Metric Key | Description | CModel (`gem5.opt`) | RTL (`Vcpu_only_top`) | Rel. Diff (CModel vs RTL) |
|---|---|---:|---:|---:|
| `fpu_dgemm_cycles` | 24x24 Double-Precision DGEMM Cycles | 15026 | 15811 | -4.96% |
| `total_soc_cycles` | Total SoC Wall Cycles | 107879 | 123533 | -12.67% |

### `cpu_03_cache_hierarchy` — Pseudo-random pointer-chase ladder (L1D hit -> L2 hit -> L3 hit -> DRAM miss)

| Metric Key | Description | CModel (`gem5.opt`) | RTL (`Vcpu_only_top`) | Rel. Diff (CModel vs RTL) |
|---|---|---:|---:|---:|
| `l1d_hit_cycles` | L1D Hit Pointer-Chase (4,096 steps, 16KB) | 16405 | 16213 | +1.18% |
| `l2_hit_cycles` | L2 Hit Pointer-Chase (2,048 steps, 64x4KB) | 20486 | 23914 | -14.33% |
| `l3_hit_cycles` | L3 Hit Pointer-Chase (1,056 steps, 48x256KB) | 41866 | 33050 | +26.67% |
| `dram_miss_cycles` | DRAM Miss Pointer-Chase (528 steps, 48x2MB) | 29310 | 33874 | -13.47% |
| `total_soc_cycles` | Total SoC Wall Cycles | 137193 | 157249 | -12.75% |

### `cpu_04_stream_prefetch` — 256KB x 3 streaming cold-init, copy, and triad (MSHR=16 + KmhV3 prefetchers)

| Metric Key | Description | CModel (`gem5.opt`) | RTL (`Vcpu_only_top`) | Rel. Diff (CModel vs RTL) |
|---|---|---:|---:|---:|
| `stream_cold_init_cycles` | Cold Init A & B (512KB) | 34786 | 40637 | -14.40% |
| `stream_copy_256k_cycles` | Stream Copy C=A (256KB x 2) | 33007 | 32985 | +0.07% |
| `stream_triad_256k_cycles` | Stream Triad C=A+3*B (256KB x 3) | 60745 | 63244 | -3.95% |
| `total_soc_cycles` | Total SoC Wall Cycles | 139567 | 159858 | -12.69% |

### `cpu_05_qsort_bsearch` — Integer control + memory benchmark (4096-elem Quicksort + 2048 binary searches)

| Metric Key | Description | CModel (`gem5.opt`) | RTL (`Vcpu_only_top`) | Rel. Diff (CModel vs RTL) |
|---|---|---:|---:|---:|
| `qsort_4k_cycles` | 4,096-Element Quicksort Cycles | 600094 | 643123 | -6.69% |
| `bsearch_2k_cycles` | 2,048-Query Binary Search Cycles | 293190 | 304146 | -3.60% |
| `total_soc_cycles` | Total SoC Wall Cycles | 931318 | 997281 | -6.61% |
