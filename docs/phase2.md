# Phase 2　CPU、GPU 并发与共享访存校准

[实测报告](../results/phase2/report.md) · [原始计数和分源统计](../results/phase2/summary.json) · [独立 CPU 回归](../results/phase2/cpu_legacy/cycles.md) · [Phase 1](memory_calibration.md)

第三轮以整机 RTL 为基准，仅调整 CModel。默认配置下，01 至 08 的固件全程平均绝对百分比误差从第二轮的 2.37% 降至 **0.61%**，最大绝对误差从 5.39% 降至 **1.74%**。先对各固件计算 (CModel / RTL − 1) × 100%，再对绝对值等权平均。不同阶段的误差可能抵消。09 至 16 单列，包含校准和诊断用例。

|默认配置指标|RTL 周期|第三轮快速模型周期|第二轮误差|第三轮误差|
|---|---:|---:|---:|---:|
|02 VecAdd 设备|24,869|24,904|+0.12%|+0.14%|
|03 单跑 SAXPY 设备|30,716|30,695|−0.45%|−0.07%|
|03 并发 SAXPY 设备|89,063|88,249|−1.86%|−0.91%|
|03 CPU Stream|321,325|317,484|−2.02%|−1.20%|
|03 并发阶段|325,166|322,160|−1.89%|−0.92%|
|03 固件全程|515,707|514,999|−1.59%|−0.14%|
|04 单跑 SAXPY 设备|30,425|30,725|−15.80%|+0.99%|
|05 单跑 SAXPY 设备|30,355|30,620|−15.47%|+0.87%|

**建议用途**　在本次验证的架构和负载范围内，用快速模型初筛明显的性能差异。对收益较小的候选、依赖启动时刻的 GPU 负载和写流量敏感的方案，保留整机 RTL 复测。下文先列第三轮实验，再说明各轮共同使用的模型和历史校准过程。

## 第三轮的计时和流量对照

[第二轮结果](../results/phase2/round2/summary.json) · [新增探针](../scripts/phase2_probes.py) · [校验代码](../scripts/phase2_probe_report.py) · [最新明细](../results/phase2/report.md)

这轮复用了相同硬件的 02 到 09 和非默认 NoC 配置的 RTL 记录。01 和 10 到 16 使用相同的整机硬件重新采集，01 至 08 的所有 RTL 固件计数器均与第二轮逐项核对。新增探针另用上一轮二进制跑了一遍，存入 `results/phase2/probes/round2/`。本轮没有修改 CPU、GPU、NoC 或内存控制器 RTL。

### 01、10、14 如何区分写入和前序等待

01 连续读 64 次外设计数器，然后计时写入 32 KiB。原固件和读写计数原样保留。新增 [14](../results/phase2/probes/14_fenced_store.c) 只在写入计时前加入 `fence iorw, iorw`，同时改用独立测试名。固件内的 `rdcycle` 取样和 NoC 接收到前一阶段全部请求之间可能相隔上千拍。

[被动探针](../rtl/sim/phase2_trace.hh) 在上升沿前采样 CSR 有效信号，按相邻事件间隔与固件写计时精确匹配，要求只有一对符合条件。按请求端口已接收的地址头统计计数器读取。01 的写计时从 16,298 到 21,665，前段最后一次读在 17,384 注入，首次写缺失分配在 17,453。14 的读在 17,332 前全部发出，写计时从 17,620 到 21,850。分别见 [01 时序](../results/phase2/rtl/01_noc_mem_bench.host.csv)和 [14 时序](../results/phase2/probes/rtl/14_fenced_store.host.csv)。

[写掩码记录](../results/phase2/rtl/01_noc_mem_bench.masks.csv) 取自当前香山 DCache MissQueue 存储路径。在 01 的 512 个写分配中，418 个覆盖整行，94 个只覆盖部分字节，后者各有一次合并。逐地址检查掩码合并后均覆盖整行，且 94 个地址与 DDR 读取完全对应。14 执行屏障后，RTL 的 512 行全部整行覆盖。屏障同时改变了缓冲区初态，不能把两个计时器之差全归为总线延迟。

