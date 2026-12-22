# DefaultConfig 周期校准结果

相对误差按 (CModel − RTL) / RTL 计算。RTL 为固定参考值。启动及向量探针为新增用例。

| 负载 | 指标 | RTL | 校准前 | 校准后 | 原误差 | 新误差 |
|---|---|---:|---:|---:|---:|---:|
| cpu_01_alu_branch | alu_ilp_cycles | 85389 | 81780 | 81713 | -4.23% | -4.31% |
| cpu_01_alu_branch | alu_dep_cycles | 147363 | 147468 | 147468 | +0.07% | +0.07% |
| cpu_01_alu_branch | branch_ctrl_cycles | 571069 | 564181 | 566380 | -1.21% | -0.82% |
| cpu_01_alu_branch | total_soc_cycles | 1132772 | 1103161 | 1116600 | -2.61% | -1.43% |
| cpu_02_fp_compute | fpu_dgemm_cycles | 15811 | 15026 | 15026 | -4.96% | -4.96% |
| cpu_02_fp_compute | total_soc_cycles | 123533 | 107879 | 118511 | -12.67% | -4.07% |
| cpu_03_cache_hierarchy | l1d_hit_cycles | 16213 | 16405 | 16405 | +1.18% | +1.18% |
| cpu_03_cache_hierarchy | l2_hit_cycles | 23914 | 20486 | 24582 | -14.33% | +2.79% |
| cpu_03_cache_hierarchy | l3_hit_cycles | 33050 | 41866 | 32739 | +26.67% | -0.94% |
| cpu_03_cache_hierarchy | dram_miss_cycles | 33874 | 29310 | 33664 | -13.47% | -0.62% |
| cpu_03_cache_hierarchy | total_soc_cycles | 157249 | 137193 | 150084 | -12.75% | -4.56% |
| cpu_04_stream_prefetch | stream_cold_init_cycles | 40637 | 34786 | 36644 | -14.40% | -9.83% |
| cpu_04_stream_prefetch | stream_copy_256k_cycles | 32985 | 33007 | 32983 | +0.07% | -0.01% |
| cpu_04_stream_prefetch | stream_triad_256k_cycles | 63244 | 60745 | 60898 | -3.95% | -3.71% |
| cpu_04_stream_prefetch | total_soc_cycles | 159858 | 139567 | 153375 | -12.69% | -4.06% |
| cpu_05_qsort_bsearch | qsort_4k_cycles | 643123 | 600094 | 601697 | -6.69% | -6.44% |
| cpu_05_qsort_bsearch | bsearch_2k_cycles | 304146 | 293190 | 294265 | -3.60% | -3.25% |
| cpu_05_qsort_bsearch | total_soc_cycles | 997281 | 931318 | 945515 | -6.61% | -5.19% |
| cpu_calibration | boot_to_first_read_cycles | 8899 | — | 8900 | — | +0.01% |
| cpu_calibration | uart_write_cycles | 8879 | — | 8900 | — | +0.24% |
| cpu_calibration | mmio_read_cycles | 7753 | — | 7736 | — | -0.22% |
| 01_noc_mem_bench | mmio_64reads_cycles | 4668 | 3563 | 4468 | -23.67% | -4.28% |
| 01_noc_mem_bench | seq_32k_wr_cycles | 5227 | 4191 | 4192 | -19.82% | -19.80% |
| 01_noc_mem_bench | seq_32k_rd_cycles | 6667 | 6528 | 6491 | -2.08% | -2.64% |
| 01_noc_mem_bench | dram_528_chase_cycles | 39590 | 41123 | 41428 | +3.87% | +4.64% |
| 01_noc_mem_bench | total_soc_cycles | 85052 | 65511 | 81110 | -22.98% | -4.63% |
| 02_vortex_vecadd | gpu_cycles | 8789 | 8613 | 9143 | -2.00% | +4.03% |
| 02_vortex_vecadd | offload_wall_cycles | 12678 | 10377 | 11083 | -18.15% | -12.58% |
| 02_vortex_vecadd | total_soc_cycles | 205776 | 247038 | 50063 | +20.05% | -75.67% |
| 03_hetero_concurrent | solo_gpu_cycles | 10736 | 10469 | 11274 | -2.49% | +5.01% |
| 03_hetero_concurrent | solo_wall_cycles | 14979 | 12242 | 13236 | -18.27% | -11.64% |
| 03_hetero_concurrent | concurrent_gpu_cycles | 18917 | 19075 | 14399 | +0.84% | -23.88% |
| 03_hetero_concurrent | cpu_stream_cycles | 29715 | 46899 | 60561 | +57.83% | +103.81% |
| 03_hetero_concurrent | concurrent_total_cycles | 33480 | 48702 | 62528 | +45.47% | +86.76% |
| 03_hetero_concurrent | total_soc_cycles | 453757 | 563084 | 187552 | +24.09% | -58.67% |

- CPU 分阶段的平均绝对百分比误差（13 项等权）为 7.30% → 2.99%。
- CPU 总周期的平均绝对百分比误差（5 项等权）为 9.47% → 3.86%。
