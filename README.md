# UniSoC

**A Unified Multi-Fidelity SoC Simulation Platform**

UniSoC 从[同一份架构配置](configs/soc_arch.yaml)生成香山与 Vortex 异构 SoC 的 CModel 参数和 RTL。两端执行相同的 RV64 固件和 Vortex 内核，支持用 CModel 初筛架构、用整机 RTL 复选。默认配置为单核香山 Kunminghu V3、双核 Vortex、1 GHz、非一致性共享 DDR4。CPU 与 GPU 共用一个内存控制器，CPU 的 L3 仍归 CPU 使用。

[![UniSoC 双端架构图，左侧为 CModel，右侧为可综合 RTL，两端由 soc_arch.yaml 统一配置](docs/figures/unisoc-arch.svg)](docs/figures/unisoc-arch.svg)

图中右侧为综合配置，GPU 使用 STD FPU。下文的周期对比使用 DPI 浮点仿真模型。

[实验报告](results/confidence/look32/report.md) · [逐项周期](results/confidence/look32/pairs.csv) · [DSE 排名](results/confidence/look32/rank.csv) · [架构参数](docs/phase3.md) · [整机综合](results/synthesis/README.md)

## 对齐误差与 DSE 选型

冻结 CModel 校准参数，按 CPU、GPU 配置分层随机抽取 **32 个架构**，同时改变 NoC 和 DDR 参数。每个架构运行 **24 项固定测试**，覆盖 CPU、GPU、并发访存和 Qwen3-8B 局部投影。两端的 768 组配对全部通过功能校验。

**以整机 RTL 为基准，目标阶段周期 MAPE 为 4.52%。** 每项测试用 CModel 选出前 5 个架构，再在其中选取 RTL 周期最少的架构。相对这 32 个架构中的 RTL 最优点，平均周期损失为 **0.78%**。

| 指标 | 本轮实测 |
|---|---:|
| 绝对百分比误差中位数 / P95 | 1.70% / 18.93% |
| 架构排序正确率（RTL 周期差超过较快者的 2%） | 92.03% |
| Top 5 复选命中 RTL 最优 | 19/24 |
| Top 5 复选周期损失 ≤ 2% | 23/24 |
| Top 5 复选最大周期损失 | 14.14%（GPU 卷积） |

上述结果仅适用于本轮单核 CPU 架构样本和固定测试集。Qwen3-8B 只测了 4 个局部投影，其余 20 项的 MAPE 为 5.37%。[抽样方案](benchmarks/confidence/PLAN.md)中的 9,184 个候选架构仅用于本次实验。完整配置范围见[设计空间说明](docs/pdf_space.md)。

### 复核与复跑

在仓库根目录用装有 NumPy 和 SciPy 的 Python 复核已提交的配对记录和排名。此步骤无需仿真工具链或模型权重。下载后可用浏览器打开[交互误差矩阵](results/confidence/look32/matrix.html)。

```bash
python3 benchmarks/confidence/audit.py 32
```

完整仿真需要本地依赖、Qwen3-8B 权重及充足的计算资源。首次在**独立的新工作副本**复跑时，先把随仓库提供的结果移到备份目录，避免断点续跑逻辑将归档判为已完成。后续续跑只执行最后一行。并行度、日志和复跑方法见[实验说明](benchmarks/confidence/README.md)。

```bash
mkdir -p out
mv -T -n results/confidence out/archived-confidence
bash benchmarks/confidence/execute.sh
```

## 平台组成

| 组件 | CModel | RTL |
|---|---|---|
| CPU | XS-GEM5，Kunminghu V3 参数 | XiangShan DefaultConfig |
| GPU | Vortex SimX，经 64 B 到 32 B 的宽度转换 | Vortex_axi，256 位 AXI |
| NoC | [SocPopNet](cmodel/gem5_ext/soc_noc/soc_popnet.cc) 与 [PopNet 适配层](cmodel/popnet/adapter.cc) | [Constellation 生成器](rtl/constellation/SocFabric.scala) 与 [AXI 接口](rtl/noc/soc_constellation.sv) |
| 共享 DRAM | Ramulator 2 + LiteDRAM 调度模型，可切换到 Verilated LiteDRAM | LiteDRAM，单通道 DDR4 x64，512 MiB 可见 |
| 外设 | SocPeriphDevice、SocPopNet 计数器 | soc_periph_hub |

