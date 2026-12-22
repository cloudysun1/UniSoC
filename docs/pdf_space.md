# Phase 3　组内设计空间与可运行配置

依据 `/data/sunhaotian/DSE/refs/组内/DSE_tool_772-1127(1).pdf` 表 2-1、表 4-1 和表 6-3，包含 CPU、GPU、NoC 与 DRAM。排除 NPU。软件映射、worker、Attention heads、分块、融合和工作区大小不改变硬件生成。表中 128 MiB pool 单独保存在参考数据中。

[候选集合和 12 个预设](../configs/pdf_space.json) · [参数换算](../scripts/arch_space.py) · [平台约束](../scripts/arch_schema.py) · [实测记录](../results/phase3/pdf.json)

## 用法

`soc_arch.yaml` 仍是默认硬件配置。表 2-1 只对 CPU 核数给出固定集合，其他正值维度在 `pdf_space.json` 的 `axes` 中给出便于搜索的采样值。各列存在联动，不能直接取笛卡尔积。每个候选可用 `make point` 的 `--plan` 检查，也可在 Python 中调用 `gen_soc_config.candidate(path, overrides)`，依次获取输入、转换后的配置、限制列表和可选的 Ramulator 器件参数。仅当限制列表为空时才可以提交构建。类型、重复键等输入错误会直接抛出异常。

```bash
# 打印计划路径和当前后端限制，保留原始目标
make point ARGS="--preset qwen3.q --plan"

# LPDDR5 只做器件级验证
make point ARGS="--preset olmoearth.manual --plan --out out/plans/earth"
source scripts/env.sh
make -C cmodel/memory lpddr5-probe PLAN="$PWD/out/plans/earth"

# 用户显式选 DDR4 后，以同样标称峰值生成平台可运行点
make point ARGS="--preset dinov3.manual --set memory.kind=ddr4 --out out/points/dino --check-xs --build fast --run 02"

# 低频共享时钟、16 KiB 寄存器、每条链路 128 Gbit/s 和 16 GB/s DDR4
make point ARGS="--set cpu.clock_hz=500000000 --set vortex.register_file_bytes=16384 --set noc.link_bandwidth_bps=128000000000 --set memory.peak_bandwidth_Bps=16000000000"

# 独立编译两端网络并逐拍回放 18 条流量
make point ARGS="--set noc.topology=torus --set noc.routing=xy_dateline --set noc.cols=3 --set noc.virtual_channels=4 --check-noc"
```

计划目录写入 `plan.json`。如能映射 LPDDR5 器件，还会写入 `ramulator.yaml`，供 `lpddr5-probe` 使用。构建目录另存 `configs/resolved.json` 与 `configs/design.json`。后者给出实际频率、GPU 资源、链路位速率、端口数据上限、可见地址窗口和内存理论峰值。等价的控制量解析到同一个硬件 ID。带宽均为十进制，容量按二进制计算。生成成功只代表通过当前约束，仍需要有选择地做 RTL 展开、功能和时序校验。

## 组件与限制

