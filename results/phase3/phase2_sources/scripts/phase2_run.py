"""Run one CModel experiment, retaining the per-source traces and guest counters."""
import argparse
import concurrent.futures
import json
import os
from pathlib import Path
import subprocess
import time
import run_compare as rc

ROOT = rc.SOC_ROOT
OUT = ROOT/'results/phase2'


def run(wl, dest, cfg, mode, extra=()):
    name = wl['name']
    trace = dest/(name+'.csv')
    out = dest/(name+'_m5out')
    cmd = [rc.GEM5_BIN, '-d', out, cfg, '--memory', mode, '--cpu-bin', wl['cpu_bin'],
           '--max-cycles', str(wl['max_cycles']), *extra]
    if wl['gpu_bin']:
        cmd.extend(['--gpu-bin',wl['gpu_bin']])
    start = time.monotonic()
    log = dest/(name+'_gem5.log')
    with log.open('w') as f:
        subprocess.run(cmd, stdout=f, stderr=subprocess.STDOUT, check=True,
                       env=dict(os.environ, SOC_TRAFFIC=str(trace),
                                SOC_ORIGIN=str(dest/(name+'.origin.csv'))))
    raw = log.read_text()
    metrics = rc.parse_metrics(raw)
    if metrics.get('errors')!=0 or '[PASS] '+name not in raw or not trace.stat().st_size:
        raise RuntimeError(f'Failed run {log}')
    result = dict(extra=list(extra), metrics=metrics, wall_seconds=round(time.monotonic()-start,3), mode=mode,
                  stats=rc.parse_gem5_stats(out/'stats.txt'))
    (dest/(name+'.json')).write_text(json.dumps(result,indent=2)+'\n')
    print(dest.name, name, {k:x for k,x in metrics.items() if 'cycles' in k},flush=True)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('label',type=Path)
    ap.add_argument('--mode',choices=('fast','rtl'),default='fast')
    ap.add_argument('--variant',choices=('yx','shallow'))
    ap.add_argument('--only',nargs='+',choices=['01','02','03'],default=['01','02','03'])
    args = ap.parse_args()
    rc.check_network(True,False)
    rc.check_memory([args.mode],False)
    cfg = rc.GEM5_CFG
    dest = OUT/args.label
    dest.mkdir(exist_ok=True,parents=True)
    if args.variant:
        noc = json.loads((OUT/args.variant/'rtl/Constellation.json').read_text())
        base = rc.check_network(True,False)
        routing, depth = ('yx_dor',8) if args.variant=='yx' else ('xy_dor',2)
        if dict(base,routing=routing,router_fifo_depth=depth)!=noc:
            raise ValueError("Unsupported variant")
        cfg = dest/'variant.py'
        cfg.write_text(rc.GEM5_CFG.read_text().replace('arch.NOC_FIFO_DEPTH',str(noc['router_fifo_depth']))
                       .replace('arch.NOC_Y_FIRST',str(noc['routing']=='yx_dor')))
    with concurrent.futures.ThreadPoolExecutor(3) as pool:
        list(pool.map(lambda w:run(w,dest,cfg,args.mode),
                      [w for w in rc.WORKLOADS if w['name'][:2] in args.only]))


if __name__=='__main__':
    main()