[写缓冲区补丁](../cmodel/gem5_ext/sbuffer.patch) 对照 [Sbuffer.scala](../third_party/XiangShan/src/main/scala/xiangshan/mem/sbuffer/Sbuffer.scala) 采用奇偶空槽均衡、有效候选范围内的树形伪 LRU、延后一拍更新的访问记录和两拍替换窗口。原有合并、转发和重试逻辑保留。只在当前单核 SoC 路径启用，当前配置为 16 槽、双写入端口，未模拟每一条并行选路和冲突信号。`--disable-sbuffer-model` 恢复上一轮策略。[10](../sw/workloads/10_store_probe.c) 用相同循环依次写五个不重叠的冷区间，所有计时结束后逐字检查。

### 11 和 13 如何区分启动相位和执行用时

[11](../sw/workloads/11_launch_probe.c) 在同一个固件中运行四次 SAXPY，改变启动前的等待，每次均重新初始化、清理并校验 1,024 个结果。[13](../results/phase2/probes/13_timed_launch.c) 复用相同初始化、内核和 DCR 编程序列，在最后写 START 之前轮询系统时钟。目标时间由当前 DDR4 的 1,563 拍刷新间隔与 5 比 1 时钟比例构造，交替使用两个相位。若主机在等待前已经超过目标则判失败。两端独立执行固件，轮询粒度和 MMIO 回程会留下少量时间差。

校验逐次检查请求方向、地址、长度与重数。报告分别给出设备周期、首笔注入时间与读写切换次数。四次定时启动只覆盖两个目标相位，不能据此推断所有启动时刻的误差，也无法证明刷新是唯一原因。

### 12、15、16 如何估算 MMIO 服务

[12](../sw/workloads/12_mmio_probe.c) 先写 32 个 DCR，再读 32 次 STATUS，随后执行 32 次带屏障的 CTRL 写。重复一轮后取热态。原始 RTL 给出的状态读与控制写为 1,186 和 4,795 拍。[16](../results/phase2/probes/16_fenced_mmio.c) 在读后加屏障，变为 2,354 和 3,670 拍，合计只相差 43 拍。采用 16 拆分后的数据估计开销。

|校准项|RTL 周期|关闭附加开销|每次增加的 SoC 周期|
|---|---:|---:|---:|
|32 次 DCR 写|2,716|1,400|41|
|32 次带屏障 CTRL 写|3,670|1,621|64|
|32 次状态读|2,354|1,850|16|
|性能计数器多读 32 次|2,249|1,764|15|

[15](../sw/workloads/15_snapshot_probe.c) 使用 64 次和 32 次读的差值，抵消固定边界成本。各项均把 RTL 与关闭服务的模型之差除以 32 后取整。[GPU 设备](../cmodel/gem5_ext/vortex_simx/vortex_simx_device.cc) 和 [性能计数器路径](../cmodel/gem5_ext/soc_noc/soc_popnet.cc) 在请求生效后推迟完成响应。CTRL 的估计包含带屏障写入的平均主机开销，普通控制写也使用相同的估计。设备读统一参考 STATUS。没有将这些数值加到 GPU 设备计数器。用 `--disable-mmio-service` 关闭对照。调整主机、时钟、总线或寄存器路径后需要重新测量。

### 预取训练与维护成本

[训练队列补丁](../cmodel/gem5_ext/train_filter.patch) 参照 [TrainFilter](../third_party/XiangShan/src/main/scala/xiangshan/mem/prefetch/L1PrefetchComponent.scala)，在四项训练队列入队之前过滤带指令元数据但没有标量首次发射标志的读，避免重放占用槽位。用 `--stream-training tags` 保留上轮的入队方式，`filtered` 为本轮默认。当前复合预取器共用队列，其他预取算法也可能受影响，向量访存尚未用这组探针验证。

训练改变了 09 重读后的缓存状态。本轮仍以 09 的 RTL 为基准，清理干净行的关闭组时间由 9,295 变为 7,991，增量估计由 50 改为 55 拍。其余两项不变。09、15、16 是校准样本，01 至 08 是既有回归负载，不能把它们称为未见过的新应用。

## 以整机 RTL 为基准