当前 GPU 卸载测试在启动和完成计时前显式排空 MMIO。请给 CModel 和 RTL 使用同一份新固件。参见[接口验证结果](results/interface/report.md)、[复跑方法](benchmarks/interface/README.md)和[NoC 与 DDR 分别替换为 RTL 的对照实验](results/noc_attribution/README.md)。窄链路的 DDR 出口共用槽可通过 `SOC_DDR_EGRESS=shared` 在重新编译的 PopNet 上试验，默认保留 `legacy`。

[Phase 2 并发校准](docs/phase2.md)与[分项实测](results/phase2/report.md)保留了旧固件结果。该阶段默认配置 01 至 08 的固件全程平均绝对百分比误差为 0.61%。[跨架构与跨负载验证](results/generalization/report.md)单独统计各目标阶段。不同固件与计时口径的误差应分开报告。

[网络接入、校准方法与参数边界](docs/noc_calibration.md) · [逐 flit 校验](results/noc_calibration/network.md) · [内存架构和限制](docs/memory_calibration.md) · [独立内存扫描](results/memory_calibration/sweep/memory.md) · [Phase 1 三端整机实测](results/memory_calibration/comparison_report.md) · [Phase 1 数据](results/memory_calibration/comparison_summary.json) · [CPU 校准记录](docs/cpu_calibration.md)

## Phase 3　生成独立架构设计点

[统一生成与验证说明](docs/phase3.md) · [组内 PDF 设计空间与 12 个预设](docs/pdf_space.md) · [新增验证记录](results/phase3/pdf.md) · [原始测试记录](results/phase3/report.md)

```bash
make phase3-check
make point ARGS="--preset qwen3.q --plan"
make point ARGS="--out out/points/example --set cpu.rob_size=192 --set vortex.num_cores=1 --set noc.routing=yx_dor --set memory.ddr4.cmd_depth=4 --build fast --run 02"
make point ARGS="--out out/points/example --build rtl"
make point ARGS="--out out/points/example --verify both --run 02"
```

## 获取源代码与依赖

```bash
git clone https://github.com/cloudysun1/UniSoC.git
cd UniSoC
bash scripts/setup_dependencies.sh
```

上游香山、XS-GEM5、Vortex、Constellation、LiteDRAM、LiteX 和 Migen 通过 Git 子模块锁定版本。该脚本也会应用 XS-GEM5 的 UniSoC 完整改动补丁，并连接两个自研 SimObject 目录。已有校准版本不必重复应用补丁。

PopNet 的许可证限制再分发。请依法取得并自行在 `third_party/popnet_chiplet` 放置授权的校准版（本次实验基于上游 commit `b81012b35a704be9e3a0e6a2e1e7b74a2c8a1c88` 和本地嵌入式适配修改）。上游源码、受限补丁和编译二进制均未纳入仓库，需在有授权的本地环境恢复才能复现快速模型的网络行为。

本仓库保留源码、配置、生成的 NoC/DDR 控制器 RTL、实验报告、日志、计数器和小规模 Qwen3 验证样本。工具链、编译目录、外部 benchmark、完整 Qwen3-8B 权重及历史二进制需在本地下载或重建。版本和下载来源见 [benchmarks/sources.tsv](benchmarks/sources.tsv)，实验中的快照摘要清单用于原工作区的完整性核验，精简源码仓库缺少部分摘要所引用的文件。

当前构建脚本的默认绝对根路径为 `/data/sunhaotian/SoC`。首次部署请使用该路径，或将脚本中的根路径调整为自己的实际目录。工具链初始化见 `scripts/setup_tools.sh` 及[内存校准说明](docs/memory_calibration.md)。Qwen3 小样本源自原始 BF16 权重，许可文本和所含第三方来源许可见 [licenses/](licenses/)。

