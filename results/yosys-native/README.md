# Linux 原生综合验证

在 SoC 根目录中执行。当前使用项目独立的 conda-forge Linux x86-64 环境。原生版自报 0.72+，YoWASP 自报 0.72，两者的构建提交不同。脚本优先使用原生版，缺失时回退 YoWASP。此次直接综合已有 RTL，未覆盖历史校准报告。

|输入与流程|工具|墙钟秒数|峰值 RSS (KiB)|结果|
|---|---|---:|---:|---|
|LiteDDR4 通用综合|原生|10.79|185104|[48,734 cells](synthesis.txt)|
|LiteDDR4 通用综合|YoWASP|37.45|274432|[48,734 cells](wasm-ddr.txt)|
|LiteDDR4 UltraScale+ 资源估算|原生|13.08|178700|[2,417 LCs](xcup.txt)|
|默认 2×2 Constellation_NoC 通用综合|原生|22.36|410368|[106,157 cells](noc.txt)|

单次实测，部分任务并行。原生版内存计时包含脚本开销，YoWASP 直接计时 Yosys 命令。通用单元数不表示特定工艺面积。网络只含生成的网络核心。控制器只含 AXI 到 DFI 路径。结构检查不能验证功能等价、时序收敛或整个 SoC 的可综合性。

## 在缺少原生环境时安装

```bash
MAMBA_ROOT_PREFIX="$PWD/tools/micromamba_root" tools/bin/micromamba create --no-rc -y -p "$PWD/tools/yosys-native" --override-channels -c conda-forge 'yosys=0.72'
```

## 重测

```bash
source scripts/env.sh
yosys -V
export SYNTH_REPORT_DIR=out/yosys-recheck
/usr/bin/time -f '%e %M' bash scripts/synth_memory.sh generic
/usr/bin/time -f '%e %M' bash scripts/synth_memory.sh xcup
/usr/bin/time -f '%e %M' yosys -Q -p 'read_slang --top Constellation_NoC -DSYNTHESIS rtl/constellation/Constellation.sv; synth -top Constellation_NoC; check -assert; stat'
PYTHONPATH="$PWD/tools/yosys-py" /usr/bin/time -f '%e %M' tools/yosys-py/bin/yowasp-yosys -Q -p 'read_verilog rtl/memory/LiteDDR4.v; hierarchy -check -top LiteDDR4; synth -top LiteDDR4; check -assert; stat'
```
