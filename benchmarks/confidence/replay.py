"""Run a diagnostic replay in a fresh folder without changing primary results."""
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import argparse,tempfile,os
import run
from design import ROOT, DEST, OUT, sample

def replay(pair):
    p,w=pair.split('/')
    entry=next(e for e in sample(4) if e[0]['name']==p)
    t=next(t for t in run.firmware() if t['name']==w)
    stamp=run.validate(entry)
    keys=['roi_cycles','gpu_cycles','cpu_cycles','projection_cycles','offload_wall_cycles','check']
    for eng in ('fast','rtl'):
        original=run.read(DEST/p/eng/(w+'.json'))
        run.require(original['passed'] and stamp==original['signature']['stamp'],pair)
        run.require(run.test_job((p,stamp,t,eng))[-1],pair)
        repeat=run.read(run.DEST/p/eng/(w+'.json'))
        def values(r):
            return {k:r['metrics'][k] for k in keys if k in r['metrics']}
        run.require(values(original)==values(repeat) and original.get('outputs')==repeat.get('outputs'),(pair,eng))
        print(pair,eng,values(repeat),'reproduced',flush=True)

if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('pairs',nargs='+')
    args=parser.parse_args()
    os.chdir(ROOT)
    run.DEST=Path(tempfile.mkdtemp(dir=OUT,prefix='replay-'))
    (run.DEST/"firmware.json").write_bytes((DEST/"firmware.json").read_bytes())
    print(run.DEST,flush=True)
    # The Linux workers inherit the isolated output directory.
    import multiprocessing as mp
    with ProcessPoolExecutor(min(4,len(args.pairs)),mp_context=mp.get_context('fork')) as pool:
        list(pool.map(replay,args.pairs))
