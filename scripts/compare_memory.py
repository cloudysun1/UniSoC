"""Compare the fast, hybrid and full RTL systems on the same firmware."""
import argparse
import hashlib
import json
import os
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import run_compare as rc

ENGINES = {'fast': 'fast', 'hybrid': 'rtl', 'rtl': None}
LIBS = {label:rc.SOC_ROOT/f'out/memory/base/libddr_{mode}.so'
        for label,mode in ENGINES.items() if mode}
KEYS = [
    ('mmio_64reads_cycles','seq_32k_wr_cycles','seq_32k_rd_cycles','dram_528_chase_cycles',
     'total_soc_cycles','total_dram_rd_reqs','total_dram_wr_reqs'),
    ('gpu_cycles','offload_wall_cycles','total_soc_cycles','gpu_dram_rd_reqs','gpu_dram_wr_reqs'),
    ('solo_gpu_cycles','concurrent_gpu_cycles','cpu_stream_cycles','concurrent_total_cycles',
     'total_soc_cycles','conc_dram_rd_reqs','conc_dram_wr_reqs','conc_noc_stall_cycles'),
]


def run_one(wl, label, collect):
    path = rc.LOGS_DIR / (wl['name']+'.json')
    if not collect:
        runner = rc.run_rtl if label=='rtl' else rc.run_gem5
        data = runner(wl, None)
        path.write_text(json.dumps(data, indent=2)+'\n')
    data = json.loads(path.read_text())
    log = Path(data['log'])
    inputs = [wl['cpu_bin'],rc.SOC_ROOT/'rtl/memory/config.json']
    if wl['gpu_bin']:
        inputs.append(wl['gpu_bin'])
    if label=='rtl':
        inputs.append(rc.RTL_BIN)
    else:
        inputs.extend([LIBS[label],rc.GEM5_BIN,rc.GEM5_CFG,rc.SOC_ROOT/'cmodel/popnet/libpopnet_soc.so',
                       rc.SOC_ROOT/'cmodel/gem5_ext/vortex_simx/libvortex_soc_simx.so'])
    if log.parent != rc.LOGS_DIR or any(i.stat().st_mtime>log.stat().st_mtime for i in inputs):
        raise RuntimeError(f'Stale log {log}. Rerun the comparison.')
    raw = log.read_text()
    if label!='rtl':
        signature = hashlib.sha256(inputs[1].read_bytes()).hexdigest()
        if f'DDR4 controller: {LIBS[label]}, signature={signature}' not in raw:
            raise RuntimeError(f'Wrong memory engine in {path}')
    metrics = rc.parse_metrics(raw)
    if (not data['passed'] or data['workload']!=wl['name'] or data['returncode']
        or '[PASS] '+wl['name'] not in raw or metrics.get('errors')!=0
        or any(data['metrics'].get(k)!=v for k,v in metrics.items())
        or (label=='rtl' and (not data['metrics']['rtl_exited'] or data['metrics']['rtl_exit_code']))):
        raise RuntimeError(f'Failed verification in {log}')
    print(f"{label} {wl['name']} PASS in {data['wall_seconds']}s", flush=True)
    return data


def diff(x,y):
    return f'{(x/y-1)*100:+.3f}%' if y else '—'


def report(summary):
    lines = ['# 共享 DDR4 整机对照','',
        '三种模式使用相同固件。快速模式采用 Ramulator 2 和自建的 LiteDRAM 调度模型，混合模式将同一个 LiteDRAM RTL 控制器嵌入 XS-GEM5。整机 RTL 使用香山、Vortex、Constellation 和 LiteDRAM。三者都以仿真存储阵列保存数据。','',
        '误差按（模型值 / 整机 RTL 值 − 1）计算。最后一列单独比较两种 CModel，衡量替换控制器模型带来的差异。计数器以固件测量窗口为准。','',
        '|固件|功能检查|快速耗时 s|混合耗时 s|RTL 耗时 s|RTL 耗时 / 快速耗时|',
        '|---|---|---:|---:|---:|---:|']
    for name, runs in summary.items():
        a,b,r = [runs[k]['wall_seconds'] for k in ENGINES]
        lines.append(f'|{name}|三端 PASS，errors=0|{a}|{b}|{r}|{r/a:.1f}×|')
    lines.extend(['','同一模式的三个测试并行执行，耗时包含进程启动，单次测量受服务器负载影响。'])
    for (name, runs), keys in zip(summary.items(),KEYS):
        lines.extend(['',f'## {name}','','|指标|快速|混合|整机 RTL|快速误差|混合误差|快速相对混合|',
                      '|---|---:|---:|---:|---:|---:|---:|'])
        for key in keys:
            a,b,r = [runs[k]['metrics'][key] for k in ENGINES]
            lines.append(f'|{key}|{a}|{b}|{r}|{diff(a,r)}|{diff(b,r)}|{diff(a,b)}|')
    lines.extend(['','[完整指标](comparison_summary.json) · [架构配置](soc_arch.yaml) · [构建产物摘要](sha256.txt)',''])
    (rc.RESULTS_DIR/'comparison_report.md').write_text('\n'.join(lines))


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--output', type=Path, default=rc.SOC_ROOT/'results/memory_calibration')
    ap.add_argument('--collect', action='store_true', help='Verify and aggregate a completed run')
    args = ap.parse_args()
    rc.RESULTS_DIR = args.output.resolve()
    rc.check_network(True, True)
    rc.check_memory(['fast','rtl'],True)
    summary = {w['name']:{} for w in rc.WORKLOADS}
    for label, mode in ENGINES.items():
        rc.LOGS_DIR = rc.RESULTS_DIR / label
        rc.LOGS_DIR.mkdir(exist_ok=True,parents=True)
        if mode:
            os.environ['SOC_MEMORY'] = mode
        with ThreadPoolExecutor(3) as pool:
            results = pool.map(lambda w:run_one(w,label,args.collect),rc.WORKLOADS)
            for result in results:
                summary[result['workload']][label] = result
    report(summary)
    (rc.RESULTS_DIR/'comparison_summary.json').write_text(json.dumps(summary,indent=2)+'\n')
    rc.save_baseline(summary, list(LIBS.values())+[
        'scripts/compare_memory.py','scripts/run_compare.py','scripts/memory_points.py',
        'scripts/check_memory.py','benchmarks/memory/check.cc','scripts/synth_memory.sh',
        'configs/memory_dependencies.json','rtl/sim/Makefile','rtl/sim/sim_main.cpp'],
                     paired=False)


if __name__=='__main__':
    main()
