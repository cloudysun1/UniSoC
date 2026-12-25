# 默认整机数字逻辑综合

基线为 [soc_arch.yaml](../../configs/soc_arch.yaml) 的单核香山 DefaultConfig、双核 RV64 Vortex、2×2 Constellation、外设与 LiteDDR4。512 MiB 是外部 DRAM 的可见窗口。片上 SRAM 独立计入网表。工具为工程内原生 Yosys 0.72+ 和 Verilator 5.054。

## 结果

顶层 `soc_top` 的字级网表通过 `hierarchy -simcheck` 和 `check -assert`，报告 0 个结构问题。96 组门级映射的严格检查全部通过，端口声明前后一致。合并 13,683 个模块定义，重新读入后 Yosys 移除了 12 个未使用模块，剩下 13,671 个可达模块定义。最终层次检查通过，没有未解析模块或黑盒。下表按顶层可达实例统计，通用单元总数包含触发器、锁存器和存储器。每个 `$mem_v2` 仅计一个单元。

| 子系统 | 字级单元 | 通用单元 | 触发器 | 锁存器 | 存储器 |
|---|---:|---:|---:|---:|---:|
| 香山及缓存 | 3,725,173 | 18,329,875 | 1,304,521 | 297 | 924 |
| Vortex | 78,873 | 2,098,789 | 248,772 | 0 | 192 |
| Constellation 及接口 | 6,013 | 68,231 | 1,500 | 0 | 42 |
| LiteDDR4 及适配器 | 24,308 | 45,414 | 3,115 | 0 | 23 |
| 外设 | 212 | 5,997 | 268 | 0 | 0 |
| **整机** | **3,834,579** | **20,548,306** | **1,558,176** | **297** | **1,181** |

保留的存储器按 `WIDTH × SIZE` 合计 318,653,814 bit，其中香山占 317,461,940 bit。这些容量包括存储的数据、标签及其他阵列。做 partitioning 时建议给存储器单独加权。直接按单元个数切分会低估缓存开销。以上计数不能直接换算为 NAND2 等效门数、FPGA LUT 或工艺面积。

## 复现

从工程根目录运行。用已有生成文件时，脚本核对派生配置、DDR 和 NoC 配置。若配置改动，先执行 `make constellation memory-config` 和 `source scripts/env.sh && python3 scripts/arch_xs.py`。首次缺少默认 XSTop 时执行 `make xs_rtl`。

```bash
source scripts/env.sh
make synth-check
make synth-gates SYNTH_JOBS=48
python3 scripts/synth_report.py
```

只需字级结果时执行 `make synth-soc`。已有通过检查的字级网表时可单独运行 `python3 scripts/synth_gates.py --jobs 48`。非默认设计点先用原有流程生成相应 RTL，再给 `scripts/synth_soc.py` 指定 `--arch-dir POINT`，给后两个 Python 脚本指定 `--out POINT/out/synth/system`。本次整机只验证了默认设计点。

字级综合含层次检查、进程转换、表达式简化、清理、存储器收集和严格结构检查。该步实测 642.51 秒，Yosys 报告峰值 14,850 MB。另一次读入和导出 Verilog 用时 80.53 秒。通用门映射保留层次，按模块分成 96 组并行运行 `opt -fast`、`techmap`、`opt -fast`、`check -assert`。跨组只复制相邻模块端口。合并时去掉临时声明，逐个检查模块定义和端口，整机重新读入后用 `hierarchy -simcheck -top soc_top` 检查缺失实现和黑盒。未执行 ABC、特定工艺映射或 SRAM 宏绑定。工作目录本次约占 20 GiB。

| 工程下的产物 | 用途 |
|---|---|
| `out/synth/system/soc.f` | 硬件源文件、宏和库目录，使用工程根目录为工作目录 |
| `out/synth/system/soc.il`、`soc.v` | 字级 RTLIL 及其 Verilog 导出，后者可用于读取模块层次 |
| `out/synth/system/gates.il` | 保留存储器的通用门网表，用 Yosys 读入后指定顶层 `soc_top` |
| `out/synth/system/stat.json`、`gates.json` | 两阶段完整统计，精简版见 [summary.json](summary.json) |
| `out/synth/system/soc.log`、`parts/*/run.log`、`link/run.log` | 整机、分组与重新链接日志 |

大文件仅放在本地 `out/`。本次快照可用 `sha256sum -c results/synthesis/netlists.sha256` 核对。重新生成时路径、内部编号和并行分组可能改变摘要。

## 硬件边界和验证范围

- `SYNTHESIS` 下 Vortex 使用两套 `VX_fpu_std`，原仿真仍使用 DPI。Slang 分层会给子模块的共享 CSR 接口产生额外的未驱动输出。脚本在构建目录生成两份局部接线修改，将父模块原有的解锁表达式经子模块送到唯一输出。第三方源码保持不变。3 条移位告警涉及关闭的 GEOM 端口掩码和单组缓存响应的起始索引，这两处在当前配置下预期为零。变更 GPU 配置需重新核查。
- 原 LiteDDR4 的 47 个时序块统一加上同步使能。AXI 采样后在下一拍上升沿推进控制器。外部按 `dfi_ce` 采样四相命令和数据，读回延迟按控制器使能拍计算。硬件需要另接 PHY、初始化和训练、外部 DRAM 以及固件加载路径。UART 提供 `uart_tx_valid/data/ready` 字节接口，串行发送器由外部连接。退出码和计数器保留为可观察输出。
- [接口测试](../../benchmarks/synthesis/bridge_tb.sv) 同时驱动原 DPI 适配器和硬件适配器，对照 AXI 握手、响应、计数和每个使能周期的 DFI 命令、写数据和掩码。两端共用模拟 PHY 读数据，读写地址分离。覆盖 UART 连续 8 拍背压和无效写掩码。该测试未验证外部存储器写后读或 PHY 电气行为。
- 原整机仿真与硬件源文件均通过 Verilator lint。尚未验证 STD 与 DPI 浮点的逐指令行为或整机负载周期等价。先前的性能误差仅适用于相应仿真版本。香山的 297 个锁存器来自 ClockGate，后续需结合目标器件处理门控时钟、存储器、复位、布局布线与时序约束。配置中的 1 GHz 是模型目标，尚无物理时序结论。

| 接口对照 | SoC 周期 | DFI 读 | DFI 写 | R 通道受阻周期 | 结果 |
|---|---:|---:|---:|---:|---|
| 分频 5、最大未完成请求 32 | 40,351 | 512 | 512 | 1,078 | 通过 |
| 分频 4、最大未完成请求 4 | 34,970 | 512 | 512 | 1,158 | 通过 |
