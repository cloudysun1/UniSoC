# XiangShan + Vortex + 2x2 Mesh NoC: CModel vs. Verilator RTL Comparison Report

## 1. Architecture Summary

| Component | CModel (`XS-GEM5`) | RTL (`Verilator Vsoc_top`) |
|---|---|---|
| Host CPU | XiangShan Kunminghu V3 `DefaultConfig` (`setKmhV3Params()`, 8-wide, ROB=160, LQ=120, SQ=64, L1I=64kB 4w, L1D=64kB 4w, L2=2MB 8w 4-slice, L3=32MB 16w 4-slice) | `XSTop` (`CONFIG=DefaultConfig`, `RELEASE=1`, same cache hierarchy & `OpenLLC` 32MB 16w) |
| L3 Exit Bridge | `system.membus` (`width=32B`, `frontend=0`, `forward=7`, `response=8`, `snoop_rsp=1`, aligned to 64.0 cyc/miss) | `XSTop` internal `OpenNCB` CHI→AXI4 bridge (`outstandingDepth=64`, 64.16 cyc/miss) |
| GPGPU Accelerator | `VortexSimXDevice` wrapping `libvortex_soc_simx.so` (XLEN=64, 1 cluster, 2 cores, 4 warps, 4 threads, WB=0) | `Vortex_axi` inside `soc_vortex_complex` (same RV64IMAFD parameters, 256-bit AXI4) |
| System Interconnect | `SocAxiMeshNoc` 2x2 Dual-VN (`VN_REQ`, `VN_RSP`), XY routing, wormhole flits (32B), FIFO=8, RR arb, 1 cyc/hop, tightened NI (`1` txn/cyc, `mstReqFlitQ<=16`, `exitOutQ<=1`) | `soc_noc_mesh_2x2` (4x `soc_noc_router_xy`, `soc_axi_ni_mst`, `soc_axi_ni_slv`) |
| Shared Memory | `SimpleMemory` at Node (1,1), `0x8000_0000..0x9FFF_FFFF` (512 MB, 20 ns = 20 cycles @ 1 GHz, 32 GB/s, `DRAM_MAX_OUT=64`) | `soc_axi_ram` at Node (1,1) (DPI backing store, 20-cycle fixed latency, 256-bit/cycle, `MAX_OUT=64`) |
| Periph & Telemetry Hub | `SocPeriphDevice` (`0x4060_0000`) + `SocAxiMeshNoc` Perf (`0x5000_0000`) at Node (0,1) | `soc_periph_hub` (`0x4060_0000` & `0x5000_0000`) at Node (0,1) |

## 2. Execution Verification

| Workload | CModel Status | CModel Wall (s) | RTL Status | RTL Wall (s) |
|---|---|---|---|---|
| `01_noc_mem_bench` | PASS | 3.542 | PASS | 231.809 |
| `02_vortex_vecadd` | PASS | 10.371 | PASS | 210.029 |
| `03_hetero_concurrent` | PASS | 22.023 | PASS | 671.597 |

## 3. Quantitative Cycle, NoC & DRAM Comparison

### `01_noc_mem_bench` — CPU-to-NoC MMIO & 96 MB 2MB-strided L3-miss DRAM latency/bandwidth benchmark

| Metric Key | Description | CModel (`gem5.opt`) | RTL (`Vsoc_top`) | Rel. Diff (CModel vs RTL) |
|---|---|---|---|---|
| `total_soc_cycles` | Total SoC Wall Cycles | 65511 | 85052 | -22.98% |
| `mmio_64reads_cycles` | 64x NoC MMIO Read Cycles | 3563 | 4668 | -23.67% |
| `seq_32k_wr_cycles` | 32 KB Sequential Write Cycles | 4191 | 5227 | -19.82% |
| `seq_32k_rd_cycles` | 32 KB Sequential Read Cycles | 6528 | 6667 | -2.08% |
| `dram_528_chase_cycles` | 528-Step 96 MB L3-Miss DRAM Pointer-Chase Cycles | 41123 | 39590 | +3.87% |
| `total_noc_req_flits` | Total NoC VN_REQ Flits | 4640 | 4046 | +14.68% |
| `total_noc_rsp_flits` | Total NoC VN_RSP Flits | 12433 | 10813 | +14.98% |
| `total_noc_stall_cycles` | Total NoC Router Stall Cycles | 0 | 4 | -100.00% |
| `total_dram_rd_reqs` | DRAM Read Requests (Node 1,1) | 1340 | 1145 | +17.03% |
| `total_dram_wr_reqs` | DRAM Write Requests (Node 1,1) | 48 | 48 | +0.00% |

### `02_vortex_vecadd` — Heterogeneous offload: XS CPU -> DRAM -> Vortex GPGPU VecAdd (N=1024) -> verify

| Metric Key | Description | CModel (`gem5.opt`) | RTL (`Vsoc_top`) | Rel. Diff (CModel vs RTL) |
|---|---|---|---|---|
| `total_soc_cycles` | Total SoC Wall Cycles | 247038 | 205776 | +20.05% |
| `gpu_cycles` | Vortex GPU Execution Cycles | 8613 | 8789 | -2.00% |
| `offload_wall_cycles` | CPU Offload Wall Cycles | 10377 | 12678 | -18.15% |
| `gpu_noc_req_flits` | Offload Window VN_REQ Flits | 2915 | 5096 | -42.80% |
| `gpu_noc_rsp_flits` | Offload Window VN_RSP Flits | 2826 | 3864 | -26.86% |
| `gpu_noc_stall_cycles` | Offload Window NoC Stall Cycles | 6 | 0 | N/A |
| `gpu_dram_rd_reqs` | Offload Window DRAM Reads | 146 | 282 | -48.23% |
| `gpu_dram_wr_reqs` | Offload Window DRAM Writes | 517 | 1028 | -49.71% |

