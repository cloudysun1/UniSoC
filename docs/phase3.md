# Phase 3　从一份配置生成同一设计点的 CModel 与 RTL

[源配置](../configs/soc_arch.yaml) · [合法取值](../scripts/arch_schema.py) · [设计点入口](../scripts/arch_point.py) · [验证记录](../results/phase3/report.md)

## 使用方法

组内 PDF 的参数表、各应用的预设、频率与存储换算、平台限制见[设计空间说明](pdf_space.md)和[新增验证记录](../results/phase3/pdf.md)。

当前工程已构建 XS-GEM5、PopNet 和香山默认 RTL，保留了 Mill 的类路径缓存。新工作区缺少这些依赖时，先按 [README](../README.md) 构建 `make xs_rtl gem5`。以下命令在工程根目录执行。单独使用 Python 脚本前先运行 `source scripts/env.sh`。

```bash
# 在默认架构上同时改变 CPU、GPU、NoC 和 DDR，不改动根目录配置
make point ARGS="--out out/points/trial --set cpu.rob_size=192 --set cpu.l2_size=1MB --set cpu.l3_size=16MB --set vortex.num_cores=1 --set noc.routing=yx_dor --set noc.router_fifo_depth=4 --set memory.ddr4.cmd_depth=4"

# 只编译 Scala 配置并检查 CPU 实际读到的参数
make point ARGS="--out out/points/trial --check-xs"

# 只构建快速路径，在 CModel 上跑 3 个固件
make point ARGS="--out out/points/trial --build fast --run 01 02 03"

# 需要高精度评估时再生成整机 RTL，随后用相同固件配对运行
make point ARGS="--out out/points/trial --build rtl"
make point ARGS="--out out/points/trial --verify both --run 02"
```

也可在第一条命令中加 `--build both --run 02` 完成配对测试。01 为访存，02 为 VecAdd，03 为 SAXPY 和 CPU Stream 并发。仅检查配置与构建产物时使用 `--verify fast`、`--verify rtl` 或 `--verify both`，无需重新仿真。

- `--config FILE` 接受完整 YAML。未提供时以工程默认配置为起点。`--set` 可重复传入不同的叶字段。重复键、未知键、类型错误及不支持的组合会被拒绝。
- 不指定 `--out` 时，按解析后配置的 SHA-256 选择 `out/points/<id>`。哈希包括名称等元数据，标识输入配置。不同配置可能产生等价硬件。
- 仅传已有的 `--out` 时，复用该点的 `configs/resolved.json`，即使全局 YAML 随后改变也不影响这个点。再次提供 `--set` 时从指定 YAML 或工程默认 YAML 重新解析。已有目录拒绝更换设计点。一个目录同一时间只运行一个构建或测试任务。
- `make config` 保留原来的工程内生成路径。修改根目录 YAML 后，按变更重新构建 `make sw simx_so memory rtl`。保留 Phase 2 实验环境时推荐走独立目录。历史 Phase 2 的专用回放脚本只服务于原来的几个固定配置。
- 默认 CPU 使用已有的上游 DefaultConfig RTL。CPU 参数变化后，[香山构建器](../scripts/arch_xs.py) 使用工作区已编译的 Scala 类生成独立的 `top.SocPointConfig` 和 `XSTop.sv`。改变上游香山源码后需先刷新 Mill 类路径与默认 RTL，并在新目录构建。设计点哈希不包含工具链与源码版本。

## 参数能改到什么程度

下表列出生成器接受的候选范围。不同参数之间仍可能存在上游硬件约束，只有实际通过编译和功能验证的组合才有实证支持。

|组件|可设置字段|固定条件和联动|
|---|---|---|
|香山|1/2/4/8/16 核，500 MHz 或 1 GHz 共享时钟，ROB 128/160/192/208/224/256，LQ 96/112/120/128，SQ 32/64，L1I、L1D、L2、L3 容量与相联度|RV64，解码、重命名、提交宽度各 8。L2 每核独有，L3 在 CPU 内共享。多核用 Classic L2，现有固件仅主核运行负载|
|Vortex|1 到 32 核，warp 和线程各 4/8，按线程组织计算寄存器容量，簇内共享 L2 可开关并调容量和路数|单簇，关闭 L3，L1D 与 L2 写穿，64 B 块和 256 位 AXI。SimX、桥接库、Verilator 共用宏|
|NoC|Mesh、Line、单向 Torus、Crossbar，规模、路由、物理位宽、VC、FIFO、RC/VA 合并|每拍一个物理 flit，链路位速率和位宽随时钟联动。终端数据位宽固定为 256 位。每个新设计点独立构建 PopNet|
|DDR4|512 MiB、1 GiB 或 2 GiB 地址窗口，控制器分频 2/4/5、队列深度、调度时间、自动预充电、bank 对齐、最大在途数|单通道，控制器频率 200/250 MHz。尚无整机 LPDDR5 路径，可用 `--plan` 生成器件配置|

地址布局、寄存器编号、端口协议等受固件和硬件接口约束。它们和固定字段在生成前进行校验。Phase 2 的预取、MMIO 与缓存维护校准策略保持不变。

## 如何核对一对结果

|相对设计点的路径|作用|
|---|---|
|`configs/design.json`|时钟、每核寄存器堆、共享 GPU L2、链路与内存理论带宽|
|`configs/resolved.json`、`configs/arch.json`、`configs/arch.mk`|完整配置、整机及各组件摘要、实际使用的 Vortex 宏与 CPU 选择|
|`out/xs/SocPointConfig.scala`、`out/xs/build/rtl/`|香山参数和非默认 CPU 的独立 RTL|
|`rtl/constellation/`、`rtl/memory/`|NoC 和 DDR 控制器及其元数据|
|`cmodel/configs/soc_arch_params.py`、`cmodel/include/soc_arch_config.hh`、`rtl/include/soc_arch_pkg.sv`、`sw/include/soc_mmap.h`|Python、C++、SystemVerilog 和固件的配置入口|
|`configs/fast.json`、`configs/rtl.json`|关键构建文件及固件摘要，用于阻止混用旧产物|
|`results/fast/`、`results/rtl/`|仿真日志、周期、固件摘要和构建摘要。CModel 同时保存 gem5 的 config.ini|
|`results/<固件名>.json`|两端一起运行后生成，要求两端功能检查通过，架构 ID 与固件摘要相同。误差按 (快速周期 / RTL 周期 − 1) × 100% 计算|

[核对脚本](../scripts/arch_check.py) 比较当前配置和重新生成的文件、SimX 编译参数、Verilator 输入记录及内存元数据。运行后还读取 gem5 的实际 CPU 宽度、队列、缓存分片与替换策略组数、时钟、网络设置、插件路径和内存签名。构建摘要覆盖关键产物，不是第三方整棵源码树的快照。

## 回归

`make phase3-check` 做轻量配置回归。`make phase3-noc` 实际生成 24 份 NoC RTL，运行 Verilator 静态检查并记录摘要，不做整机周期比较。`make phase2-check` 核验既有基线数据。Phase 3 修改了构建入口等文件，原始 Phase 2 校验清单继续保留。在本工作区用 `python3 scripts/arch_archive.py` 按原校验清单核对变更前保留的输入和原始测量文件。新设计点在独立目录中构建，运行前继续检查当前生成文件和二进制摘要。
