# 以 Constellation RTL 为基准校准嵌入式 PopNet

> 本文整机测量和内存相关描述对应原固定延迟内存版本。共享 DDR4 接入后的路径和整机结果见[内存校准](memory_calibration.md)。

## 当前接入

[SoC 顶层](../rtl/top/soc_top.sv) 通过 [soc_constellation](../rtl/noc/soc_constellation.sv) 连接 Chisel 生成的 `Constellation_NoC`。旧路由器与旧 mesh 已退出构建。保留了 AXI 主从网络接口和 FIFO，继续负责地址译码、AXI ID、突发、字节选通与包边界。使用 Constellation 原生终端接口，可以保留现有 AXI 语义与双 VN。两端都采用同一个 SoC 时钟。

[XS-GEM5 系统](../cmodel/configs/xs_vortex_soc.py) 用 `SocPopNet` 加载 `libpopnet_soc.so`。所有计时请求和响应走嵌入式网络。缺少库会报错退出。原子和功能性访问仍直接到设备，供初始化或调试使用。

[适配层](../cmodel/popnet/adapter.cc) 复用 PopNet 的路由器、flit、输入队列、输出 VC、XY 路由、邻居计算、VC 选择、线传输与信用事件。gem5 驱动周期推进，空闲时跳过无流量周期并保留仲裁相位。针对 Constellation 实现了终端队列、轮转仲裁、同流顺序约束、尾 flit 释放 VC、信用返回、阻塞和位宽转换。PopNet 内传递数据句柄，gem5 保管原始包。校准范围限本工程的调度与配置，原版离线 PopNet 和 Orion 功耗模型不在本次验证范围。

| 终端 | 逻辑节点 | 注入 | 接收 |
|---|---|---|---|
| 0 | CPU | 访存与 MMIO 请求 | CPU 响应 |
| 1 | GPU 主口 | GPU 访存请求 | GPU 响应 |
| 2 | GPU 从口 | GPU MMIO 响应 | GPU MMIO 请求 |
| 3 | 外设 | 外设响应 | 外设请求 |
| 4 | DRAM | 访存响应 | 访存请求 |

双向共 10 条 FIFO 流，排除 GPU 主口到本地 GPU 从口。两类消息共享物理链路，各有独立 VC。经过某个路由器的流量取决于布局和路由选择。默认 XY 下，CPU 到 DRAM 与 GPU 到 DRAM 经过同一条末跳链路。YX 下两者从不同的方向进入 DRAM 路由器，仍共享出口。

## 可扫描参数

以 [soc_arch.yaml](../configs/soc_arch.yaml) 的 `noc` 段为准。下表的尺寸顺序是列×行。[生成器](../scripts/gen_soc_config.py) 拒绝不支持的组合。

| 字段 | 范围与含义 |
|---|---|
| topology、cols、rows | `mesh` 为 2×N 或 N×2，N 取 2 至 4。四个节点放在四角。`line` 为 N×1，N 取 4 至 8，放在 0、1、N−2 和 N−1。只扩展物理路由器数量 |
| routing | `xy_dor` 或 `yx_dor`。线形网络只有一个维度，二者等效 |
| router_payload_bits | 64、128、256、396、512。含 AXI 元数据的 396 位终端 flit 分别占 7、4、2、1、1 个物理 flit。窄链路额外使用一级入口保持寄存器 |
| link_flits_per_cycle | 每条有向链路固定 1。带宽随位宽变化，暂不能独立扫描链路频率或多发射。512 位模式多出的位补零 |
| virtual_channels | 每链路共 2、4、6、8 个，平均分给 2 个虚拟网络 |
| router_fifo_depth | 每 VC 的物理 flit 槽数，正整数。端点 AXI 队列另计 |
| combine_rcva | `auto` 只在共 2 个 VC 时合并路由计算与 VC 分配。设为 `false` 可以在不同 VC 数下固定流水线 |

4 VC 开启合并 RC/VA 时，测试曾观察到同一流的包顺序颠倒。当前配置检查阻止每个 VN 多 VC 时强制合并。SA 与交换传输始终合并。固定的 `router_pipe_latency=2` 表示合并模式的基础流水级数，拆分 RC/VA 时每个中间路由器再加一级。四个逻辑地址用于封包与 MMIO，即使物理规模改变也保持不变。角落端点使用维序路由时，Constellation 会裁去不可达的内部链路。扩展后的 Mesh 不能代表所有路由器都有注入流量的满配 Mesh。

