# 香山 CPU 的 CModel 校准

> 本文整机结果对应旧网络。当前实现与计数口径见 [Constellation 和 PopNet 校准](noc_calibration.md)。

2026-12-19 · 单核 Kunminghu V3 DefaultConfig · 1 GHz

以已有的 XSTop Verilator RTL 为基准。只调整 XS-GEM5 及其 SoC 配置和仿真控制。RTL、硬件参数文件、原有五个基准的源码和历史结果保持不变。所有程序共用一份配置，周期来自固件计数器。

[完整周期表](../results/cpu_calibration/cycles.md) · [固定参考数据](../results/cpu_calibration/reference.json) · [运行日志与实际配置](../results/cpu_calibration/logs) · [本次使用的程序与模拟器哈希](../results/cpu_calibration/sha256.txt)

## 结果与使用范围

| CPU-only 指标 | 校准前 | 校准后 |
|---|---:|---:|
| 13 个程序阶段的平均绝对百分比误差 | 7.30% | 2.99% |
| 5 个程序总周期的平均绝对百分比误差 | 9.47% | 3.86% |
| L1D 指针追逐 | +1.18% | +1.18% |
| L2 指针追逐 | −14.33% | +2.79% |
| L3 指针追逐 | +26.67% | −0.94% |
| DRAM 冲突访问 | −13.47% | −0.62% |

相对误差为 (CModel − RTL) / RTL，平均值对各项等权。阶段指标只含五个原有 CPU 程序的计算或访存段。总周期取各自固件的 total_soc_cycles，包含启动、准备和读计数器前的串口输出，终止前的最后几次打印不在其中。两组统计分开计算。新增探针和三个整机程序都未计入平均值。

用 cpu_03 和独立 MMIO 循环校准，另用整机 01 检查访存延迟的取舍。浮点、整数、排序以及流式程序用于回归。剔除 cpu_03 后，其余 9 个阶段的平均绝对百分比误差由 4.35% 降到 3.71%，4 个程序总周期的误差由 8.65% 降到 3.68%。校准后总周期均偏短。剩余阶段误差较大的有流式冷初始化 −9.83%、快速排序 −6.44%、DGEMM −4.96%。整数并行循环由 −4.23% 变为 −4.31%。

三个整机程序均通过。并发场景 CPU 流式阶段从 +57.83% 改善到 +28.96%，同一时间窗的 GPU 周期从 +0.84% 退化到 +20.21%。并发窗口总周期仍偏高 20.99%。该窗口的 NoC 请求 flit 从 52477 降到 38554，RTL 为 39525。流量更接近并不能证明争用时序正确。未调整 GPU 和 NoC，暂不据此判定异构并发设计的排名。

## 模型与证据

