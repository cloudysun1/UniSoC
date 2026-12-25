# PopNet 和 DDR 控制器的整机替换实验

本轮在[原 56 组整机测试](../generalization/report.md)的 CModel 中分别替换一个组件。完整 SoC RTL 和原始 CModel 使用上轮归档结果，新增 112 次混合仿真。校准项保持不变。

|组合|执行网络|DDR 时序|相对原 CModel 目标周期有变化的组数|
|---|---|---|---:|
|原 CModel|嵌入式 PopNet|快速模型|基线|
|fabric|Verilator 编译的 Constellation_NoC|快速模型|0/56|
|ddr|嵌入式 PopNet|Verilator 编译的 LiteDDR4 和仿真 PHY|0/56|

[逐项数据与动态库摘要](comparison.csv)列出目标周期、仿真总周期、注入和交付计数。各次均通过固件检查。两项替换下，除宿主机用时外，提取的全部仿真指标均与原 CModel 一致。完整 SoC RTL 与原 CModel 的目标阶段 MAPE 仍为 4.49%。

## 实验边界

- fabric 由 Constellation 输出驱动 gem5。原有 PopNet 同步获得相同的终端输入和接收条件，逐步比较 5 个端口是否接收、已交付的 flit 标识及网络活动状态。跨越 12,736,798 个仿真周期，累计接收和交付 1,040,997 个终端 flit。空闲区间使用 PopNet 原有跳周期机制。这里统计的是终端 flit，窄链路内部的分片不重复计数。
- 396 位模式沿用 gem5 将 DRAM 出口槽移交 AXI 适配器的语义，上一周期的消费状态在下一次调用时确认。256 位模式沿用宽度转换器自己的出口暂存。载荷用标识符代替，检查时序与标识顺序。未比较内部每个寄存器或载荷数据位。
- ddr 只替换控制器和仿真 PHY。两种实验都沿用 CModel 的 CPU、GPU、缓存、AXI 网络接口、请求发送时机及端点背压。没有把整机 RTL 的请求轨迹强制输入 CModel。实验不能证明这些接口与整机 RTL 等价，也不能外推到未测架构。
- 五种网络覆盖原矩阵的 8 个配置。base、cpu128、gpu4、ddr250 使用完全相同的 Constellation.sv。其余网络为 xy2、yx8、proof 和 narrow。各架构继续使用原有对应的 PopNet 动态库。

## 下一步定位

1. [非并发卸载分解](../generalization/offload.csv)中 32 组的主机卸载窗口减设备计时均偏短，中位数少 1,351 周期。29 组的这部分绝对偏差大于 GPU 设备计时的绝对偏差。应分别标记复位、DCR 配置、启动、完成轮询和计数读取，先核对两端计时边界。
2. narrow 上 VecAdd 的 5,633 周期缺口中，4,318 周期在设备计时窗口内，另 1,315 周期在窗口外。设备计时也包括等候内存。应对齐 GPU 访存桥、AXI 分包和终端 ready 的逐笔轨迹。
3. [并发指标](../generalization/metrics.csv)中 cpu128 的 Mixed 窗口内 CModel/RTL 的 DRAM 读请求为 1,876/1,972，请求 flit 为 3,992/4,105。计数包含并发流量，不能全部归入 GPU。下一步区分 CPU 预取、需求访问和 GPU 请求，比较首个不同的注入时刻及在途数。

## 复跑

在保留上一轮工作区构建和固件的工程根目录执行。编译及仿真日志保存在 out/noc_attribution。诊断用插件独立于日常仿真路径。

```bash
source scripts/env.sh
bash benchmarks/noc/attribution/build.sh
python3 benchmarks/noc/attribution/run.py
python3 benchmarks/noc/attribution/check.py
```