## 校准验收与重现

在工程根目录执行 `source scripts/env.sh`。用 `make noc-check` 校验当前点，`make noc-sweep` 验证当前点和另外 19 个点。扫描的额外 RTL 放在 `out/noc/`，不会改写主设计点。详见 [驱动脚本](../scripts/check_noc.py)、[Verilator 对照程序](../benchmarks/noc/paired/check.cpp) 与 [逐点结果](../results/noc_calibration/network.md)。

两端独立接收同一批带时间戳的请求，分别遵守各自的 ready。每点用 18 条轨迹覆盖各方向空载、单源流、双源热点、长突发、混合双向流量、出口阻塞以及三个固定随机种子。逐个检查被接受的注入与交付周期、同流顺序、目的地、排空和入口阻塞总量。RTL 还检查全部 396 位数据、源端口和首尾标志。测试点上的周期一致性不能证明任意流量下形式等价。

当前默认配置下，CPU 到 DRAM 的空载延迟为 6 周期，GPU 到 DRAM 为 4 周期。把链路载荷改成 128 位后 CPU 到 DRAM 增至 10 周期。保持分离 RC/VA 与深度 8，2 VC 和 4 VC 的双源热点最后交付分别在第 1024 和 516 周期，均从第 0 周期计。两端都复现了这些变化。

## 整机结果的解释

[整机报告](../results/noc_calibration/comparison_report.md) 使用固件计数，误差为 (CModel − RTL) / RTL。用 `make compare` 可重建并运行。MMIO 的 4 组计数仍按逻辑节点排列，GPU 两个端口合计。flit 只计终端注入握手，包只计首 flit，阻塞计所有注入端口的 valid 且未 ready 周期之和，可能超过实际墙钟周期。物理链路分片和多跳转发不增加终端计数。

默认 2×2 XY 配置下，两端运行相同固件，三个用例均通过数据检查，错误计数均为零。另一个 [4×2 YX、128 位、4 VC 设计点](../results/noc_calibration/smoke_4x2/cmodel.json) 通过三项整机 CModel 测试。该点的 RTL 验证范围为独立 NoC。

| 测量窗口 | CModel 周期 | RTL 周期 | 相对误差 |
|---|---:|---:|---:|
| DRAM 指针追逐 | 41,428 | 42,548 | −2.63% |
| VecAdd GPU | 9,057 | 9,136 | −0.86% |
| SAXPY GPU 单跑 | 11,107 | 11,268 | −1.43% |
| SAXPY GPU 与 CPU 并发 | 18,647 | 13,390 | +39.26% |
| 并发 CPU Stream | 61,417 | 58,072 | +5.76% |
| 并发阶段总计 | 63,364 | 61,922 | +2.33% |

以同一份固件和 RTL 为基准，调整网络接口前的[对照实验](../results/noc_calibration/before_ni/comparison_report.md)中，并发 GPU 周期误差为 +74.38%，CPU Stream 为 +4.98%。调整后 GPU 偏差缩小，CPU 偏差略增。并发阶段中 CPU 用时更长，单看总周期会低估 GPU 的偏差。CModel 记录到 10,163 次 DRAM 读，RTL 为 9,363 次，写请求均为 1,024 次。要定位剩余偏差，需要按发起端和时间窗口区分流量，并对照 DRAM 与接口队列的等待时间。

三个用例从固件计时起点到结束的总周期误差依次为 −9.27%、−29.45%、−16.15%，还包含初始化、软件缓存维护和验证开销。当前可用独立网络测试比较受控流量下的时延和吞吐。涉及 CPU 与 GPU 并发性能的设计点仍应在整机 RTL 复核。

### 端点建模与固件变更