全程保持香山、Vortex、网络接口和 LiteDRAM 硬件实现不变。默认使用 Phase 1 的 2×2 XY Mesh、2 个 VC、每 VC 8 个槽、396 位载荷及 200 MHz 控制器。没有按负载调整访存延迟或乘周期系数。三个设计点只改变路由顺序或 FIFO 深度。快速模型和混合模型共用处理器和网络模型，混合模型把内存控制器换成 Verilated LiteDRAM。三点各三组和默认点新增十三组共 22 组配对的固件指标和分源汇总都相同，不能据此推断任意输入下控制器必然逐拍等价。

|改动|硬件依据与 CModel 边界|
|---|---|
|[Vortex 桥](../cmodel/gem5_ext/vortex_simx/soc_simx_bridge.cpp)|按 [VX_mem_to_axi](../third_party/vortex/hw/rtl/libs/VX_mem_to_axi.sv) 和 [Vortex_axi](../third_party/vortex/hw/rtl/Vortex_axi.sv) 将 64 B 请求分成两拍 32 B。轮询端口，每拍最多提交一次，处理反压重试、读数据组装、掩码和同址读等待写确认。按本配置建模每端口 16 个读标签及单 bank 8 个写跟踪槽。保留 SimX 执行抽象，未逐拍复制独立 AW 和 W 通道。|
|[网络出口](../cmodel/popnet/adapter.cc) 与 [DDR 接口](../cmodel/gem5_ext/soc_noc/soc_popnet.cc)|原模型在网络出口和 AXI 适配器各缓存一次。全宽 DDR 路径让两者共用一个出口槽，按 [RTL 时钟桥](../rtl/memory/soc_ddr4_sim.sv) 在握手前采样读、写响应槽占用。本项验证仅覆盖全宽链路。|
|[流预取](../cmodel/gem5_ext/xs_stream.patch)|对照 [L1StreamPrefetcher](../third_party/XiangShan/src/main/scala/xiangshan/mem/prefetch/L1StreamPrefetcher.scala)，用更新后的块计数判断是否达到 12，重复训练同一块不再生成向量，递减流向低地址展开，向量限制在目标 1 KiB 区域内。|
|[L3 接收预取](../cmodel/gem5_ext/llc_admission.patch)|参考 OpenLLC 的 Stash 接收与 MSHR 分配。已有未命中请求等待发射时，允许就绪预取利用可用槽位排队，保留原来选中的请求及需求保留槽。该近似没有复制 OpenLLC 的逐 bank 仲裁。|
|[BOP 顺序](../cmodel/configs/xs_vortex_soc.py)|采用 [PBestOffsetPrefetch](../third_party/XiangShan/XSCache/src/main/scala/coupledL2/prefetch/Prefetcher.scala) 的有符号升序训练。首轮此项使默认 CPU 误差增加 1.03 个百分点，仍按硬件保留。|

XS-GEM5 的源文件修改已在本地第三方目录生效，补丁供追溯。流预取修正也影响 CPU 独立模型，五个 CPU 程序总周期的平均绝对百分比误差保持 3.86%。L3 接收策略由整机配置设置环境变量 `XS_SOC_LLC_ADMISSION`，变量存在即启用。BOP 顺序和该开关仅在快速及混合 SoC 配置自动设置。CPU 回归文件中附带的旧整机参考使用历史固定延迟内存，不能与这里的 DDR4 数字混用。

## 第二轮校准方法

[首轮存档](../results/phase2/round1/summary.json) · [加入缓存维护开销前](../results/phase2/pre_cmo/report.md) · [第二轮结果](../results/phase2/round2/summary.json) · [内存重测](../results/phase2/memory/sweep/memory.md)

### GPU 请求时序

[接口 FIFO](../rtl/noc/soc_noc_fifo.sv) 为同步读写，当拍新写入的数据不能当拍取走。gem5 同时刻、同优先级的事件可能交替执行。[Vortex 设备](../cmodel/gem5_ext/vortex_simx/vortex_simx_device.cc) 现在固定在 NoC 采样之后提交下一拍的请求。只做这一步时，VecAdd 从 30,243 周期降到 24,848，单跑 SAXPY 从 27,695 变为 30,604。对应的 RTL 为 24,869 和 30,716。

