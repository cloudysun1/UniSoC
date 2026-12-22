# Phase 1 共享内存接入和校准

后续结果见 [Phase 2 并发校准](phase2.md)。以下为接入共享 DDR4 时保留的 Phase 1 记录。

**阶段结论**　默认架构的控制器可以用快速模型筛选设计点。12 个配置的 288 组独立测试通过。整机三种模式均能跑通三个固件，但并发 GPU 和 CPU 周期误差分别达到 +24.94% 和 +18.60%。这些结果支持独立内存 DSE，尚不足以确认整机 DSE 排序。

[独立校准](../results/memory_calibration/sweep/memory.md) · [整机三端对照](../results/memory_calibration/comparison_report.md) · [整机原始数据](../results/memory_calibration/comparison_summary.json) · [生成参数](../rtl/memory/config.json) · [依赖版本](../configs/memory_dependencies.json)

## 硬件边界

CPU 和 GPU 经 NoC 访问逻辑端点 3。CPU 侧 L3 保留，GPU 不经过 CPU L3。两个主设备共享非一致性 DRAM，固件继续通过缓存维护和完成通知交接数据。地址窗口为 `0x8000_0000..0x9fff_ffff`，容量 512 MiB。该窗口不足以常驻 Qwen3-8B 权重，本阶段没有测量大模型。

|模式|处理器和网络|内存路径|使用场景|
|---|---|---|---|
|快速 CModel|XS-GEM5、SimX、PopNet|[C++ 控制器](../cmodel/memory/fast.cc) 和 Ramulator 2 DDR4 器件|大量设计点|
|混合 CModel|同上|[Verilator 插件](../cmodel/memory/rtl.cc) 直接执行相同的 LiteDRAM RTL 和 DFI 仿真模型|保持上游模型不变，隔离控制器近似误差|
|整机 RTL|香山、Vortex、Constellation|[顶层](../rtl/top/soc_top.sv) 连接 [时钟桥](../rtl/memory/soc_ddr4_sim.sv)、[DFI 仿真模型](../rtl/memory/ddr4_sim.sv) 和 [LiteDDR4](../rtl/memory/LiteDDR4.v)|架构和周期基准|

[生成器](../scripts/build_litedram.py) 调用 LiteDRAM 的 AXI 前端、交叉开关、BankMachine、调度器与刷新逻辑。接口为 64 位地址、20 位 ID、256 位数据。单通道、单 rank、8 颗 MT40A512M8 构成 x64，共 4 个 bank group、16 个 bank，物理组织 4 GiB，SoC 仅开放上述窗口。默认 SoC 1 GHz，控制器 200 MHz，四相 DFI，DDR4-1600，CL11、CWL9。时钟比是仿真设置。

**性能代价**　当前设计为一个 AXI 从口、一个 native 端口。跨 bank 切换受 LiteDRAM 单端口锁定影响。每个 32 B AXI 数据拍占用一次 64 B 的 BL8 传输，读选半行，写用掩码，未合并相邻两拍。列命令间隔保守取至少 2 个控制器周期。因而连续有效数据上限为 32 B × 200 MHz / 2 = 3.2 GB/s。默认顺序读、写含启动排空分别实测约 3.00、2.99 GB/s。DDR4 引脚峰值为 12.8 GB/s。旧固定延迟模型设定的 32 GB/s 不适用于当前平台。

快速模型使用 Ramulator 2 的 DDR4 行状态、命令前置条件、时序检查和时钟推进。AXI 缓冲、bank 锁、行策略、读写切换、刷新及响应信用由本工程独立实现。Ramulator 2 默认控制器没有参与调度。校准以相同输入下 RTL 的接收、DFI 命令和完成时间为依据，没有按工作负载设置延迟修正项。上游 [SocPopNet](../cmodel/gem5_ext/soc_noc/soc_popnet.cc) 逐拍交付地址和写数据，读和写响应分别进入网络。gem5 的 SimpleMemory 在两种新模式中仅提供存储和功能访问。

## 可探索参数

在 [soc_arch.yaml](../configs/soc_arch.yaml) 修改 `memory.ddr4`。生成器输出 Verilog、仿真常量、C++ 参数和 JSON。插件载入时核对配置摘要。当前只统一了内存部分的下列参数。

|参数|默认值|约束与含义|
|---|---:|---|
|controller_div|5|5 或 4，对应控制器 200 或 250 MHz。分频 4 的 2000 MT/s 使用自定义时序，尚未按实际 DIMM 验证|
|cmd_depth|8|每个 bank 的命令缓冲深度|
|read_depth、write_depth|16、16|AXI 前端的读、写缓冲深度|
|max_outstanding|32|AR 和 AW 分别限流，在仿真外层执行，独立综合的 LiteDDR4 核不含此限流逻辑|
|auto_precharge|true|按下一行地址判断是否自动预充电，关闭时显式预充电|
|bank_alignment|8192|可选 8192、16384、32768、65536 字节|
|read_time、write_time|64、32|LiteDRAM 读写防饥饿窗口。当前单端口只有一个 bank 队首可发射，无法验证两个方向同时就绪时的优先级。快速模型没有单独实现此超时器，暂不应把该参数用于独立优化|

深度、窗口和在途限制的生成器输入范围为整数 2 至 256。实测范围以 [12 个点](../results/memory_calibration/sweep/configs.json) 为准。通道数、位宽、端口数、内存类型和共享 LLC 尚未参数化。多端口版本需要重新建模仲裁和 bank 并行性。

## 复现