- [SimX 到网络的接口](../cmodel/gem5_ext/vortex_simx/vortex_simx_device.cc) 参照 [VX_mem_data_adapter](../third_party/vortex/hw/rtl/libs/VX_mem_data_adapter.sv) 将 64 B 请求拆成两笔 32 B 事务，包含 WSTRB 全零的半行。读取按偏移重组，写入沿用字节掩码。保留了[修改前的整机数据](../results/noc_calibration/before_dma_split)。
- [gem5 网络接口](../cmodel/gem5_ext/soc_noc/soc_popnet.cc) 参照 [主接口](../rtl/noc/soc_axi_ni_mst.sv) 分设 CPU 与 GPU 两个入口，CPU 访存和 MMIO 共用入口，分别限制为 64 和 32 笔在途事务。每个入口按 AR、AW、W 各 8、8、16 个槽计容量，读写按包轮转。模型要求一次写请求能完整放入 W 队列。
- DRAM 出口参照 [从接口](../rtl/noc/soc_axi_ni_slv.sv) 将读数据 R 和写确认 B 分队列，按完整包轮转。读、写各最多 64 笔，最后一个响应 flit 被网络接收时释放槽位。对于 SimpleMemory 消耗后无需 gem5 响应的脏行写回，按配置的 DRAM 延迟补发 B，送回源端口后释放在途名额。
- gem5 仍按包建模 AXI 端点。CPU 访存和 MMIO 按到达顺序入队，未逐拍模拟各 AXI 通道握手。SimpleMemory、CPU 预取和驱逐产生的流量以及访存发起时序都可能改变并发结果。
- [裸机运行库](../sw/include/soc_runtime.h) 在 GPU 启动前和完成后对 `0x82000000..0x82003fff` 逐条 64 B 缓存行执行 `cbo.flush`，前后用 fence 排序。范围覆盖参数页和三个 4 KiB 缓冲区。更大工作集需扩展或按实际缓冲区执行维护。该开销计入整机周期，GPU 测量窗口不含这两次维护。
- [香山 RTL](../third_party/XiangShan/build/XSTop.dts) 已声明 Zicbom。为让两端执行同一份固件，在 [XS-GEM5 译码器](../third_party/XS-GEM5/src/arch/riscv/isa/decoder.isa) 中新增 `cbo.flush`，通过原生 CleanInvalidReq 请求清理并失效到一致性点，严格排序以避开写合并。[补丁](../cmodel/gem5_ext/cbo_flush.patch) 也为分片 L2 增加了接收前的容量检查和队满重试，保证连续交叉开关的同一次请求在各级只预留一次。补丁已应用。此次只测试了裸机 M 模式下的该指令，未验证完整 Zicbom。
- 原先通过访问冲突地址驱逐 CPU 缓存，遇到过 CPU 脏行迟到回写覆盖 GPU 结果，见地址 0x82003440 的[初始记录](../results/noc_calibration/eviction/before.log)和[调整驱逐顺序之后的记录](../results/noc_calibration/eviction/after.log)。两份记录均在拆分 DMA 之前采集。按组驱逐仍在[并发 RTL 测试](../results/noc_calibration/single_pass/03_hetero_concurrent_rtl_uart.log)中出现 16 个错误，该轮数据只供排查。新旧基线的缓存维护开销和网络流量不同，不能把整机周期变化全部归因于 NoC。

完整对比后在工程根目录运行 `sha256sum -c results/noc_calibration/sha256.txt` 可核对关键源文件、固件和模拟器。上次运行时的配置保存为 [soc_arch.yaml](../results/noc_calibration/soc_arch.yaml)。


## 上游与构建

- [Constellation](https://github.com/ucb-bar/constellation/tree/c1b42cd0c7c7d6e4fc1ed9bf1f86fbd3b31ac510) 使用 [BSD 3-Clause](../third_party/constellation/LICENSE)。[构建脚本](../scripts/build_constellation.py) 复用香山 Rocket-Chip 和 Chisel 类路径，在构建目录适配时钟交叉类型的包名，独立生成 FIRRTL，补齐顶层 ID 和复位类型，最后用 firtool 导出带模块名前缀的 SystemVerilog。
- [popnet_chiplet](https://github.com/baikeina/popnet_chiplet/tree/b81012b35a704be9e3a0e6a2e1e7b74a2c8a1c88) 的[嵌入补丁](../cmodel/popnet/embedded.patch) 已应用。若换用相同提交的干净副本，可在根目录运行 `git -C third_party/popnet_chiplet apply ../../cmodel/popnet/embedded.patch`。XS-GEM5 的 `src/mem/soc_noc` 指向本工程扩展，`src/mem/SConscript` 注册 SocPopNet。
- [PopNet 许可证](../third_party/popnet_chiplet/LICENSE) 仅允许内部非商业研究使用，分发源码、修改版和相关文档需 Princeton University 事先同意。使用时请引用 L. Shang, L.-S. Peh, N. K. Jha, “Dynamic Voltage Scaling with Links for Power Optimization of Interconnection Networks,” HPCA 2003, pp. 79–90.
