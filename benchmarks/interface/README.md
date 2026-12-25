# GPU 卸载计时与 DDR 出口验证

[原定验证约定](PLAN.md)和[实验报告](../../results/interface/report.md)分别记录拟合边界和实测数据。

## 如何选择

正式的 CPU 固件已在 GPU 卸载窗口两端使用 `soc_io_rdcycle()`。它在读周期前加 `fence iorw, iorw` 与编译器内存屏障。这是为本平台两种 CPU 实现验证过的做法。独立指令测试仍使用原始 `soc_rdcycle()`。更改计时固件后，必须让 CModel 与 RTL 使用同一份新 CPU 镜像。不要拿旧 RTL 周期配新固件。

PopNet 的 `SOC_DDR_EGRESS` 只影响 CModel 的串行化网络端点。默认 `legacy` 保留原来分离的暂存位置。设置 `SOC_DDR_EGRESS=shared` 可在 CModel 测试进程内开启共用出口槽，前提是已从当前源码重编 PopNet。396 位及更宽路由链路的这两种模式等价。模式不影响 RTL 构建，不属于硬件设计空间。切换模式时使用独立输出目录。旧工作区缓存的动态库没有此开关。

## 复现实验

命令从仓库根目录执行，依赖本工作区冻结的上一轮 8 个设计点、固件和 RTL 仿真器。旧固件在 `out/generalization/fw` 与原设计点目录下，参考记录在 `results/generalization`。请保留这些目录，直接用以下脚本构建本轮新镜像。脚本会重新生成对应的本轮结果，与上轮分开存放。宿主机并行度只影响耗时。

```bash
source scripts/env.sh
bash benchmarks/interface/network.sh
python3 benchmarks/interface/build.py
python3 benchmarks/interface/run.py before
python3 benchmarks/interface/run.py rtl
python3 benchmarks/interface/replay.py after
python3 benchmarks/interface/run.py after
python3 benchmarks/interface/verify.py
python3 benchmarks/interface/sync.py
python3 benchmarks/interface/report.py
```

独立验证 NoC 时，先用旧适配器和新适配器重放相同的 256 位外接出口流量。旧版本通过已冻结的动态库载入。独立流量还会测试 64、128、396、512 位。可用以下命令补充整机轨迹和网络逐拍比对。这些检查会用到已编译的 Verilator 对象及 Phase 2 的被动采样程序。

```bash
bash benchmarks/interface/traffic.sh
python3 benchmarks/interface/flows.py
bash benchmarks/noc/attribution/build.sh
python3 benchmarks/interface/live.py
```

`flows.csv` 的窗口从 GPU 第一笔 DRAM 请求注入到其最后一个响应。I、M、D 分别为网络入口、DDR 端 AXI 接收与数据返回，延迟单位是 SoC 周期。这里的方向切换次数来自 DDR 接收顺序。P 表示控制寄存器访问，求 DRAM 统计时排除。即使操作、地址和长度的多重集相同，时序和顺序也可能不同。

`freeze.sha256` 保留首次查看留出组前的文件摘要。之后给相同的共用槽机制加了运行时开关。历史源码和动态库在 `out/interface/frozen.cc` 和 `out/interface/frozen.so`，最终模式的等价性由 `verify.py` 对 64 组 × 2 模式的全部仿真指标检查，忽略宿主机耗时。