在工程根目录运行。现有工具链和第三方源码均位于工作区。Migen、LiteX、LiteDRAM 由环境脚本加入 Python 搜索路径。Ramulator 2 使用 Vortex 已有的共享库。额外 Python 依赖包括 pyserial 3.5、packaging 26.4、colorama 0.4.6。历史报告使用 YoWASP Yosys 0.72。现有脚本优先使用[原生 Linux Yosys](../results/yosys-native/README.md)，未安装时回退到 YoWASP。

```bash
source scripts/env.sh
make memory
make memory-check
make memory-sweep
make memory-synth
make compare
sha256sum -c out/three_way/sha256.txt
```

`make compare` 将当前三端实测写入 `out/three_way/`，保留 Phase 1 历史记录。已有程序改内存参数后，单跑 CModel 只需重新生成和构建内存插件。整机 RTL 必须重新构建。每个设计点应使用各自的输出目录。

```bash
make memory
python3 scripts/run_compare.py --memory fast --skip-rtl --output out/dse/fast
python3 scripts/run_compare.py --memory rtl --skip-rtl --output out/dse/hybrid
make rtl
python3 scripts/compare_memory.py --output out/dse/three_way
python3 scripts/compare_memory.py --collect --output out/dse/three_way
```

其中 `--memory rtl` 选择 CModel 内的 Verilated 控制器，`--skip-rtl` 跳过整机 RTL。独立单测只编译内存插件。查看某组逐周期命令可运行下列命令，输出依次为 RTL 和快速模型。

```bash
out/memory/check out/memory/base/libddr_{rtl,fast}.so mix50
```

## 验收与局限

[独立测试](../benchmarks/memory/check.cc) 使用固定种子与独立字节级期望值，覆盖单笔、顺序和随机、行命中和冲突、多 bank、混合读写、双源、在途深度、背压、掩码和零选通、刷新、长突发、窄访问、间歇突发、WRAP 与 FIXED。双源按 CPU 64 B、GPU 32 B 标记并交替提交到同一 AXI 出口，测试控制器看到的合流流量。NoC 上游对两个主设备的仲裁由整机测试覆盖。测试约束与当前从接口一致，未穷举独立 AXI 通道的所有合法交错。CModel 在该边界只接受自然对齐、最多 64 B 的普通读写，不支持直接透传 LL/SC。

- 每个设计点包含 11,186 笔常规请求，另测同址读响应受阻时插入掩码写，再次读取应得到新值。原 [soc_axi_ram](../rtl/wrappers/soc_axi_ram.sv) 在这一场景中出现过 RREADY 为 0 时 RDATA 改变，见[旧探针记录](../out/axi_ram_probe/measurements.txt)。新路径均通过。功能校验含有效字节、响应顺序、ID、末拍、反压稳定性及最终存储内容。
- [扫描脚本](../scripts/check_memory.py) 分别对总周期、平均延迟、总线吞吐、顺序稳态吞吐、双源各自平均延迟检查相对误差，单向上限 5%，混合上限 10%。延迟从地址握手开始，未计入握手前的排队，解读时同时查看总用时和阻塞。DFI 比较采用各命令类型与出现周期，不含全部物理引脚。
- 8 个校准点和 4 个留出点共 288 组。285 组的接收与完成时刻逐笔一致。3 组偏移均在 250 MHz 的混合访问中，最差汇总误差 0.01563%。对延迟与吞吐按实际频率换算后，两两比较严格同序 2,414 对，双方并列 754 对，未观察到逆序。所有结论仅适用于所测参数和访问模式。
- [整机结果](../results/memory_calibration/comparison_report.md) 中两种 CModel 的所有固件指标相同。相对整机 RTL，并发读请求多 213 笔，写请求量相同，NoC 注入阻塞高 21.13%。阻塞是各端口累计值，不能据此确定因果。下一步宜对比 CPU 和 GPU 分源请求时间、读写交错、缓存驱逐、网络接口等待和响应反压。当前数据不支持继续按整机偏差调 DRAM 固定延迟。
- [旧整机基线](../results/noc_calibration/comparison_report.md) 中 GPU SAXPY 并发误差为 +39.26%，CPU Stream 为 +5.76%。更换内存后分别为 +24.94% 和 +18.60%。两次测试的硬件基准也变了，例如 RTL 并发 GPU 周期从 13,390 升至 89,063。旧数据只适合追溯，旧摘要对应旧版本源码。旧 CModel 可用 `--memory legacy --skip-rtl`，旧 RTL 通过 `SOC_LEGACY_RAM` 宏保留，默认关闭。

## FPGA 验证边界

[通用综合](../results/memory_calibration/synthesis.txt) 与 [UltraScale+ 映射](../results/memory_calibration/xcup.txt) 均通过 Yosys 结构检查。后者采用 ABC LUT6 映射，估计 2,417 个逻辑单元、2,178 个触发器和 81 个 RAM32M16。只包含 AXI 到 DFI 控制器，不含整个 SoC。默认 ABC9 流程未完成，报告使用脚本中的替代映射流程，不能作为 Vivado 时序或资源签核结果。

DFI 存储阵列经 DPI 完成读写，命令由真实 LiteDRAM 控制器发出。此模型不校验引脚级 JEDEC 合规性。上板需要目标器件和颗粒参数、真实 DDR PHY、初始化与训练、时钟与复位、AXI CDC、在途限流、地址窗口及板级约束。还需替换 SoC 其余仿真专用逻辑并做布局布线、时序与实测校验。
