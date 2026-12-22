# XiangShan + Vortex with PopNet and Constellation

## 1. Architecture Summary

| Component | CModel (`XS-GEM5`) | RTL (`Verilator Vsoc_top`) |
|---|---|---|
| Host CPU | XiangShan Kunminghu V3 `DefaultConfig` (`setKmhV3Params()`, 8-wide, ROB=160, LQ=120, SQ=64, L1I=64kB 4w, L1D=64kB 4w, L2=2MB 8w 4-slice, L3=32MB 16w 4-slice) | `XSTop` (`CONFIG=DefaultConfig`, `RELEASE=1`, same cache hierarchy & `OpenLLC` 32MB 16w) |
| L3 Exit Bridge | `system.membus` (`width=32B`, `frontend=0`, `forward=7`, `response=8`, `snoop_rsp=1`) | `XSTop` internal `OpenNCB` CHI→AXI4 bridge (`outstandingDepth=64`) |
| GPGPU Accelerator | `VortexSimXDevice` wrapping `libvortex_soc_simx.so` (XLEN=64, 1 cluster, 2 cores, 4 warps, 4 threads, WB=0) | `Vortex_axi` inside `soc_vortex_complex` (same RV64IMAFD parameters, 256-bit AXI4) |
| System Interconnect | Embedded PopNet, 2×2 mesh xy_dor, 2 VCs, 8 slots/VC, 396-bit payload, combineRCVA=True | Constellation, 2×2 mesh xy_dor, 2 VCs, 8 slots/VC, 396-bit payload, combineRCVA=True |
| Shared Memory | `SimpleMemory` at logical node 3, `0x8000_0000..0x9FFF_FFFF` (512 MB, 20 ns = 20 cycles @ 1 GHz, 32 GB/s, `DRAM_MAX_OUT=64`) | `soc_axi_ram` at logical node 3 (DPI backing store, 20-cycle fixed latency, 256-bit/cycle, `MAX_OUT=64`) |
| Periph & Telemetry Hub | `SocPeriphDevice` (`0x4060_0000`) + `SocPopNet` Perf (`0x5000_0000`) at logical node 2 | `soc_periph_hub` (`0x4060_0000` & `0x5000_0000`) at logical node 2 |

## 2. Execution Verification

| Workload | CModel Status | CModel Wall (s) | RTL Status | RTL Wall (s) |
|---|---|---|---|---|
| `01_noc_mem_bench` | PASS | 3.149 | PASS | 98.174 |
| `02_vortex_vecadd` | PASS | 2.728 | PASS | 73.372 |
| `03_hetero_concurrent` | PASS | 6.085 | PASS | 190.232 |

## 3. Quantitative Cycle, NoC & DRAM Comparison

### `01_noc_mem_bench` — CPU-to-NoC MMIO & 96 MB 2MB-strided L3-miss DRAM latency/bandwidth benchmark

| Metric Key | Description | CModel (`gem5.opt`) | RTL (`Vsoc_top`) | Rel. Diff (CModel vs RTL) |
|---|---|---|---|---|
| `total_soc_cycles` | Total SoC Wall Cycles | 81110 | 89401 | -9.27% |
| `mmio_64reads_cycles` | 64x NoC MMIO Read Cycles | 4468 | 4766 | -6.25% |
| `seq_32k_wr_cycles` | 32 KB Sequential Write Cycles | 4192 | 5251 | -20.17% |
| `seq_32k_rd_cycles` | 32 KB Sequential Read Cycles | 6491 | 6667 | -2.64% |
| `dram_528_chase_cycles` | 528-Step 96 MB L3-Miss DRAM Pointer-Chase Cycles | 41428 | 42548 | -2.63% |
| `total_noc_req_flits` | Total NoC VN_REQ Flits | 1438 | 1409 | +2.06% |
| `total_noc_rsp_flits` | Total NoC VN_RSP Flits | 3824 | 3767 | +1.51% |
| `total_noc_stall_cycles` | Blocked injection terminal-cycles | 387 | 162 | +138.89% |
| `total_dram_rd_reqs` | DRAM Read Requests (logical node 3) | 1193 | 1173 | +1.71% |
| `total_dram_wr_reqs` | DRAM Write Requests (logical node 3) | 48 | 48 | +0.00% |

### `02_vortex_vecadd` — Heterogeneous offload: XS CPU -> DRAM -> Vortex GPGPU VecAdd (N=1024) -> verify

