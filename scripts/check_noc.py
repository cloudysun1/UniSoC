"""Build and compare the two live fabrics using identical offered traffic."""
from pathlib import Path
import argparse
import csv
import subprocess
import sys

from gen_soc_config import resolve, validate_noc, combined_rcva

ROOT = Path(__file__).resolve().parents[1]
RESULTS = ROOT/'results/noc_calibration'


def check(noc, variant):
    validate_noc(noc)
    routing, depth, vcs = noc['routing'], noc['router_fifo_depth'], noc['virtual_channels']
    bits = noc["router_payload_bits"]
    split = vcs == 2 and not combined_rcva(noc)
    name = f"{routing}_{depth}_{vcs}"
    if bits != 396:
        name += f"_{bits}b"
    if split:
        name += "_split"
    x,y = noc['cols'],noc['rows']
    if (x,y)!=(2,2):
        name += f"_{x}x{y}"
    run = [sys.executable, 'scripts/build_constellation.py']
    folder = ROOT/'out/noc'
    top = ROOT/'rtl/constellation/Constellation.sv'
    if variant:
        folder /= name
        top = folder/'Constellation.sv'
        run.extend(['--variant',routing,str(depth),str(vcs)])
        run.extend(['--shape',str(x),str(y)])
        if bits != 396:
            run.extend(['--bits', str(bits)])
        if split:
            run.append('--split-rcva')
    obj = folder/'paired'
    with (ROOT/'out/noc'/(name+'.build.log')).open('w') as log:
        subprocess.run(run, cwd=ROOT, stdout=log, stderr=subprocess.STDOUT, check=True)
        subprocess.run(['make','-C','benchmarks/noc/paired',f'TOP={top}',f'OBJ={obj}',f'LIB={ROOT}/out/popnet/sweep'],
                       cwd=ROOT, stdout=log, stderr=subprocess.STDOUT, check=True)
    result = subprocess.check_output([obj/'check', str(depth), str(vcs),
                                      str(int(routing=='yx_dor')),str(bits),str(int(combined_rcva(noc))),str(x),str(y)], text=True)
    rows = list(csv.DictReader(result.splitlines()))
    if len(rows) != 18:
        raise RuntimeError(f"Incomplete paired run for {name}")
    (RESULTS/(name+'.csv')).write_text(result)
    changed = sum(int(r['delivery_mismatch']) for r in rows)
    injected = sum(int(r['inject_mismatch']) for r in rows)
    total = sum(int(r['flits']) for r in rows)
    print(f'{name}  {total} flits, injection differences {injected}, delivery differences {changed}',flush=True)
    if (changed or injected or any(r['rtl_stalls']!=r['popnet_stalls'] for r in rows)):
        raise RuntimeError(f"Cycle mismatch for {name}")

    by_name = {r['case']:r for r in rows}
    return (f"| [{name}]({name}.csv) | {total} | {injected} | {changed} | "
            f"{by_name['req04']['rtl_latency']} | {by_name['hotspot']['rtl_last']} | "
            f"{by_name['sink_blocked']['rtl_stalls']} |")


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--sweep',action='store_true')
    args=parser.parse_args()
    RESULTS.mkdir(parents=True,exist_ok=True)
    (ROOT/'out/noc').mkdir(exist_ok=True,parents=True)
    config = resolve(ROOT/'configs/soc_arch.yaml')['noc']
    subprocess.run(['make','-j8','-C','cmodel/popnet','OBJ='+str(ROOT/'out/popnet/sweep'),
                    'LIB='+str(ROOT/'out/popnet/sweep/libpopnet_soc.so')],cwd=ROOT,check=True)
    if config['topology'] in ('torus','crossbar') or config['virtual_channels']==3:
        # Keep specialized fabrics out of the legacy shared sweep library.
        from arch_point import check_fabric
        from gen_soc_config import prepare
        from arch_schema import digest
        cfg = resolve(ROOT/'configs/soc_arch.yaml')
        point = ROOT/'out/points'/digest(cfg)
        prepare(cfg,point)
        check_fabric(point,cfg)
        results = []
    else:
        results = [check(config,False)]
    if args.sweep:
        points = [
            ('yx_dor',4,2,396), ('xy_dor',2,2,396), ('xy_dor',8,4,396),
            ('yx_dor',4,4,396), ('xy_dor',4,6,396), ('yx_dor',8,8,396),
            ('xy_dor',8,2,128), ('xy_dor',8,2,256), ('xy_dor',8,2,512),
            ('yx_dor',4,4,64),
        ]
        base = dict(config, topology="mesh", cols=2, rows=2, routing="xy_dor",
                    router_fifo_depth=8, virtual_channels=2, router_payload_bits=396,
                    combine_rcva="auto")
        for routing, depth, vcs, bits in points:
            results.append(check(dict(base, routing=routing, router_fifo_depth=depth,
                                      virtual_channels=vcs, router_payload_bits=bits), True))
        results.append(check(dict(base,combine_rcva=False), True))
        for x,y in [(3,2),(4,1),(2,4),(8,1)]:
            results.append(check(dict(base,topology="line" if y==1 else "mesh",cols=x,rows=y),True))
        results.append(check(dict(base,cols=4,routing="yx_dor",virtual_channels=4,
                                  router_payload_bits=128),True))
        results.append(check(dict(base,router_fifo_depth=1),True))
        results.append(check(dict(base,rows=3,routing="yx_dor",virtual_channels=6,
                                  router_fifo_depth=3),True))
        results.append(check(dict(base,topology="line",cols=5,rows=1,virtual_channels=4,
                                  router_fifo_depth=2),True))
        (RESULTS/'network.md').write_text("\n".join([
            "# Constellation RTL 与嵌入式 PopNet 逐 flit 校验", "",
            "首行为当前配置。文件名依次标记路由、每 VC 深度、VC 总数、可选位宽、流水线与列×行。缺省为 396 位、自动合并 RC/VA、2×2。每点 18 条流量轨迹。",
            "", "后 3 列分别是 CPU 到 DRAM 的空载单 flit 延迟、双源热点最后交付周期（从 0 开始）、出口周期性阻塞时的入口阻塞端口周期之和。完整两端数值见各点 CSV。", "",
            "| 配置 | 终端 flit | 注入周期不同 | 交付周期不同 | 空载延迟 | 热点完成 | 阻塞 |",
            "|---|---:|---:|---:|---:|---:|---:|", *results, ""]))