[桥接模型](../cmodel/gem5_ext/vortex_simx/soc_simx_bridge.cpp) 使用两槽输入和寄存的 ready。请求缓冲已满时本拍不能补入，即使刚好取走队首。写跟踪槽在检查本拍读后写地址冲突和容量后再释放。读响应经过缓冲和返回交叉开关两级。依据为 [Vortex.sv](../third_party/vortex/hw/rtl/Vortex.sv)、[VX_stream_buffer](../third_party/vortex/hw/rtl/libs/VX_stream_buffer.sv)、[VX_mem_to_axi](../third_party/vortex/hw/rtl/libs/VX_mem_to_axi.sv)。此处按当前单 AXI bank、双核配置建模。

[新增负载](../scripts/phase2_gpu_check.py) 在相同工作规模下验证复制、第二输入逆序读取的加法、仅写输出。每个负载都检查全部 1,024 个结果和 GPU 地址重数。填充也需要取指和读取启动参数。设备周期、卸载窗口及全程分开统计。

### CPU 首次发射与标签未命中

[NewLoadUnit](../third_party/XiangShan/src/main/scala/xiangshan/mem/pipeline/NewLoadUnit.scala) 和 [PrefetcherWrapper](../third_party/XiangShan/src/main/scala/xiangshan/mem/prefetch/PrefetcherWrapper.scala) 依据首次发射、翻译完成和缓存标签结果训练。XS-GEM5 原有路径在数据 bank 有冲突或缓存阻塞时可能延后训练。正向访问也可能先看到下一区域，返回当前区域后产生反向流。

[修改](../cmodel/gem5_ext/first_load.patch) 利用现有首次发射标记。首次标量加载在数据 bank 冲突或缓存阻塞时可用只读探测检查标签。未命中事件进入训练队列，无需提前分配缓存行、修改 LRU 或确认加载。流预取忽略重放，保留首次未命中及首次命中流预取行的训练。共享的 XS-GEM5 训练队列按 RTL 流训练过滤器设为四项，仍近似了不同预取器各自的独立队列。单独过滤首次发射会漏掉一部分事件，见[四组对照](../scripts/phase2_training.py)。

`*.origin.csv` 记录 CPU 读的控制器接受周期、地址、命令、包来源和请求来源。分析时按每条读的周期和地址与 M 记录配对，以 [Request.py](../third_party/XS-GEM5/src/mem/Request.py) 定义的请求来源归类，缺失来源单列。该标签反映最终到达 DDR 的请求，不能归因同址合并的全部触发者。RTL 只按地址对照。

### 共享 DDR4 刷新

在加入维护开销前，YX 的快速模型与混合模型曾相差 5 个 GPU 周期。同一输入序列最早在控制器第 43,769 拍的全 bank 预充电产生差异。[LiteDRAM 仲裁器](../third_party/litedram/litedram/core/multiplexer.py) 只在 READ 和 WRITE 状态接受刷新授权。[快速模型](../cmodel/memory/fast.cc) 现在等待方向切换完成。保存了[修正前](../results/phase2/refresh/before.log)和[修正后](../results/phase2/refresh/after.log)的回放摘录。每列依次是拍号、RTL 命令和快速模型命令，P 为预充电，F 为刷新。回放摘录对应当时的固件时序。

[定向测试](../benchmarks/memory/refresh_turnaround.cc) 在两种方向、16 种提前量下将请求放在刷新前。旧模型在提前 5 拍的一组复现了问题。新模型通过 32 组定向测试，另有 12 个内存配置共 288 组测试的接收、响应、DFI 命令类型和周期全部一致。

### 第二轮缓存维护服务时间（历史）

下表记录第二轮数值。第三轮采用缺失 20、干净 55、脏 64 拍，变动依据见上文。

[独立固件 09](../sw/workloads/09_flush_probe.c) 将 16 KiB 共享窗口写脏、清理、重复清理、重读验证、清理干净行，再次重复清理。仅用 09 测量的三段周期减去关闭服务时间时的模型周期，除以 256 行后取整。

|执行前的 L1D 状态|RTL|关闭服务时间|每条额外周期|
|---|---:|---:|---:|
|缺失|13,141|7,970|20|
|干净|22,075|9,295|50|
|脏|25,188|8,741|64|