- [公共 CPU 配置](../cmodel/configs/xs_cpu.py) 在上游 kmhv3 预设之后应用平台宽度、队列、L1 容量和替换策略，并按每片容量推导 L2 的组数和路数。CPU-only 和 SoC 共用此入口。9 次正式运行中，config.ini 的 system.cpu、system.l2、system.l3、system.tol2bus、system.tol3bus 前缀共 5193 项完全相同，含连接元数据。额外用 --rob-total-entry 128 运行探针，确认 [numROBEntries=128](../results/cpu_calibration/rob128.ini) 且程序通过。此项只检查 CModel 参数传递。
- 开启 RVV 和 FDIP。L1I 为 4 个需求和 10 个预取槽，L1I、L3 采用 4 路和 16 路 TreePLRU 近似 RTL 的 setplru 和 plru。对照 [ICache 参数](../third_party/XiangShan/src/main/scala/xiangshan/frontend/icache/Parameters.scala) 和 [OpenLLC 参数](../third_party/XiangShan/XSCache/src/main/scala/openLLC/LLCParam.scala)。
- 修复 [MSHR 请求权限](../third_party/XS-GEM5/src/mem/cache/mshr.cc) 的指令预取路径。HardPFReq 默认要求可写，但 FDIP 不应从脏 DCache 行获取独占所有权。保留只读 ICache 断言和数据预取路径。[同地址跟踪](../results/cpu_calibration/fdip.log) 记录了 0x80000540 的 ReadCleanReq 和返回。cpu_03 实际发出 65 次指令预取。
- RTL 的 CoupledL2 包含 L1，单节点 OpenLLC 采用排他策略。gem5 的 mostly_incl 在 L1 仍有副本时会丢弃干净的 L2 写回。启用 L1D writeback_clean 补足这条数据路径。该近似会增加部分 L1 到 L2 的流量，未逐拍模拟 RTL 的反向失效。RTL 本身的 alwaysReleaseData 仍为 false。
- cpu_03 的 DRAM 段只循环 48 条同组缓存行。开启指令预取和 PLRU 后、调整写回及延迟前，最后 528 次对应的 L3 读有 162 次命中。校准后为 33 次命中、495 次未命中。该阶段的平均周期不能直接当作纯 DRAM 延迟。L2 返回延迟由 1 调至 3，L3 数据延迟由 5 调至 2，L3 响应延迟由 0 调至 2。它们是合并后的路径参数。OpenNCB 近似仍为前向 7、返回 8，外部内存仍为 20 周期。
- [仿真控制](../cmodel/gem5_ext/soc_noc/soc_periph_device.cc) 依据 [目录复位逻辑](../third_party/XiangShan/XSCache/src/main/scala/openLLC/Directory.scala) 在冷启动暂缓 CPU 执行。4 个分片并行，每片 32 MiB / 4 / 16 / 64 B = 8192 组，每拍一组。[启动跟踪](../results/cpu_calibration/logs/cpu_calibration_m5out/trace) 显示首次执行在 tick 8192000。RTC 按两个 RTL 顶层每 50 拍翻转一次的接线设为 10 MHz。外设计数器和串口的等效 PIO 延迟为 7 ns，写完成另加 22 周期。使用单次启动事件，不逐项清零仿真缓存。
- [新增探针](../sw/cpu_bench/cpu_calibration.c) 通过外设计数器和 fence 测写完成时间。启动到第一次读计数器，RTL 和 gem5 分别为 8899 和 8900 周期。128 次 UART 写分别为 8879 和 8900，128 次 MMIO 读加计时开销分别为 7753 和 7736。探针还验证了 4 个 e32 元素的向量加法和写回。

## 限制

额外的 [向量转标量短程序](../results/cpu_calibration/rvv_debug) 含 vmv.x.s，在 gem5 正常退出，RTL 跑到 50000 周期未退出。尚未定位卡点，不能断言是某条指令的缺陷。向量加法加存储通过只覆盖该路径。XS-GEM5 仍有 classic cache 的 load wake / loadcancel 告警。冷启动释放执行时还会提示电源状态已开启，当前校准只用于时序，不评估启动能耗。寄存器堆分 bank 仲裁、前端缓冲和预取器内部时序仍有抽象，详见[先前核对记录](cpu_config_alignment.md)。当前只验证了 DefaultConfig，没有成对扫描多个 RTL 设计点。

## 复现

重建了原五个固件，校准前 CModel 指标均复现历史记录。使用未修改的 Vcpu_only_top 复跑了 cpu_02、cpu_03、cpu_04 和新增探针，前三项指标逐项复现历史 RTL。cpu_01、cpu_05 及整机对照使用历史 RTL，无法从旧日志确认其完整构建哈希。所有 CModel 结果均为本次运行。另在独立目录串行复跑了 9 个程序，生成的周期表逐字节相同。

在工程根目录运行以下命令。默认检查已保存的日志、配置、退出码和仿真 tick。加 --rerun 时只重跑 CModel，输出到单独的 rerun 目录，保持参考数据不变。

```bash
source scripts/env.sh
python3 scripts/check_cpu_calibration.py
make gem5
make -C sw
make -C sw/cpu_bench all calibration
python3 scripts/check_cpu_calibration.py --rerun
```

若需要单独复测新增探针的 RTL，可使用已编译的模拟器。

```bash
rtl/sim_cpu/obj_dir/Vcpu_only_top --cpu-bin sw/build/cpu_calibration.bin --max-cycles 65000
```