|PDF 硬件项|字段及实际含义|
|---|---|
|CPU 核数与主频|`cpu.num_cores` 支持 2、4、8、16，保留单核基线。`cpu.clock_hz` 支持 500 MHz、1 GHz，联动整个 SoC 时钟和控制器分频。没有独立 CPU 时钟域。该参数表述仿真工作点，不保证 FPGA 收敛频率。|
|CPU Cache|`cpu.l1i_size/l1d_size` 各 32/64 KiB，相联度 4/8。`l2_size` 每核 512 KiB、1/2/4 MiB，相联度 4/8/16。`l3_size` 为 CPU 核间共享的 2/4/8/16/32/64 MiB，相联度 8/16。相联度字段后缀为 `_assoc`。大小用 `512kB`、`2MB` 等形式。|
|GPU SM 与共享 Cache|`vortex.num_cores` 取 1 至 32，为单簇 Vortex 计算核心数，仅用作 SM 数的资源映射。设置 `vortex.l2_enable=1` 时同时指定 `vortex.l2_size` 和 `vortex.l2_assoc`。启用簇内共享 L2，写穿，SimX 与 RTL 共用宏。行长 128 B，容量除以行长、路数和 bank 数后必须是 2 的幂。|
|GPU 寄存器堆|`vortex.register_file_bytes` 每核 8192/16384/32768 B。每线程 32 个整数与 32 个 FP 槽，含 x0，按每槽 64 位计算。优先维持线程数，调整 warp 数，必要时同步调整线程数。可以显式约束 `num_threads` 和 `num_warps`。容量与并行度绑定，并非独立增减物理寄存器。|
|NoC 拓扑与路由|`mesh` 支持 2×N 或 N×2，N 为 2 到 4，`line` 支持 4 到 8 列，均可用 `xy_dor/yx_dor`。`torus` 为 2×3、2×4 或其转置的单向环面，`xy_dateline` 用 4 VC。`crossbar` 用 1×1、`direct` 和单个五端口交换路由器，保留两类终端流量，没有路由器间链路。|
|NoC 带宽、VC 和缓冲|`noc.link_bandwidth_bps` 表示每方向标称位速率，等于 `router_payload_bits` × 时钟频率，每拍 1 flit。位宽 64/128/256/396/512/1024/2048/4096。终端仍为 256 位 AXI 数据和 396 位封装，宽链路只补零，不会自动并包。Mesh/Line 的 `virtual_channels` 可选 2/3/4/6/8，3 VC 时请求与响应各独占一个并共享第三个。每 VC 深度 `router_fifo_depth` 为正整数。|
|内存带宽与容量|`memory.kind=ddr4` 下 `dram_size` 以字节指定 512 MiB、1 GiB 或 2 GiB 可见窗口。单通道 x64，控制器频率 200/250 MHz，`peak_bandwidth_Bps` 为 12.8/16 GB/s。500 MHz SoC 只支持分频 2 对应 16 GB/s。旧 `dram_bandwidth_gbps` 只用于旧 SimpleMemory。|
|LPDDR5|`memory.kind=lpddr5` 和 `memory.peak_bandwidth_Bps` 选择 Ramulator 2 的 6400 MT/s x16 器件，单 rank、每通道 2/4/8/16 Gb、通道数为 2 的幂。探针实例化 IDRAM，读回组织与速率并在每个通道的第 0 行发出 RD16、WR16。没有接入 SoC 控制器和 PHY。仓库内通用控制器在 Pre-Opened 状态执行行命中检查会报错，探针不验证通用调度器或完整 LPDDR5 时序。|

香山单核继续用原先的分片 L2 路径。多核运行时，XS-GEM5 的分片包装器会触发核间 snoop 断言，因此选用 Classic L2，每核保留四分片参数，并回读容量、路数和替换策略。01 至 03 的软件均为单主核启动，副核在访问栈和清 BSS 之前执行 WFI。多核校准和多线程加速仍需独立实验。

## PDF 表 6-3 的解释

使用 `--preset 应用.方案`，应用名为 `dinov3`、`olmoearth`、`qwen3`、`remote_sensing`，方案名为 `manual`、`q`、`ppo`。预设覆盖默认架构的部分字段，`--set` 可以继续覆盖。未列出的参数沿用平台值。未给出 GPU 相联度时为 384 KiB、1536 KiB、3 MiB 选 12 路，为 1/2 MiB 选 8 路。12/12 缓冲用每 VC 深度 12 表达，OLMoEarth 的 B/cycle 乘 8 转为链路位宽。

- 全部原始点都使用 LPDDR5，整机构建会拒绝。DINOv3、OLMoEarth、Remote Sensing 各 3 组可生成 LPDDR5 器件参数。
- Qwen3 的 128-word flit 缺少 word 位数。可以通过 `noc.word_bits` 补全并检查是否同时满足 16 GB/s。512 MiB、64 GB/s 在当前 x16 组织下需要 5 个通道，超过容量预算，也不符合地址映射约束。
- Remote Sensing 指定 6 MiB、32 路 GPU L2，组数不符合 Vortex 的 2 次幂要求。若要换成 12 路，需要显式传入覆盖参数。

[历史与新设计点的验证边界](../results/phase3/pdf.md)中列出了实际测试范围。预设只生成硬件配置，测试使用工程固件，不执行 PDF 中的模型推理。
