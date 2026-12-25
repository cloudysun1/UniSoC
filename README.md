# UniSoC

UniSoC 是一个面向架构设计空间探索（DSE）的异构 SoC 仿真平台，集成香山 RISC-V CPU、Vortex GPU、片上网络和共享 DDR4。开发者可以用 CModel 快速筛选架构，再用整机 RTL 复核候选配置的功能和执行周期。

[平台架构](#平台架构) · [依赖](#依赖) · [安装](#安装) · [使用](#使用)

## 平台架构

两端从同一份 [soc_arch.yaml](configs/soc_arch.yaml) 读取架构参数，运行相同的 RV64 固件和 Vortex 内核。默认配置为单核香山、双核 Vortex、2×2 Mesh、1 GHz SoC 时钟和 512 MiB 可见内存。

[![UniSoC 双端架构图，左侧为 CModel，右侧为可综合 RTL](docs/figures/unisoc-arch.svg)](docs/figures/unisoc-arch.svg)

| 组件 | CModel | RTL |
|---|---|---|
| CPU | XS-GEM5，昆明湖 V3 参数 | 香山 Kunminghu V3 |
| GPU | Vortex SimX | Vortex_axi，256 位 AXI |
| NoC | [PopNet 适配层](cmodel/popnet/adapter.cc) | [Constellation](rtl/constellation/SocFabric.scala) |
| 内存 | LiteDRAM 调度模型与 Ramulator 2，支持切换到 RTL 控制器 | LiteDRAM DDR4 控制器 |
| 外设 | SocPeriphDevice、NoC 计数器 | [UART、仿真控制与计数器](rtl/wrappers/soc_periph_hub.sv) |

CPU 和 GPU 共享 DDR4 控制器，GPU 不经过 CPU 的 L3。两端没有硬件缓存一致性，固件通过缓存维护指令和 MMIO 通知交接数据。图右侧展示综合配置，GPU 使用 STD FPU。整机 RTL 仿真使用 DPI 浮点模型。

## 依赖

| 用途 | 依赖 |
|---|---|
| 开发环境 | Linux x86-64（已在 Ubuntu 22.04 上验证）、Bash、Git、Make、curl、tar、bzip2 |
| 基础工具链 | Python 3.10、GCC/G++、CMake、SCons、JDK 17、Mill、Verilator 5 |
| 裸机固件 | `riscv64-unknown-elf-gcc`、`objcopy`、`objdump`，均使用同一交叉工具链前缀 |
| CModel | XS-GEM5、Vortex SimX、Ramulator 2、授权的嵌入式 PopNet |
| RTL 生成与仿真 | 香山、Vortex、Constellation、CIRCT `firtool`、LiteDRAM、LiteX、Migen |
| 可选工具 | 整机综合需要支持 `read_slang` 的 [Yosys](results/yosys-native/README.md)。离线复核实验数据需要 NumPy 和 SciPy |

子模块来源见 [.gitmodules](.gitmodules)，已验证的提交和工具版本见[实验环境记录](results/confidence/environment.txt)。基础仿真无需下载完整的 Qwen3-8B 权重。

**PopNet 使用限制**　PopNet 限内部非商业研究使用。仓库不分发其上游源码、受限补丁或二进制。运行 CModel 前，请将已获授权、包含嵌入式适配修改的版本放到 `third_party/popnet_chiplet/`。本项目使用的上游提交为 `b81012b35a704be9e3a0e6a2e1e7b74a2c8a1c88`。其他第三方许可见 [licenses/](licenses/)。

## 安装

### 1. 获取源码

当前 [Makefile](Makefile) 和部分脚本使用固定根目录 `/data/sunhaotian/SoC`。以下命令沿用该路径。部署到其他目录时，需同步修改脚本中的绝对路径。

```bash
git clone https://github.com/cloudysun1/UniSoC.git /data/sunhaotian/SoC
cd /data/sunhaotian/SoC
bash scripts/setup_dependencies.sh
```

[依赖脚本](scripts/setup_dependencies.sh) 会递归初始化 Git 子模块、应用 XS-GEM5 补丁，并链接 Vortex 和 NoC 的 SimObject 目录。PopNet 需按上节说明单独准备。

### 2. 准备工具链

```bash
bash scripts/setup_tools.sh
source scripts/env.sh
python3 -m pip install --target tools/memory-py pyserial packaging colorama
```

[工具链脚本](scripts/setup_tools.sh) 在 `tools/` 下安装基础构建环境。另需将 `firtool` 安装到 `tools/firtool/bin/firtool`，将 RISC-V 交叉工具链放入 `tools/vortex-tools/riscv64-gnu-toolchain/bin/`，或提供环境脚本可找到的等效安装。每次打开新终端后，在仓库根目录执行 `source scripts/env.sh`。

```bash
source scripts/env.sh
command -v firtool verilator riscv64-unknown-elf-{gcc,objcopy,objdump}
python3 -c "import litedram, litex, migen, yaml"
```

### 3. 构建默认平台

先配置 RV64 Vortex 并构建其第三方依赖，再生成固件、仿真器和整机 RTL。首次构建香山会生成后续设计点所需的 Scala 类路径缓存。

```bash
mkdir -p "$VORTEX_BUILD"
(cd "$VORTEX_BUILD" && ../configure --xlen=64 --tooldir="$VORTEX_TOOLS")
make -C "$VORTEX_BUILD" third_party

make phase3-check       # 检查配置生成和参数约束
make sw                 # 构建 CPU 固件和 GPU 内核
make simx_so gem5       # 构建 CModel，包括 PopNet 和内存插件
make xs_rtl             # 生成默认香山 RTL
make rtl                # 生成 NoC、DDR 控制器并构建整机 RTL 仿真器
```

只运行 CModel 时可以跳过最后两步。只运行 RTL 时可以跳过 `make simx_so gem5`。首次 RTL 构建开销较大，香山生成目标设置了 64 GiB 的 JVM 堆上限，Verilator 编译并行度可用 `make rtl JOBS=8` 调低。

## 使用

以下命令均在仓库根目录执行。建议先运行 GPU 向量加法，验证 CPU 发起任务、GPU 执行和结果回读是否正常。

### 运行整机仿真

```bash
source scripts/env.sh

# 只运行 CModel
python3 scripts/run_compare.py --workloads 02_vortex_vecadd --skip-rtl --output out/vecadd-fast

# 只运行 RTL
python3 scripts/run_compare.py --workloads 02_vortex_vecadd --skip-gem5 --output out/vecadd-rtl

# 运行两端并对比同一份固件
python3 scripts/run_compare.py --workloads 02_vortex_vecadd --output out/vecadd-pair
```

单项运行会将结果写入输出目录的 `partial_summary.json`，日志位于 `logs/`。先检查各端的 `passed`，再比较 `metrics` 中的 `total_soc_cycles`、`offload_wall_cycles` 和 `gpu_cycles`，分别对应固件全程、GPU 卸载窗口和设备执行周期。

如需单独评估内存控制器对周期的影响，可在 CModel 命令中加上 `--memory rtl`。此时 CPU、GPU 和 NoC 仍使用快速模型，内存控制器切换为 Verilator 编译的 LiteDRAM。

| 工作负载 | 测试内容 |
|---|---|
| `01_noc_mem_bench` | CPU 访问 NoC 寄存器和 DRAM |
| `02_vortex_vecadd` | CPU 启动 GPU 执行向量加法并检查结果 |
| `03_hetero_concurrent` | CPU 访存流与 GPU SAXPY 并发执行 |

### 创建和比较架构设计点

使用 `make point` 为每个架构指定独立目录。`--set` 覆盖默认配置，不改动根目录的 YAML。下例先生成配置并运行 CModel，再构建 RTL，最后在两端运行同一测试。

```bash
make point ARGS="--out out/points/example --set cpu.rob_size=192 --set vortex.num_cores=1 --set noc.routing=yx_dor --set memory.ddr4.cmd_depth=4"
make point ARGS="--out out/points/example --build fast --run 02"
make point ARGS="--out out/points/example --build rtl"
make point ARGS="--out out/points/example --verify both --run 02"
```

- `configs/resolved.json` 保存该设计点实际使用的配置。更换架构时请使用新的输出目录。
- `results/fast/` 和 `results/rtl/` 分别保存两端的结果与日志。
- `results/02_vortex_vecadd.json` 汇总配对周期和相对 RTL 的有符号误差 `error_pct`。正值表示 CModel 预测的周期更多。

以上路径相对于 `out/points/example/`。可选参数、预设和组合约束见[设计点使用说明](docs/phase3.md)与[设计空间](docs/pdf_space.md)。

### 组件测试与综合

| 命令 | 用途 |
|---|---|
| `make noc-check` / `make noc-sweep` | 对照 PopNet 与 Constellation，检查当前配置或扫描多组网络参数 |
| `make memory-check` / `make memory-sweep` | 校验当前内存配置或扫描多组控制器参数 |
| `make synth-check` | 对照 AXI、DFI、UART 的仿真与硬件接口 |
| `make synth-soc` | 生成整机字级 RTLIL 和 Verilog 网表 |
| `make synth-gates` | 生成通用门级网表，保留片上存储器 |

综合产物位于 `out/synth/system/`。FPGA 部署还需接入目标板 DDR PHY、初始化逻辑和固件加载路径，并完成布局布线与时序验证。详见[整机综合说明](results/synthesis/README.md)。

### 示例与验证记录

- [基准测试与数据来源](benchmarks/README.md) · [CPU 校准](docs/cpu_calibration.md) · [NoC 校准](docs/noc_calibration.md) · [内存模型](docs/memory_calibration.md)
- [接口对齐](results/interface/README.md) · [NoC 与 DDR 替换实验](results/noc_attribution/README.md) · [并发校准](docs/phase2.md)
- [跨架构实验脚本](benchmarks/confidence/README.md) · [配对实验报告](results/confidence/look32/report.md) · [逐项周期](results/confidence/look32/pairs.csv) · [交互误差矩阵](results/confidence/look32/matrix.html)

只需复核仓库中的 768 组配对记录和 DSE 排名时，可在装有 NumPy 和 SciPy 的 Python 环境执行 `python3 benchmarks/confidence/audit.py 32`，无需构建仿真器。

完整复跑需要本地 Qwen3-8B 权重。首次在新工作副本中运行 `benchmarks/confidence/execute.sh` 前，将随仓库提供的 `results/confidence/` 另行备份并移出原路径，避免脚本将归档结果当作已完成的任务。