[服务模型](../cmodel/gem5_ext/cmo_service.patch) 只在一级数据缓存收到 CleanInvalidReq 时应用一次，依据本地标签状态推迟向下转发。原有写回、仲裁和重试仍由缓存和网络模拟。三项系数由 [SoC 配置](../cmodel/configs/xs_vortex_soc.py) 设置，可通过 `--disable-cmo-service` 做对照。它们包含当前实现没有细分的维护路径开销。改变缓存组织、时钟或一致性路径后应重测。09 为校准样本，不能用它的拟合误差证明精度可迁移。

## 追踪口径

[RTL 探针](../rtl/sim/phase2_trace.hh) 复用默认整机 Verilator 对象，只重新链接带采样的仿真入口。它依赖当前内部信号名和头微片布局。[CModel 探针](../cmodel/gem5_ext/soc_noc/traffic.hh) 通过 `SOC_TRAFFIC` 指定 CSV。默认 RTL 和改动前快速模型的计数器均与 Phase 1 记录一致，当前快速模型开关探针的固件计数器也一致。

- I 表示访问 DDR 的地址头在 NoC 入口被接收，M 表示 DDR 接受 AR 或 AW，D 表示最后一个读数据拍或写响应进入返回寄存器。I 到 M 包括出口等待和时钟桥，M 到 D 包括响应侧背压。D 后仍有回程网络和主设备处理。
- [配对程序](../scripts/phase2_traffic.py) 按来源和方向分别检查 FIFO 顺序、地址、拍数及 M 到 D 的 ID。RTL 还检查 I 到 M 的 ID。CModel 在 M 分配 ID。当前捕获全部配平。此算法依赖本控制器的顺序返回特性。
- GPU 窗口以每次启动对 `0x81000000` 的首个请求为起点，以最后一个 D 为终点。两次启动之间相隔超过 5,000 周期。比较每次启动的地址、读写方向、拍数及重数，允许不同的发射次序。峰值在途为周期末 I 减 D 的累计值。同期 CPU 流量和主设备、读写切换按 M 计。两种修改过的 NoC 配置仅在 CModel 侧采集逐笔记录，整机 RTL 侧对比固件计数器。
- [固件 03](../sw/workloads/03_hetero_concurrent.c) 依次单跑 SAXPY，再与 CPU 冷流并发。GPU 用时是设备周期。CPU 每隔 64 B 读 A、写 B。并发阶段从启动前到等待完成，全程还包含前后处理。固件的 DRAM 计数包含窗口内所有主设备，NoC 阻塞是各注入端口累计周期。
- CPU 全程地址统计限定在 `[0x8ff00000, 0x91000000)`。默认 A、B 分别位于 `0x90000000`、`0x90100000`，各 4,096 行。该范围未观察到 CPU 写到达 DDR。数组外读取可能来自预取或推测访问，CModel 可按 SOC_ORIGIN 中的标签分类，RTL 仅统计地址。此次流量不足以证明大工作集下缓存驱逐已对齐。

## 仍需解决的偏差

### GPU 单跑、重复启动和并发

04 将 CPU 数组缩为各 1,024 行并将 B 后移 24 KiB，05 在此基础上反向访问。两者与 03 使用同一 SAXPY 内核。04、05 单跑期间没有 CPU 请求被 DDR 接收。模型读写切换次数从 187 次变为与 RTL 相同的 435 次。但 11 自由启动的四次设备误差为 +18.82%、−8.01%、−5.95%、−5.69%，其中第二次和第四次在上轮仅为 +0.28% 和 +0.18%。第一次模型首笔请求早到 59 拍，模型切换 435 次，RTL 仅 219 次。11 全程误差只有 −0.44%。

13 定时启动时，首笔请求相差至多 44 拍，两端每次均切换 435 次，四次误差在 −0.05% 到 +0.08% 之间。上一轮模型在相同控制条件下也都在 0.11% 以内。启动时刻以及随后的请求次序会影响结果，尚需追踪 SimX 双端口发射、宽度转换和返回次序才能确定机制。

