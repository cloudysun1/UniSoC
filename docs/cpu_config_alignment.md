# 香山 Kunminghu V3 单核配置核对

> 本文保留校准前的核对记录。CPU 当前设置和实测结果见 [DefaultConfig 校准报告](cpu_calibration.md)。

基准点为 DefaultConfig。判据是功能开关、可用容量、并行度和策略是否一致。允许 gem5 合并流水阶段、简化端口冲突、用固定延迟表示桥接。若扫描的参数恰好被抽象掉，应标记为仅 RTL 可评估。

## 当前标量设计点

本次用 sw/common/start.S、linker_cpu.ld 和 -O2 -march=rv64imafdc 重建 sw/cpu_bench 的 5 个程序，使用现有 gem5.opt 与 xs_kmhv3_cpu_only.py 重跑，全部 PASS，固件指标逐项复现原 gem5 日志。逐项比较这 5 份 config.ini 和已有 3 份整机 config.ini，system.cpu、system.l2、system.l3 前缀下的 5075 个配置项完全相同（包含连接、类型等元数据）。此比较验证两个 gem5 入口。RTL 侧依据当前 Scala 默认参数、生成文件和已有 CPU-only 运行记录，未重新生成或运行 RTL。

| 核对项 | 两端结果 |
|---|---|
| 解码、重命名、提交 | 8 / 8 / 8 |
| ROB、RAB、整数及浮点物理寄存器 | 160、352、224、256 |
| 整数 IQ | 3 × 18 加 3 × 20 |
| 浮点 IQ | 4 × 20 |
| Load、Store 地址、Store 数据 IQ | 3 × 20、2 × 16、2 × 16 |
| 虚拟 LQ、物理 SQ、SQ 倍数、Store Buffer | 120、64、2、16 |
| FTQ、uBTB、Ahead BTB、Main BTB、RAS | 64、32、1024 项 4 路、8192 项 4 路、提交 16 和推测 32 |
| TAGE | 8 表，每表 4096 项 2 路，4 banks，13 位 tag。历史长度 4/9/17/29/56/109/211/397。gem5 的 2048 是每表组数，见 src/cpu/pred/btb/btb_tage.cc:165 |
| L1I、L1D | 各 64 KiB 4 路，行长 64 B。L1D 为 PLRU 类，16 个 miss 槽 |
| L2 | 2 MiB 8 路，4 分片，每片 16 个 MSHR，DRRIP 类 |
| L3 | 32 MiB 16 路，4 分片。替换策略见下表 |

[gem5 运行配置](../results/logs/cpu_03_cache_hierarchy_m5out/config.ini) · [香山核参数](../third_party/XiangShan/src/main/scala/xiangshan/Parameters.scala) · [前端](../third_party/XiangShan/src/main/scala/xiangshan/frontend/bpu) · [Cache 配置](../third_party/XiangShan/src/main/scala/top/Configs.scala)

## 影响参数扫描的差异

| 项目 | XS-GEM5 | RTL 和适用范围 |
|---|---|---|
| L1I 指令预取 | prefetcher=Null，4 个通用 MSHR | CSRCustom.scala:98 默认开启，frontend/icache/Parameters.scala:37 定义 4 个需求和 10 个预取槽，生成的 ICacheMissUnit.sv 有 14 个实例。影响大代码工作集和前端 DSE |
| L1I、L3 替换 | 均为 LRURP | ICache 为 setplru，OpenLLC 自身目录为 plru，见 XSCache/src/main/scala/openLLC/LLCParam.scala:39、Directory.scala:341。冲突敏感负载需单独验证 |
| RVV | 两个入口均关闭 | HasVPU=true，设备树声明 V。现有标量测试可用，向量 DSE 需另行验证 |
| 整数寄存器堆 | 1 bank，kmhv3.py 关闭寄存器仲裁 | 4 banks。可以保留抽象，端口和分 bank 的收益需由 RTL 评估 |
| 前端缓冲 | fetchQueueSize=64 微操作 | IBuffer 48 项，计量和边界不同，不能直接按同一参数扫描 |

普通 Store Buffer 淘汰条件分别是 unsentSize > 8 和 ActiveCount >= 9，数值门槛相同，计数定义和强制排空条件仍有区别。见 XS-GEM5/src/cpu/o3/lsq.cc:1897 和香山 mem/sbuffer/Sbuffer.scala:551。

## 指令预取单变量实验

在基线 CPU-only 命令中仅加 --enable-fdip。config.ini 确认 FDIPPrefetcher、14 个 MSHR 和 4/10 分配生效。cpu_03_cache_hierarchy 在 tick 30379000 触发只读 ICache 收到 dirty snoop response 的断言。观察点为 third_party/XS-GEM5/src/mem/cache/base.cc:2650。尚未定位请求来源，不能据此归因于某个 Cache 层级。以下命令在工程根目录复现。

```bash
source scripts/env.sh
d=$(mktemp -d)
ulimit -c 0
riscv64-unknown-elf-gcc -march=rv64imafdc -mabi=lp64d -mcmodel=medany -O2 -ffreestanding -nostdlib -nostartfiles -static -Isw/include -T sw/common/linker_cpu.ld sw/common/start.S sw/cpu_bench/cpu_03_cache_hierarchy.c -o "$d/cache.elf" -lgcc
third_party/XS-GEM5/build/RISCV/gem5.opt -d "$d/fdip" cmodel/configs/xs_kmhv3_cpu_only.py --cpu-elf "$d/cache.elf" --enable-fdip
```

## 解释周期结果

[历史双端记录](../results/cpu_only_report.md) 的各阶段误差以 RTL 为分母。ALU 依赖链 +0.07%，整数并行循环 −4.23%，分支 −1.21%，DGEMM −4.96%。L2、L3、DRAM 目标阶段分别为 −14.33%、+26.67%、−13.47%。cpu_03 的 L3、DRAM 阶段均只访问 48 条不同的缓存行，依靠不同步长制造组冲突。应先核对真实命中层级、索引和替换行为，再判断延迟误差。现有结果只验证默认点。

CPU-only 入口直接填写缓存参数，整机入口读取部分 YAML 字段。kmhv3.py 还会写回 L1 容量并固定每个 L2 分片替换策略的 num_sets=1024。香山生成入口固定 DefaultConfig。每次 DSE 应检查实际生效值和关联参数，再用成对设计点比较方向和排序。
