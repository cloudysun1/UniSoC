"""Measure the cache handoff window used by the GPU firmware."""
import argparse
import subprocess
from phase2_run import ROOT, OUT, rc, run
from phase2_rtl import capture

NAME = '09_flush_probe'
DEST = OUT/'handoff'
WORKLOAD = dict(rc.WORKLOADS[0],name=NAME,cpu_bin=rc.SW_BUILD/(NAME+'.bin'))


if __name__=='__main__':
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('model',choices=['rtl','fast','hybrid'])
    args=ap.parse_args()
    dest=DEST/args.model
    dest.mkdir(exist_ok=True,parents=True)
    if args.model=='rtl':
        subprocess.run(['make','-C',ROOT/'sw',WORKLOAD['cpu_bin']],check=True)
        capture(WORKLOAD,dest)
    else:
        if args.model=='fast':
            baseline = DEST/'unmodeled'
            baseline.mkdir(exist_ok=True)
            run(WORKLOAD,baseline,rc.GEM5_CFG,'fast',['--disable-cmo-service'])
        run(WORKLOAD,dest,rc.GEM5_CFG,'rtl' if args.model=='hybrid' else 'fast')
