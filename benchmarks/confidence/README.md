# 冻结模型的跨架构配对实验

[实验方案和停止条件](PLAN.md)　[抽样清单](../../results/confidence/draw.csv)　[固件摘要](../../results/confidence/firmware.json)

在工程根目录执行下列命令。需要已有工程的 XS-GEM5、XiangShan 默认 RTL 和 Scala classpath、Vortex 依赖、Verilator、RISC-V 工具链、Qwen3-8B 本地分片与 `results/qwen36/input.f32`。构建和仿真会持续数小时，磁盘建议预留至少 220 GiB。机器较小时先调低并行度。

```bash
bash benchmarks/confidence/execute.sh
# 在另一个终端查看进度
python3 benchmarks/confidence/status.py
```

- `BUILD_PARALLEL` 控制同时处理的架构数，默认 12。`COMPILE_PARALLEL` 控制同时编译 C++ 的架构数，默认 6。`BUILD_JOBS` 为每个架构的 make 并行数，默认 12。`SIM_JOBS` 为两端合计同时运行的进程数，默认 48。批处理降低调度优先级，Verilator 生成单线程执行模型。未修改硬件的并行度。
- `design.py` 固定抽样。编号 c、g、r 分别索引 CPU 组合、GPU 组合和层内抽样序号（从 0 开始）。`draw.csv` 中前 32、48、64 行为三次累积样本，未运行的预抽样点不进入统计。
- `firmware.py` 用独立参考实现生成预期值，在两端加载完全相同的裸机二进制。GPU 的 `fma` 是用例名，当前编译器将一次乘法移到循环外，循环执行浮点加法链。四个并发用例在发起 GPU 后执行 CPU 侧访存，随后轮询，重叠程度由架构和负载决定。Qwen 取指定层权重的前 2、3、4、4 行和对应层的一条激活向量，逐行检查输出。
- `build.py` 为每个配置单独生成 RTL 和 CModel 参数，记录依赖和二进制摘要。同 CPU 组合可复用与 Scala 参数完全一致的香山实现。同 GPU 组合可复用 SimX 动态库。`run.py` 在每个 READY 出现后校验配置、编译产物、内存映射及 gem5 有效参数，逐项保存结果。运行上限每项 200 万模拟周期。不要在同一目录同时启动两份批处理。
- `out/confidence/` 存放固件、各点构建目录和日志。`results/confidence/c*g*r*/` 存放架构配置、两端摘要、逐用例 JSON 和本地详细日志。失败时查看 `out/confidence/build.log`、各点 `build.log`、`out/confidence/runs.log` 和对应模拟器日志。修复技术问题后用原命令续跑，签名相同且通过的任务复用，禁止跳过失败点。变更模型、源代码、编译环境或工作负载时使用新的实验目录和结果目录，保留本次数据。
- `report.py` 对完整配对矩阵做一致性检查和推断。`publish.py` 只依赖 Python 标准库和统计结果，输出可离线使用的交互矩阵及 Markdown。主统计按架构分层，未按运行时间、指令数或应用贡献加权。设备计数涵盖不同的执行阶段，不能相加。

保留完整构建和结果时，可单独复核第一个检查点。后两次检查对应 3 和 4 轮。

```bash
source scripts/env.sh
python3 benchmarks/confidence/report.py --rounds 2
python3 benchmarks/confidence/publish.py 32
```

[统计文件目录](../../results/confidence/) 中 `lookN` 表示完成 N 个架构后的累积结果。以最后达到的检查点为准。`pairs.csv` 提供所有原始周期和相对偏差，`summary.csv` 分组统计，`exclude.csv` 记录逐次剔除一个家族的敏感性，`rank.csv` 比较筛选损失，`estimate.json` 给出估计和停止判定。

可选的独立数值校验使用带 NumPy 与 SciPy 的系统 Python，直接从逐项 JSON 重算偏差、分层方差、t 分位数和排名损失。以第一个检查点为例，另开未加载工程工具链的终端执行 `python3 benchmarks/confidence/audit.py 32`。

需要复查异常点时，可将主结果原样保留，在独立目录复跑。下列命令与本轮补充验证一致。复跑不增加统计样本量。

```bash
source scripts/env.sh
python3 benchmarks/confidence/replay.py c2g3r1/conv c1g0r0/conv c0g0r0/store c3g3r0/branch
```
