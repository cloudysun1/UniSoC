# SoC 基准测试目录

[上游地址与版本](sources.tsv) · [校验记录](smoke/verification.log) · [对齐审计](../docs/cmodel_rtl_alignment.md)

在工程根目录运行 `python3 benchmarks/verify.py` 可离线复核归档、已有 Git 版本、样例、模型哈希和张量索引。external 保存新下载的源码，archives 保留 GitHub 源码包。riscv-tests 使用浅克隆，env 已按上游指定提交填充。builtin 使用相对链接指向已有的 third_party 和 sw。各套件沿用自己的许可。以下测试用途根据源码整理，执行情况见末节。

## 组件选型

| 组件 | 本地测试入口和优先用例 | 校验内容与建议观测量 |
|---|---|---|
| XS 取指、重命名 | [frontendtest](external/nexus-am/tests/frontendtest/tests/README.md) 的 2fetch、ifuwidth、fetchfrag、renamewidth | 同行双块取指、取指碎片、重命名吞吐，比较 IPC、气泡 |
| XS 分支预测 | 同目录 brnum、tage1–5、ittage、rastest、ras_recursive，加 [BTB 压力测试](builtin/xs-micro/btb_victim_cache_stress.s) | 分支密度、方向、间接目标、返回栈，比较重定向和误预测 |
| XS 发射与执行 | [XS-GEM5 microbench](builtin/xs-micro) 的 iq_dependency、iq_resource、iq_memory、regport_stress、regport_x0_stress 和 [fma-wakeup](external/nexus-am/tests/fma-wakeup) | 数据依赖、发射端口竞争、访存重放、寄存器读端口、FMA 唤醒与异常标志 |
| 指令功能 | [riscv-tests/isa](external/riscv-tests/isa) 的 rv64ui、um、ua、uf、ud 系列和 [cputest](external/nexus-am/tests/cputest) | 整数、乘除、原子、浮点运算结果。先用共同 ISA 子集，RVV 单列 |
| Cache 与 TLB 相关访存 | [MAProbe](external/nexus-am/apps/maprobe)、[cachetest](external/nexus-am/tests/cachetest/tests)、[softprefetchtest](external/nexus-am/tests/softprefetchtest)、[cpu_03/04](builtin/cpu) | 扫工作集、步长、同组冲突、指针追逐、预取。记录各级命中、缺失和周期。MAProbe 默认 L2/L3/内存为 1/6/1024 MiB，使用前需按本机 2/32/512 MiB 调整 |
| DRAM 和内存通路 | [mem_test_latency、mem_test_bw](external/nexus-am/apps/mem_test)、[香山 STREAM](external/nexus-am/apps/stream)、[STREAM](external/STREAM)、[gem5 流量源](builtin/traffic_gen)、[DRAM sweep](builtin/dram) | 依赖加载延迟、Copy/Scale/Add/Triad 带宽、随机与步长流量、读写混合。延迟和带宽分开测，固定预取器状态 |
| Vortex SIMT 和执行 | [regression](builtin/vortex/regression) 的 arith、intfp_mix、fmaf、fp_flags、diverge、diverge_loop、shfl、vote、occupancy | 整浮点结果、分歧重汇合、跨线程通信、活跃 warp 和执行周期 |
| Vortex 存储层次 | 同目录 chase、cache_ways、sector_merge、lmem_access、ldst_wide、mstress、wb_drain，另见 [unittest](builtin/vortex/unittest) 的 cache_flush、cache_replay_evict | 冷热链延迟、Cache 冲突、分段合并、局部存储、宽访存、写缓冲排空。按配置筛选，WB 关闭时不能用写回测试推断性能 |
| Vortex 同步和控制 | amo、bar_vis、bar_fence_scope、fence_mp、ldst_order、multikernel、[runtime](builtin/vortex/runtime) | 原子性、屏障可见性、访存顺序、连续发射与完成 |
| AXI / NI / RAM | [cocotbext-axi](external/cocotbext-axi/tests/axi/test_axi.py) 的 read/write、words、stress、idle/backpressure | 测试框架和示例。需接入 DUT，重点比较 32/64 B、稀疏 WSTRB、AR/AW 次数、R/B 完成和反压 |
| Mesh NoC | [BookSim2](external/booksim2/src/traffic.cpp)、[本地 2×2 配置](noc/mesh22.cfg)、[Garnet synthetic](builtin/garnet_synth_traffic.py) | uniform、transpose、bitcomp、hotspot(3) 流量。比较每跳 flit、各 VN 停顿、延迟与负载曲线。BookSim 的两 VC 与本机两 VN 语义不同，需向两端回放相同请求 |
| 外设、计数器和退出 | [香山 mmiotest](external/nexus-am/tests/mmiotest)、[本机 mmio](peripheral/mmio.c) | UART 状态和输出、周期单调性、CPU 到外设的请求与返回计数、退出码。上游 MMIO 地址需检查 |

