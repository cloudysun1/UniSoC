# CModel 与 RTL 对齐审计

> 本文整机结果对应旧网络。当前实现与计数口径见 [Constellation 和 PopNet 校准](noc_calibration.md)。

> 本文保留校准前的核对记录。CPU 当前设置和实测结果见 [DefaultConfig 校准报告](cpu_calibration.md)。

2026-12-19，针对单核香山 DefaultConfig、双核 Vortex 和 2×2 Mesh 的当前设计点。

**结论：三个裸机用例功能通过，主要结构参数大体一致，微架构和访存事务尚未对齐。当前不能直接用 CModel 的性能排序筛掉 RTL 候选。** 周期级模型允许有误差，但必须能证明参数实际生效、流量语义一致，并在多个设计点上验证趋势。

## 核验范围

- 在临时目录重生成配置，SV、C++、Python、C 四份文件与仓库逐字节一致。单独重跑三个 CModel 用例，全部 PASS，固件输出的 12、10、19 项指标与 results/logs 中历史 gem5 日志一致。RTL 复核使用已有的三个 UART 日志、退出统计、生成的 XSTop.dts 和 RTL 源码。本次未重新生成、编译或运行 RTL，历史日志未绑定完整构建哈希。
- README.md 的 MinimalConfig、ROB 48 和旧性能表已过时。Makefile 的 xs_rtl 目标和 configs/soc_arch.yaml 指向 DefaultConfig。scripts/run_compare.py 的架构表为预设文字，两个 passed 判定只检查进程返回码和 PASS 字符串。
- XS-GEM5 运行态 config.ini 与 third_party/XiangShan/src/main/scala/{top/Configs.scala:575,xiangshan/Parameters.scala:81-115}、build/XSTop.dts 交叉核对。解码、重命名、提交宽度均为 8，ROB 160，虚拟 LQ 120，物理 SQ 64、倍数 2。L1I/D 各 64 KiB 4 路，L2 为 4 × 512 KiB 8 路，L3 为 32 MiB 16 路 4 分片。容量相同仍需核验替换、预取、写回和队列调度。gem5 的 enable_riscv_vector=false，RTL 设备树声明 V，向量负载未覆盖。
- 双方目标均为 1 GHz，DRAM 区间 [0x80000000,0xA0000000)，UART、NoC 性能寄存器、GPU 基址分别为 0x40600000、0x50000000、0x50010000。四节点位置、XY 路由、请求与响应双 VN、32 B 数据宽度、FIFO 深度 8 一致。Vortex 两份 Makefile 的核心参数均为 RV64、1 cluster、2 cores、4 warps、4 threads，关闭 D-cache 写回。

## 影响 DSE 的差异

### 1. 配置生成成功仍可能运行原设计

在临时副本中将 cpu.rob_size 从 160 改为 128、vortex.num_cores 从 2 改为 4，用 scripts/gen_soc_config.py 的 generate_all 重新生成。让 xs_vortex_soc.py 优先导入临时 soc_arch_params.py，打印确认读入新值，复用原 SimX 库运行 VecAdd。config.ini 的 numROBEntries 仍为 160，gpu_cycles 仍为 8613。GPU 周期相同仅作旁证，核数的依据是构建参数。

- cmodel/configs/xs_vortex_soc.py 调用 setKmhV3Params，未传入 YAML 的 ROB、LQ、SQ 和流水宽度。RTL 的 xs_rtl 固定为 DefaultConfig，顶层 all 和 rtl 均不依赖 xs_rtl。
- Makefile 与 rtl/sim/Makefile 分别硬编码 VX_CFG_NUM_CORES 等宏。rtl/sim/Makefile 的 Verilator 生成规则也没有把宏变化作为显式依赖。
- 时钟、内存容量在 gem5 入口另有常量。两端未用 NOC_PIPE_LATENCY 控制路由器流水级数。不能假设修改任一 YAML 字段就能产生一对新模型。

### 2. GPU 访存拆分不同

CModel 的 cmodel/gem5_ext/vortex_simx/vortex_simx_device.cc:174-224 对每行发一个 64 B 读，按连续有效字节段发写。RTL 的 rtl/wrappers/soc_vortex_complex.sv:180 将 AXI 设为 256 bit。third_party/vortex/hw/rtl/Vortex_axi.sv:171 接入 VX_mem_data_adapter，libs/VX_mem_data_adapter.sv:132-198 逐段输出，libs/VX_mem_to_axi.sv:330,365 固定 AWLEN、ARLEN 为 0。64 B 行拆为两个独立 32 B 事务。写掩码随段传递，不能只按有效字节数推算事务。