## 在当前工程构建与运行

工具链在 `tools/`。首次构建若缺少香山 RTL 或 Mill 类路径缓存，先执行 `make xs_rtl`。当前工程已有这些依赖。

```bash
cd /data/sunhaotian/SoC
source scripts/env.sh
make noc-check       # 当前配置的独立 NoC 对照
make noc-sweep       # 独立网络设计点扫描
make memory          # 生成控制器，构建快速和混合内存插件
make memory-check    # 当前内存配置的独立校验
make memory-sweep    # 12 个配置，含 4 个留出配置
make memory-synth    # AXI 到 DFI 控制器的 Yosys 综合和 UltraScale+ 资源估算
make synth-check     # AXI、DFI 和 UART 硬件接口与仿真接口对照
make synth-soc       # 整机字级 RTLIL 和 Verilog，保留片上存储器
make synth-gates     # 包含 synth-soc，再并行映射为通用门和存储器
make compare         # 三端对照，写入 out/three_way
make phase2-check    # 从留存的三设计点和留出负载数据生成校准报告
```

默认整机在 Yosys 中通过层次和结构检查，13,671 个可达模块定义，未发现黑盒。综合路径使用 Vortex STD 浮点单元、DFI 接口和 UART 字节握手。上述性能实验使用仿真路径的 DPI 浮点单元，尚未验证两条路径的周期等价性。通用门级统计、硬件边界和验证范围见[整机综合记录](results/synthesis/README.md)。FPGA 布局布线与时序收敛仍待验证。

内存参数在 [configs/soc_arch.yaml](configs/soc_arch.yaml) 的 `memory.ddr4`。改动后执行 `make memory`，运行整机 RTL 前还要执行 `make rtl`。独立内存扫描只重建控制器。仿真使用 DFI 存储模型，FPGA 还需要目标板的 PHY 和跨时钟域接口。

网络参数在同一个文件的 `noc`。默认是 2×2 XY Mesh、请求与响应双 VN、总共 2 个 VC、每 VC 8 个槽、链路载荷 396 位。AXI 数据占其中 256 位。网络规模、路由、链路载荷、VC 数和缓冲深度可调。端点数量和每条有向链路每周期 1 个 flit 固定。

单独构建可使用 `make config`、`make sw`、`make simx_so`、`make popnet`、`make gem5`、`make constellation` 和 `make rtl`。只改 NoC 参数时，已有 CModel 可在 `make config` 后直接运行。整机 RTL 需要 `make rtl` 重新生成和编译。为每个设计点指定单独的输出目录，以免覆盖基线日志。

```bash
python3 scripts/run_compare.py --skip-rtl --output out/dse/point01
python3 scripts/run_compare.py --memory rtl --skip-rtl --output out/dse/point01_hybrid
python3 scripts/compare_memory.py --output out/dse/point01_all
python3 scripts/run_compare.py --workloads 03_hetero_concurrent --output out/dse/point01_pair
```

## 地址与验证范围

CPU、GPU、外设和内存的逻辑编号依次为 0、1、2、3。UART 和仿真控制在 `0x40600000`，NoC 计数器在 `0x50000000`，Vortex 控制在 `0x50010000`，DRAM 为 `0x80000000..0x9fffffff`。固件见 [sw](sw)，测试与已下载的工作负载见 [benchmarks](benchmarks)。

独立网络验证控制两端输入，整机测试包含 CPU、GPU、网络接口、缓存和内存的综合影响。旧版 `results/comparison_*` 和 CPU 校准中的整机结果保留供追溯。更换网络后计数器定义有变化，共享缓冲区改用 `cbo.flush` 交接，`results/noc_calibration/` 对应原固定延迟内存，`results/memory_calibration/` 对应 Phase 1，共享内存接入后的并发校准和设计点实测在 `results/phase2/`。

**使用限制**　PopNet 限内部非商业研究用途。未经 Princeton University 事先同意，请勿分发该软件、修改版和相关文档。请在授权的本地依赖目录查阅原始许可证。
