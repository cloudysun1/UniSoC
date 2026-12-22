# Phase 3　统一参数生成验证

[使用与复现](../../docs/phase3.md) · [架构与固件计数](summary.json) · [NoC 生成及静态检查](noc.json) · [Phase 2 基线](../phase2/report.md)

## 验证范围

|设计点|相对默认点的改动|检查内容|
|---|---|---|
|base|无|香山 Scala 参数检查，独立构建 CModel，运行 01、02、03。三项全程分别为 155,215、91,515、514,999 拍，41 项固件指标逐项复现 Phase 2|
|proof|ROB 192，L2 1 MiB，L3 16 MiB，Vortex 单核，YX 路由，FIFO 4，DDR4 命令队列深度 4|香山完整 RTL 生成，整机 Verilator 构建，CModel 运行 01、02、03，整机 RTL 运行 02|
|edge|LQ 96，SQ 32，L1I 与 L1D 各 32 KiB，8 Warp，每 Warp 8 线程，256 位路由载荷，4 VC，DDR4 分频 4|香山 Scala 参数检查，CModel 运行 02，计 83,517 拍。未构建整机 RTL|

三组 CModel 均通过功能和 gem5 实际配置检查。另在 2×2 Mesh 上组合 XY/YX、2/4 VC、每 VC 2/4/8 槽、256/396 位路由载荷。24 组均生成不同的 Constellation RTL 并通过 Verilator 静态检查。RC/VA 采用 auto，VC 从 2 变为 4 时还会拆开流水级。

## proof 点整机 VecAdd

两端使用同一架构 ID、CPU 固件和 GPU 内核，均通过 1,024 个结果的检查。表中周期来自固件，误差按 (CModel / RTL − 1) × 100% 计算。仿真器退出时间包含额外开销。

|指标|CModel|整机 RTL|误差|
|---|---:|---:|---:|
|GPU 设备周期|27,979|27,794|+0.67%|
|卸载窗口|30,962|32,064|−3.44%|
|固件全程|90,564|93,951|−3.61%|
|GPU NoC 阻塞周期|3,727|3,462|+7.65%|

该点验证了联合改变四个组件后可以得到可运行的两端实现。多个参数一起改变，不能把差异归因于某一组件。这个点同样不足以评估跨架构排序、并发精度或泛化误差。测试中保留了 Phase 2 的校准机制和系数。

## 复核

在现有工作区执行以下命令。重新执行配对仿真会更新该点的日志。

```bash
source scripts/env.sh
make phase3-check
make point ARGS="--out out/phase3/proof --verify both --run 02"
python3 scripts/phase3_report.py
sha256sum --quiet -c results/phase3/phase2_original.sha256
```

[配对数据](../../out/phase3/proof/results/02_vortex_vecadd.json) · [CModel 实际配置](../../out/phase3/proof/results/fast/02_vortex_vecadd_m5out/config.ini) · [香山生成配置](../../out/phase3/proof/out/xs/SocPointConfig.scala) · [RTL 固件输出](../../out/phase3/proof/results/rtl/02_vortex_vecadd_rtl.log)
