# 跨架构和跨负载泛化实验

本轮锁定现有校准，使用 XS-GEM5、SimX、PopNet 和快速 DDR 模型对照整机 Verilator。没有按新工作负载调参。时钟均为 1 GHz，内存均为 512 MiB。Vortex 浮点单元仍使用 DPI，外部 DRAM 通过 DFI 仿真。相同负载在全部点使用相同 CPU 固件和 GPU 二进制。每个组合从复位启动一次，比较目标周期。并行运行的宿主机时间只作资源记录。

## 设计点

base 采用单核香山，ROB 为 160 项，L2 和 L3 分别为 2 和 32 MiB。Vortex 为双核，NoC 是 2×2 Mesh、XY 路由、每 VC 深度 8、路由载荷 396 位。DDR 控制器为 200 MHz。CPU 和 GPU 运行于 1 GHz。

cpu128 将 ROB 调为 128 项、L2 和 L3 调为 1 和 8 MiB。gpu4 将 Vortex 改为四核。

旧组是已做过整机配对的 base、xy2、yx8、proof。xy2 把每 VC 深度从 8 改为 2，yx8 改用 YX。proof 把 ROB 改为 192、CPU L2/L3 改为 1/16 MiB、Vortex 改为单核、NoC 改为 YX 和深度 4、DDR 命令队列深度改为 4。

新组是本轮新增的四组整机对照，均从 base 独立变更。cpu128 同时改变 ROB 和缓存，不能解耦其影响。gpu4 只改变 GPU 核数。narrow 将路由载荷从 396 位降到 256 位，终端 AXI 数据宽度不变，会触发串行化。ddr250 将控制器分频从 5 改为 4，时钟从 200 MHz 变为 250 MHz。这些取值可能在单组件验证中出现过。

## 负载及预先选定的主指标

|负载|范围|计时字段|
|---|---|---|
|02_vortex_vecadd|回归，CPU 启动 GPU 到确认 VecAdd 完成|offload_wall_cycles|
|03_hetero_concurrent|回归，SAXPY 和 CPU Stream 并发阶段|concurrent_total_cycles|
|chase|1024 个 64 B 节点组成固定随机环，CPU 依次走一遍冷链和一遍重访链，取两段时间之和|roi_cycles|
|gemm|FP32 矩阵 16×32 乘 32×16，256 个输出，CPU 整数参考逐项校验|roi_cycles|
|gather|GPU 经 10 位位逆序索引表间接读取 1024 个整数，再异或位置编码|roi_cycles|
|mixed|与 gather 共用 GPU 程序。CPU 同时按 320 B 步长读、64 B 步长写 768 个冷行。完成后校验 GPU 及 CPU 写入|roi_cycles|
|key8|Qwen3-8B 第 10 层（从零起算）K 投影前 8 行，输入取自已有 Hello world 前向捕获的第二个 token。每行 4096 项，FP32 乘加。窗口含 GPU 启动、完成及 CPU 归约，含中间快照和缓存维护|projection_cycles|

gemm、gather 和 mixed 的窗口从主机发起 GPU 到主机完成并确认 GPU，包含发起及同步，排除初始化和结果校验。所有新测试均为固定小规模数据。key8 是新张量，复用了投影程序。mixed 是并发变体。这五项不能视作五个统计独立的真实应用。计时范围由固件决定，固件全程仅作对照，key8 没有该字段。测量含当前 MMIO 及缓存维护行为。

## 统计

每对有符号误差为 100 × (CModel / RTL − 1)，各设计点与负载组合等权，报告绝对误差的均值、中位数、最近秩 P95 和最大值。按负载在 8 个点间比较目标周期，选择代价取 CModel 最快候选对应的 RTL 周期相对 RTL 最快的增幅。并列选项按脚本 POINTS 顺序处理，并单列并列数。另看前 3 个候选里用 RTL 复选的结果。逐对检查时单列 RTL 相对较快一方差距超过 2% 的组合，保留精确排序的原始统计。2% 是用来观察小差距影响的分析阈值。单组 8 个点组成的 28 对共享样本，不能按独立观测解释。

## 复跑

在工程根目录，现有工作区保留旧的验证过的构建。完整首次构建命令见 build.sh。针对其他工作区，先准备 README 中的共用依赖，所有点可用 --build both 从同一配置重新构建。重新构建后应在新的归档目录采集，避免混用版本。

```bash
source scripts/env.sh
python3 benchmarks/generalization/prepare.py
python3 scripts/generalization.py base xy2 yx8 proof cpu128 gpu4 narrow ddr250 --jobs 24
python3 scripts/generalization_report.py
```

运行程序复核旧 RTL 的清单和参数，检查新点构建摘要，并检查每个 gem5 的运行时配置。通过的组合若输入摘要一致将复用。每个测试生成两端日志、结果 JSON、gem5 统计和 RTL 退出状态。硬件与固件摘要见各点 manifest.json 和每项结果的 stamp。