按 soc_axi_mesh_noc.cc:126-146 和 rtl/noc/soc_axi_ni_slv.sv:119-172 的封包方式，单次完整 64 B 读在 CModel 注入 1 个请求 flit、3 个响应 flit，RTL 为 2 和 4。这个差异会改变包头占比、仲裁、在途事务数和反压。VecAdd 的 gem5 DMA 统计为 138 读、512 写，与测量窗口内接近两倍的 RTL 请求量相符。窗口也包含 CPU 和 MMIO 活动，不能把每一笔差额都归因于 GPU。

### 3. NI、内存和 CPU 出口存在不同的时序约束

- soc_axi_mesh_noc.cc:235-269,437-453,540-585 在尾 flit 到达后交付整包，收到内存响应就释放在途计数并排队响应 flit。无需响应的写固定按 20 拍释放，未模拟对应的 AXI B 返回流量。rtl/noc/soc_axi_ni_slv.sv 按 AW/W、AR、R/B 握手，rtl/wrappers/soc_axi_ram.sv 的读槽到 RLAST 握手才释放，写响应槽到 B 握手才释放。
- gem5 SimpleMemory 读写共享 busy 限制，运行值为 29 ticks/B、1000 ticks/周期，64 B 请求占用 1856 ticks。RTL 读写引擎分离，读数据按 32 B 逐拍传输，写从 WLAST 开始计时。两端设为 20 周期、各方向最多 64 个在途请求，仍会有不同的混合读写吞吐和可见时刻。
- xs_vortex_soc.py 的 membus 用固定 7/8 周期前向和返回延迟近似 OpenNCB。单点延迟校准无法验证多请求并发下的队列行为。

## 观测值

取自 results/logs/0*_gem5.log 和 0*_rtl_uart.log，相对误差以 RTL 为分母。

| 用例与指标 | CModel | RTL | 差异 |
|---|---:|---:|---:|
| 01 指针追逐周期 | 41123 | 39590 | +3.87% |
| 01 总周期 | 65511 | 85052 | −22.98% |
| 02 GPU 周期 | 8613 | 8789 | −2.00% |
| 02 窗口 DRAM 读 | 146 | 282 | −48.23% |
| 02 窗口 DRAM 写 | 517 | 1028 | −49.71% |
| 02 窗口请求 flit | 2915 | 5096 | −42.80% |
| 03 并发 GPU 周期 | 19075 | 18917 | +0.84% |
| 03 CPU 流式访问周期 | 46899 | 29715 | +57.83% |
| 03 并发阶段总周期 | 48702 | 33480 | +45.47% |
| 03 并发阶段停顿累计 | 41304 | 1488 | 27.76 倍 |

sw/include/soc_runtime.h:98-124 逐个读取寄存器并累加各路由器计数。停顿是跨路由器、跨 VN 的累计值，不能解释为全局额外等待周期。尚无逐事务对照，无法确定拥塞偏差中各因素的贡献。

## 建议的验收顺序

1. 为每个可扫参数记录 YAML 目标值、gem5 config.ini、SimX 编译宏、香山 elaboration 参数、Verilator 宏及产物哈希。缺失映射或值不一致时停止该设计点。先用 ROB 160/128 和 GPU 2/4 核分别做单变量验证。
2. 对齐 GPU 拆包和返回合并。用单行读、全行写、稀疏掩码写对照地址、长度、WSTRB、包头数与完成顺序。按来源分开计数，保留有效字节数和总线传输量两套指标。
3. 用固定流量回放分别测纯读、纯写、读写混合和双源争用。逐跳记录入队、出队、仲裁失败、下游阻塞、在途峰值及 R/B 返回，再定位 CPU 缓存和预取造成的流量差异。
4. 在已验证生效的参数上做配对扫描，例如 FIFO 深度 4/8/16。比较相对基线的性能变化方向、候选排名和最优点损失。用于 partitioning 时同时验收每条链路分方向的流量和峰值，保留 RTL 独立验证点。