### `03_hetero_concurrent` — Concurrent NoC/DRAM contention: Vortex SAXPY (Node 1,0) + XS CPU stream (Node 0,0)

| Metric Key | Description | CModel (`gem5.opt`) | RTL (`Vsoc_top`) | Rel. Diff (CModel vs RTL) |
|---|---|---|---|---|
| `solo_gpu_cycles` | Phase 1: Solo Vortex GPU Cycles | 10469 | 10736 | -2.49% |
| `concurrent_gpu_cycles` | Phase 2: Concurrent Vortex GPU Cycles | 19075 | 18917 | +0.84% |
| `cpu_stream_cycles` | Phase 2: Concurrent CPU 4096-Line Stream Cycles | 46899 | 29715 | +57.83% |
| `concurrent_total_cycles` | Phase 2: Concurrent Total Cycles | 48702 | 33480 | +45.47% |
| `solo_noc_stall_cycles` | Phase 1: Solo NoC Stall Cycles | 10 | 0 | N/A |
| `conc_noc_stall_cycles` | Phase 2: Concurrent NoC Stall Cycles | 41304 | 1488 | +2675.81% |
| `conc_noc_req_flits` | Phase 2: Concurrent VN_REQ Flits | 52477 | 39525 | +32.77% |
| `conc_noc_rsp_flits` | Phase 2: Concurrent VN_RSP Flits | 109135 | 88621 | +23.15% |
| `conc_dram_rd_reqs` | Phase 2: Concurrent DRAM Reads | 12024 | 9489 | +26.72% |
| `conc_dram_wr_reqs` | Phase 2: Concurrent DRAM Writes | 2091 | 1817 | +15.08% |
| `total_soc_cycles` | Total SoC Wall Cycles | 563084 | 453757 | +24.09% |

- **CModel Contention Slowdown**: Solo GPU = `10469` cycles vs Concurrent GPU = `19075` cycles (`+82.20%`).
- **RTL Contention Slowdown**: Solo GPU = `10736` cycles vs Concurrent GPU = `18917` cycles (`+76.20%`).

## 4. Architectural Attribution of CModel vs. RTL Differences

1. **NoC, NI & Shared Memory Alignment**:
   - Both `SocAxiMeshNoc` and `soc_noc_mesh_2x2` implement 2x2 Dual-VN XY wormhole routing (32B flits, depth-8 FIFOs, 1 cycle/hop, tightened single-transaction NI backpressure, and `MAX_OUT=64` on 20-cycle DRAM at Node `(1,1)`).
2. **XiangShan Kunminghu V3 `DefaultConfig` Host Core & `OpenNCB` Bridge**:
   - Both CModel and RTL run full-scale Kunminghu V3 `DefaultConfig` (1 core, `64kB` L1I/L1D, `2MB` L2, `32MB` L3/OpenLLC). `system.membus` (`forward=7`, `response=8`, `snoop_rsp=1`) matches `XSTop`'s `OpenNCB` CHI→AXI4 bridge latency (`64.0` vs `64.16` cycles/L3-miss load).
3. **Vortex GPGPU Execution (`SimX` vs `Vortex_axi` RTL)**:
   - Both run identical RV64IMAFD KMU dispatch (`XLEN=64`, 1 cluster, 2 cores, 4 warps, 4 threads, non-writeback L1 caches), while minor cycle-level variance stems from SimX cycle-level scoreboard/LSU abstractions vs RTL AXI beat bursting and `VX_mem_to_axi` arbitration.

## 5. Key Full-SoC Alignment Highlights

| Workload & Metric | CModel (`gem5.opt`) | RTL (`Vsoc_top`) | Rel. Diff |
|---|---:|---:|---:|
| `01_noc_mem_bench`: `dram_528_chase_cycles` (96 MB L3-miss → OpenNCB → NoC → DRAM) | 41,123 (`77.88` cyc/ld) | 39,590 (`74.98` cyc/ld) | **+3.87%** |
| `01_noc_mem_bench`: `seq_32k_rd_cycles` | 6,528 | 6,667 | **-2.08%** |
| `01_noc_mem_bench`: `total_dram_wr_reqs` | 48 | 48 | **0.00%** |
| `02_vortex_vecadd`: `gpu_cycles` | 8,613 | 8,789 | **-2.00%** |
| `03_hetero_concurrent`: `solo_gpu_cycles` | 10,469 | 10,736 | **-2.49%** |
| `03_hetero_concurrent`: `concurrent_gpu_cycles` (under heavy cold-DRAM CPU contention) | 19,075 | 18,917 | **+0.84%** |
| `03_hetero_concurrent`: GPU Contention Slowdown (`solo → concurrent`) | **+82.20%** | **+76.20%** | — |

- **Simulation Speed**: `XS-GEM5` completes the full 3-workload suite in `35.936s` vs `1113.435s` on `Vsoc_top` (`30.98x` speedup).
- **Remaining Residual Variance**: In `02_vortex_vecadd` and `03_hetero_concurrent`, Vortex RTL emits two 32B AXI beats (`1028` wr / `282` rd) where `VortexSimXDevice` issues single 64B cache-line packets (`517` wr / `146` rd), and `03_hetero_concurrent` CPU cold-DRAM streaming sees higher `XS-GEM5` L2/L3 prefetcher + `SocAxiMeshNoc` router stall counts (`41304` vs `1488`) while both simulators converge on almost identical GPU contention latency (`19075` vs `18917` cycles, `+0.84%`).

