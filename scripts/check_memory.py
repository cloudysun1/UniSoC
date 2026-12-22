"""Check the two memory engines against a byte scoreboard and each other."""
import argparse
import csv
import io
import json
import itertools
import statistics
from pathlib import Path
import subprocess
from concurrent.futures import ThreadPoolExecutor

from memory_points import ROOT, POINTS, generate, configuration, build

WORK = ROOT / 'out/memory'
MIXED = {'mix25','mix50','mix75','cpu_gpu','dual_pressure','backpressure',
         'bursty','long_burst','fixed','wrap','narrow'}


def test_point(name):
    wd = WORK / name
    build(name, 'all')
    with (wd / 'check.log').open('w') as log:
        output = subprocess.check_output(
            [WORK/'check', wd/'libddr_rtl.so', wd/'libddr_fast.so'], stderr=log, text=True)
    rows = list(csv.DictReader(io.StringIO(output)))
    if len(rows)!=24 or len({r['case'] for r in rows})!=24:
        raise RuntimeError(f'Incomplete memory suite at {name}')
    for row in rows:
        row['point'] = name
        row['holdout'] = int(name.startswith('hold_'))
        errors = []
        for key in ('cycles', 'latency', 'bytes_per_cycle', 'steady', 'cpu', 'gpu'):
            if row['rtl_'+key]:
                errors.append(abs(float(row['fast_'+key])/float(row['rtl_'+key])-1)*100)
        row['limit_pct'] = 10 if row['case'] in MIXED else 5
        row['worst_pct'] = max(errors)
        row['passed'] = int(max(errors) <= row['limit_pct'])
    return rows


def ranking(sets, configs, dest):
    # Compare in seconds across operating clocks, including every holdout.
    results = []
    for group in zip(*sets):
        for key in ('latency', 'bytes_per_cycle'):
            def value(row, engine):
                hz = configs[row['point']]['freq']
                x = float(row[engine+'_'+key])
                return x/hz if key=='latency' else x*hz

            def order(a, b, engine):
                x,y = value(a,engine),value(b,engine)
                if abs(x-y) <= 1e-9 * max(x,y):
                    return 0
                return 1 if x>y else -1

            pairs = [(order(a,b,'rtl'),order(a,b,'fast')) for a,b in itertools.combinations(group,2)]
            results.append(dict(case=group[0]['case'],metric=key,
                agree=sum(x==y!=0 for x,y in pairs),
                both_tied=sum(x==y==0 for x,y in pairs),
                tie_difference=sum((x==0)!=(y==0) for x,y in pairs),
                inversions=sum(x*y<0 for x,y in pairs)))
    with (dest/'ranking.csv').open('w') as f:
        writer = csv.DictWriter(f, fieldnames=results[0].keys())
        writer.writeheader()
        writer.writerows(results)
    totals = {key:sum(r[key] for r in results) for key in ('agree','both_tied','tie_difference','inversions')}
    return ['', '## 跨配置排序', '',
        f"每组流量下，按真实时钟将延迟换算为秒，吞吐量换算为 B/s，分别对配置两两比较。"
        f"相对差不超过 1e-9 计为并列。严格同序 {totals['agree']} 对，"
        f"双方并列 {totals['both_tied']} 对，单方并列 {totals['tie_difference']} 对，"
        f"逆序 {totals['inversions']} 对。[分类结果](ranking.csv)"]


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--sweep', action='store_true')
    ap.add_argument('--output', type=Path, default=ROOT/'results/memory_calibration')
    args = ap.parse_args()
    points = POINTS if args.sweep else {'base':{}}
    dest = args.output / ('sweep' if args.sweep else 'single')
    dest.mkdir(parents=True, exist_ok=True)
    WORK.mkdir(parents=True, exist_ok=True)
    subprocess.run(['g++','-std=c++17','-O2','-I'+str(ROOT/'cmodel/gem5_ext/soc_noc'),
                    ROOT/'benchmarks/memory/check.cc','-ldl','-o',WORK/'check'], check=True)
    configs = {}
    for name, override in points.items():
        src = ROOT/'rtl/memory' if name=='base' else WORK/name/'src'
        configs[name] = generate(dict(configuration(), **override), src)
    with ThreadPoolExecutor(5) as pool:
        sets = list(pool.map(test_point, points))
    with (dest/'speed.csv').open('w') as out:
        subprocess.run([WORK/'check', WORK/'base/libddr_rtl.so', WORK/'base/libddr_fast.so',
                        '--speed'], stdout=out, check=True)
    (dest/'configs.json').write_text(json.dumps(configs, indent=2,sort_keys=True)+'\n')
    with (dest/'metrics.csv').open('w') as f:
        writer = csv.DictWriter(f, fieldnames=sets[0][0].keys())
        writer.writeheader()
        for rows in sets:
            writer.writerows(rows)
    lines = ['# 独立内存校准', '',
        'RTL 为基准。周期以控制器时钟计，延迟从地址握手到最后一个响应握手。吞吐量以 AXI 总线字节计，含启动和排空。顺序流另测中间 75% 的稳态吞吐。双源按 CPU 和 GPU 分别检查平均延迟。', '',
        '每个配置另执行同址读受阻期间的掩码写及重读。数据、ID、末拍或响应稳定性错误会终止测试。单向流量误差上限 5%，混合流量 10%。最差误差取各项相对误差绝对值的最大值。', '',
        '|配置|用途|通过|请求数|接收与完成时刻完全一致的用例|DFI 命令类型与周期完全一致的用例|最差误差|',
        '|---|---|---:|---:|---:|---:|---:|']
    diffs = []
    for name, rows in zip(points, sets):
        exact = sum(r['admission_diff']==r['response_diff']=='0' for r in rows)
        cmd = sum(int(r['commands_equal']) for r in rows)
        passed = sum(r['passed'] for r in rows)
        use = '留出' if rows[0]['holdout'] else '校准'
        lines.append(f"|{name}|{use}|{passed}/{len(rows)}|{sum(int(r['tx']) for r in rows)}|"
                     f"{exact}|{cmd}|{max(r['worst_pct'] for r in rows):.5f}%|")
        for r in rows:
            if any(r[k]!='0' for k in ('admission_diff','response_diff')) or r['commands_equal']=='0':
                diffs.append(f"- {name} / {r['case']} 的 RTL 与快速模型分别用时 {r['rtl_cycles']} 和 "
                             f"{r['fast_cycles']} 拍，接收和完成时刻不同的事务分别有 {r['admission_diff']} 和 "
                             f"{r['response_diff']} 笔。")
    lines.extend(['','[配置](configs.json) · [原始逐项指标](metrics.csv)', ''] + diffs)
    if args.sweep:
        lines.extend(ranking(sets, configs, dest))
    with (dest/'speed.csv').open() as f:
        speed = list(csv.DictReader(f))
    rates = [statistics.median(float(r['cycles_per_second']) for r in speed if r['engine']==engine)
             for engine in ('fast','rtl')]
    lines.extend(['','## 独立控制器速度','',
                  f'当前主配置连续提交 65,536 笔单拍读。五轮中位数为快速模型 {rates[0]/1e6:.2f} Mcycle/s、'
                  f'Verilated 控制器 {rates[1]/1e6:.2f} Mcycle/s，速度比 {rates[0]/rates[1]:.1f}×。'
                  '不包括初始化和整机开销。[原始计时](speed.csv)',''])
    report = '\n'.join(lines)+'\n'
    print(report)
    (dest/'memory.md').write_text(report)
    if not all(r['passed'] for rows in sets for r in rows):
        raise SystemExit('Memory error limit exceeded')


if __name__=='__main__':
    main()