04、05 并发 GPU 误差为 −5.86%、−3.88%，CPU 为 −2.41%、−3.91%。并发阶段误差从 −1.46%、−6.11% 变为 −2.91%、−4.35%，其中 04 退化。06、07、08 的设备误差分别为 +0.05%、−0.70%、+0.06%。

### CPU 写入和预取

- 01 的 32 KiB 顺序写为 RTL 5,367 拍、模型 4,211 拍（−21.54%）。前段 64 次 MMIO 读中有 15 次在写入计时开始后才注入。写入目标地址范围内的读请求由模型原有的 0 笔变为 75 笔，RTL 为 94 笔。14 加屏障后为 4,230 和 4,266 拍（+0.85%），但 RTL 未读该范围，模型读了 84 笔。01 指针追逐仍偏慢 10.31%。
- 10 的 4、8、16、32、64 KiB 顺序写误差依次为 −3.36%、−8.48%、+0.59%、−12.42%、−15.24%。逐行检查 1,984 个 RTL 分配，部分覆盖行数分别为 0、8、16、24、72。64 KiB 地址范围中 RTL 全程有 136 笔读，包含部分覆盖行以外的地址，不能用读请求总量推算写合并次数。
- 03 并发窗口的 DDR 读请求为 RTL 9,333 笔、模型 9,504 笔，差额由 221 笔缩至 171 笔。但全程 CPU 数组外不同读地址从上轮 1,402 个增至 1,445 个，RTL 为 1,129 个。A 之前分别有 235 和 49 个。模型数组外请求中 1,327 笔带流预取标签、118 笔带 BOP 标签。同一本轮二进制使用旧入队方式时为 1,508 个地址，过滤后减少 63 个。该对照只隔离入队策略的影响。

### MMIO 边界

12 热态 STATUS 与 CTRL 各自误差为 +98.48%、−23.48%，两段合计为 RTL 5,981 拍、模型 6,023 拍（+0.70%）。16 带屏障时两项分别为 +0.34%、−0.03%。分段差异与主机等待能否跨过计时边界有关。16 参与服务时间估算，不能独立证明普通无屏障访问的精度。

### DSE 覆盖范围

03 从 XY 改为 YX 后，RTL 并发 GPU、CPU、并发阶段和全程分别增加 69.65%、18.56%、18.37%、11.78%，模型为 74.16%、13.18%、12.84%、7.83%。在 YX 配置下，四项周期相对对应 RTL 的误差分别为 +1.72%、−5.68%、−5.55%、−3.67%。XY 将 FIFO 从 8 改到 2，两端四项均不变。三对配置乘四项指标，共八次同向、四次共同并列。只有一次独立的非零配置变化，无法外推到其他规模、带宽、缓存、时钟或工作集。

## 复现和校验

在当前工作区，已有基线可直接运行 `make phase2-check`。它从日志和 CSV 重建报告，检查完成状态、配置、探针、请求匹配和两种内存模式。通过代表数据一致，性能误差和排序差异单独列出。完整重跑使用下列顺序。

```bash
source scripts/env.sh
make sw simx_so gem5 rtl
make -C sw/cpu_bench all calibration
make phase2-rtl
make phase2-noc
make phase2-memory
make phase2-models
SOC_MEMORY=legacy python3 scripts/check_cpu_calibration.py --rerun --output results/phase2/cpu_legacy
make phase2-check
```

`phase2-rtl` 重建探针、04 至 16 和两个独立 NoC 设计点。独立网络测试在三种配置下各运行 18 组普通流量和 18 组慢出口流量，后者使用五拍接收节奏及周期性长阻塞。它验证相同输入下的网络行为。整机上游会改变输入时间序列。

`phase2-memory` 重跑 12 个配置的内存回归。`phase2-check` 校验留存的 288 组控制器结果，并重新编译执行 32 组刷新定向测试。

历史 `before`、`tracker`、`stream`、`ni`、`llc`、`round1`、`round2`、`probes/round2`、`pre_cmo`、`gpu_validation/previous` 为分步实验留档，重跑只更新当前模型和 RTL。归档时使用 `make phase2-snapshot`，随后在工程根目录执行 `sha256sum --quiet -c results/phase2/sha256.txt`。改动源码或二进制后，原摘要只对应原实验。