## 整机与目标负载

| 套件 | 建议用例 | 适用范围 |
|---|---|---|
| [现有 SoC 裸机程序](builtin/soc) | 01_noc_mem_bench、02_vortex_vecadd、03_hetero_concurrent | 已接入双端的 MMIO/内存、GPU 卸载、CPU 与 GPU 并发基线 |
| [香山预编译](builtin/xs-ready)、[nexus-am](external/nexus-am/apps) | MicroBench、CoreMark、Dhrystone | CPU 主导的整机回归。检查启动、串口、退出 ABI |
| [Embench-IoT](external/embench-iot/src) | 19 个目录，优先 matmult-int、depthconv、picojpeg、wikisort | 嵌入式应用组合，需接本机板级计时和输出 |
| [MachSuite](external/MachSuite) | gemm/blocked、spmv、bfs、stencil、fft | 规则计算、稀疏和不规则访存。可用 C 参考实现校验 GPU 移植 |
| [Hetero-Mark](external/Hetero-Mark/src) | hist、bs、fir、kmeans、pr | CPU/GPU 分工、传输和同步。原生 API 需移植。[上游数据脚本](external/Hetero-Mark/download_data.sh) 指向的 Google Drive 下载返回 404，未取得附加数据包。hist、bs 可生成输入，比较前固定随机种子 |
| [Vortex OpenCL](builtin/vortex/opencl) | bfs、sgemm、spmv、hotspot、kmeans | 异构应用候选，依赖 OpenCL 运行时 |
| [Qwen3-8B](models/Qwen3-8B) | [Vortex 算子](builtin/vortex/regression) sgemm、sgemv、softmax、flash_attn | 分别覆盖 prefill 投影、逐 token decode 投影、归一化和注意力的部分计算。完整推理还需 RMSNorm、RoPE、SwiGLU、GQA、KV Cache 等 |

[Qwen 官方模型](https://huggingface.co/Qwen/Qwen3-8B) 为原始 BF16 版本。权重从 [ModelScope](https://www.modelscope.cn/models/Qwen/Qwen3-8B) 获取，按 Hugging Face 版本清单验过五片 SHA-256 和全部 399 个张量的索引。权重共 16,381,516,776 字节，超过本机 512 MiB DRAM。尚未运行完整推理。

[小型投影样例](models/q_proj_sample) 取第 0 层 q_proj 前 32 行，保留 4096 列，BF16 展开成 FP32，配固定合成输入和高精度累加后舍入的参考输出。适合移植到 sgemv 后做容差比较。用 `python3 benchmarks/models/qwen_probe.py` 重建。该样例只测一次矩阵向量乘。

## 已做的检查

- `bash benchmarks/peripheral/run.sh` 编译并在两端运行新写的 MMIO 微基准。16 轮状态与周期读取均 PASS，gem5 1550 周期，RTL 2294 周期。[gem5 日志](peripheral/out/gem5.log) · [RTL UART](peripheral/out/uart.log)
- [smoke/xs](smoke/xs) 有本次交叉编译的 RV64GC MAProbe、CoreMark 两轮、mem_test_bw 和 mem_test_latency（INST=32）。另编译了 riscv-tests rv64ui/add。尚未接入本机启动和退出。mem_test_latency 编译时放宽了一项未使用变量警告。MicroBench 源码重编译缺少 RISC-V C++ 前端 cc1plus，已有上游 microbench.bin 可供移植参考。
- [smoke](smoke) 保存宿主机 STREAM 缩小规模结果、MachSuite blocked GEMM 检查结果和独立 BookSim 四种流量日志。这些结果不代表 SoC 实测。其余新增套件仅做源码收集和检查。XS-GEM5 microbench 默认使用 SE，Vortex regression 通常依赖主机 runtime，都需要适配裸机启动、内存布局与结果输出。