| Metric Key | Description | CModel (`gem5.opt`) | RTL (`Vsoc_top`) | Rel. Diff (CModel vs RTL) |
|---|---|---|---|---|
| `total_soc_cycles` | Total SoC Wall Cycles | 49995 | 70860 | -29.45% |
| `gpu_cycles` | Vortex GPU Execution Cycles | 9057 | 9136 | -0.86% |
| `offload_wall_cycles` | CPU Offload Wall Cycles | 11015 | 13306 | -17.22% |
| `gpu_noc_req_flits` | Offload Window VN_REQ Flits | 2531 | 2519 | +0.48% |
| `gpu_noc_rsp_flits` | Offload Window VN_RSP Flits | 1922 | 1895 | +1.42% |
| `gpu_noc_stall_cycles` | Offload Window blocked injection terminal-cycles | 3003 | 3049 | -1.51% |
| `gpu_dram_rd_reqs` | Offload Window DRAM Reads | 279 | 278 | +0.36% |
| `gpu_dram_wr_reqs` | Offload Window DRAM Writes | 1024 | 1024 | +0.00% |

### `03_hetero_concurrent` — Concurrent NoC/DRAM contention: Vortex SAXPY (logical node 1) + XS CPU stream (logical node 0)

| Metric Key | Description | CModel (`gem5.opt`) | RTL (`Vsoc_top`) | Rel. Diff (CModel vs RTL) |
|---|---|---|---|---|
| `solo_gpu_cycles` | Phase 1: Solo Vortex GPU Cycles | 11107 | 11268 | -1.43% |
| `concurrent_gpu_cycles` | Phase 2: Concurrent Vortex GPU Cycles | 18647 | 13390 | +39.26% |
| `cpu_stream_cycles` | Phase 2: Concurrent CPU 4096-Line Stream Cycles | 61417 | 58072 | +5.76% |
| `concurrent_total_cycles` | Phase 2: Concurrent Total Cycles | 63364 | 61922 | +2.33% |
| `solo_noc_req_flits` | Solo request terminal flits | 2466 | 2449 | +0.69% |
| `solo_noc_rsp_flits` | Solo response terminal flits | 1792 | 1716 | +4.43% |
| `solo_dram_rd_reqs` | Solo DRAM reads | 279 | 279 | +0.00% |
| `solo_dram_wr_reqs` | Solo DRAM writes | 1024 | 1024 | +0.00% |
| `solo_noc_stall_cycles` | Phase 1: Solo blocked injection terminal-cycles | 2903 | 2921 | -0.62% |
| `conc_noc_stall_cycles` | Phase 2: Concurrent blocked injection terminal-cycles | 51095 | 47986 | +6.48% |
| `conc_noc_req_flits` | Phase 2: Concurrent VN_REQ Flits | 12273 | 11479 | +6.92% |
| `conc_noc_rsp_flits` | Phase 2: Concurrent VN_RSP Flits | 31300 | 28900 | +8.30% |
| `conc_dram_rd_reqs` | Phase 2: Concurrent DRAM Reads | 10163 | 9363 | +8.54% |
| `conc_dram_wr_reqs` | Phase 2: Concurrent DRAM Writes | 1024 | 1024 | +0.00% |
| `total_soc_cycles` | Total SoC Wall Cycles | 188417 | 224715 | -16.15% |

- **CModel Contention Slowdown** from solo GPU = `11107` cycles vs Concurrent GPU = `18647` cycles (`+67.89%`).
- **RTL Contention Slowdown** from solo GPU = `11268` cycles vs Concurrent GPU = `13390` cycles (`+18.83%`).

## 4. Architectural Attribution of CModel vs. RTL Differences

1. **NoC, NI & Shared Memory Alignment**
   - Flits count accepted terminal transfers. Stalls count cycles with valid asserted and ready low, summed across injection terminals. The standalone paired tests isolate network timing. Full-system differences include the AXI packetization, DRAM arbitration and cache evictions.
2. **XiangShan Kunminghu V3 `DefaultConfig` Host Core & `OpenNCB` Bridge**
   - Both CModel and RTL run full-scale Kunminghu V3 `DefaultConfig` (1 core, `64kB` L1I/L1D, `2MB` L2, `32MB` L3/OpenLLC). `system.membus` (`forward=7`, `response=8`, `snoop_rsp=1`) approximates the `OpenNCB` bridge. The chase measures the full memory path, including cache hits and contention.
3. **Vortex GPGPU Execution (`SimX` vs `Vortex_axi` RTL)**
   - Both execute the same kernel. The SimX bridge splits 64-byte requests into two 256-bit transfers with per-byte write masks, matching the Vortex AXI width adapter.
