# 组内设计空间验证记录

[配置预设](../../configs/pdf_space.json) · [机器可读记录](pdf.json) · [核验脚本](../../scripts/pdf_check.py)

## 整机 CModel

以下是工作区 `out/phase3/pdf-*` 的实测固件周期。空白表示该项未运行。每个结果都检查了固件退出状态、错误计数、配置摘要，以及运行时的 CPU 核数、队列、各级 Cache、NoC、内存库和时钟。每组的硬件不同，500 MHz 的周期与 1 GHz 的周期对应的时间不同。

|目录后缀|香山|Vortex 核数与共享 L2|网络|DDR4 窗口|01 访存|02 VecAdd|03 并发|
|---|---|---|---|---|---:|---:|---:|
|default|单核 1 GHz|2，关闭|Mesh|512 MiB|155215|91515|514999|
|dual|2 核 1 GHz|18，1 MiB 8 路|Mesh 2048 位|512 MiB|144100|85341|504179|
|alt|4 核 500 MHz|14，3 MiB 12 路|Torus|1 GiB||68499||
|dino-ddr4|8 核 1 GHz|23，384 KiB 12 路|Mesh 3 VC|2 GiB||84080||
|16|16 核 1 GHz|2，关闭，寄存器每核 16 KiB|Crossbar|512 MiB||89129||

默认点 41 项固件指标与 Phase 2 一致。新多核点均通过香山 Scala 参数检查。双核点 L1I/L1D 均为 64 KiB 8 路，每核 L2 为 512 KiB 4 路，共享 L3 为 2 MiB 8 路。双核的真实香山 RTL 已在 `out/phase3/pdf-dual/out/xs/build/rtl/XSTop.sv` 生成。生成的设备树包含两个 hart，每核指令和数据缓存均为 128 组。双核整机通过 Verilator 静态检查，覆盖 2,337 个模块，日志见 `out/phase3/pdf-dual/lint.log`。没有对这些新点执行整机 RTL 固件仿真，表中周期不能用于推断 CModel 误差或多核吞吐。

### 复现整机静态检查

```bash
source scripts/env.sh
d="$PWD/out/phase3/pdf-dual"
python3 scripts/arch_xs.py --point "$d"
python3 scripts/build_constellation.py --point "$d"
python3 scripts/build_litedram.py --point "$d"
mkdir -p "$d/rtl/sim"
make -C "$d/rtl/sim" -f "$PWD/rtl/sim/Makefile" ARCH_DIR="$d" lint
```

## 分项对照

- 两个 3 VC 的 Mesh 点采用 2048 位和 4096 位，三个 Torus 点采用 3×2、2×4、4×2，另有一个单路由器 Crossbar。每点 18 条相同流量轨迹，合计 74,160 个 flit，PopNet 与 Verilator Constellation 注入和交付周期差异均为 0，阻塞计数也相同。见 `out/phase3/pdf-{mesh,wide,torus,2x4,4x2,crossbar}/check.csv`。
- 1 GiB 和 2 GiB 各对照一次 DDR4 快速模型与独立 Verilator 控制器。在窗口首尾写入不同的 32 B 数据，再分别读回，四次结果全部正确。命令为 `make -C cmodel/memory D="$d/rtl/memory" OBJ="$d/out/memory/base" address-check`，其中 `d` 为 alt 或 dino-ddr4 点的绝对路径。
- 12 个表 6-3 预设均生成了独立计划。9 个可映射到 Ramulator 的 LPDDR5 器件，覆盖 512 MiB、1 GiB、2 GiB，均为 12.8 GB/s，器件级探针通过。3 个 Qwen3 目标保留未映射原因。原始预设均不可直接做 LPDDR5 整机仿真。

## 核验方式

在工程根目录执行以下命令。最后两项依赖本工作区保留的构建与采集结果。

```bash
source scripts/env.sh
make phase3-check
make phase2-check
python3 scripts/pdf_check.py
```

`make phase2-check` 按原摘要清单核对 755 个历史文件，修改过的输入使用保留的源文件。当前构建仍通过 `make point ... --verify` 验证。历史根目录的整机二进制早于本轮更新后的 DDR 头文件，直接复用旧二进制会触发新鲜度检查。建议使用独立设计点，以免改写历史产物。
