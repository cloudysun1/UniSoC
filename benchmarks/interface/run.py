from pathlib import Path
import os,json,sys,concurrent.futures as cf
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'scripts'))
import generalization as g
from arch_check import sha, require
from generalization import rc
FW=ROOT/'out/interface/fw'
DEST=ROOT/'results/interface'
POINTS=['base','gpu4','narrow','proof']
EXTRA=['stages','affine','stride','boundary']
def run(job):
    p,w,tag,idx=job
    wl=dict(name=w,cpu_bin=FW/(w+'.bin'),gpu_bin=FW/'kernel.bin',max_cycles=600000) if w in EXTRA else g.workload(p,w)
    rc.LOGS_DIR=DEST/p/tag
    rc.LOGS_DIR.mkdir(exist_ok=True,parents=True)
    meta=g.read(g.DEST/p/'manifest.json')
    firmware={k:sha(wl[k]) for k in ('cpu_bin','gpu_bin') if wl[k]}
    if w not in EXTRA:
        require(firmware==g.read(g.DEST/p/'fast'/(w+'.json'))['stamp']['firmware'],w)
    if tag=='rtl':
        rc.RTL_BIN=Path(meta['rtl'])
        require(sha(rc.RTL_BIN)==meta['rtl_sha'],p)
        allowed=os.sched_getaffinity(0)
        group=set(range(4*idx,4*idx+4))
        if group<=allowed: os.sched_setaffinity(0,group)
        try: r=rc.run_rtl(wl,None)
        finally: os.sched_setaffinity(0,allowed)
    else:
        os.environ['SOC_MEMORY']='fast'
        os.environ['SOC_DDR_EGRESS']='shared' if tag=='after' else 'legacy'
        if os.getenv('IF_GEM5'): rc.GEM5_BIN=Path(os.environ['IF_GEM5'])
        point=g.point(p)
        if tag=='after':
            point=ROOT/'out/interface'/p
            require((point/'cmodel/popnet/libpopnet_soc.so').resolve()==ROOT/'out/interface/pop/libpopnet_soc.so',p)
        r=rc.run_gem5(wl,None,point)
        r['popnet_sha']=sha(point/'cmodel/popnet/libpopnet_soc.so')
    r.update(arch_id=meta['arch_id'],firmware=firmware)
    (rc.LOGS_DIR/(w+'.json')).write_text(json.dumps(r,indent=2)+'\n')
    print(p,w,tag,'pass' if r['passed'] else 'FAIL',flush=True)
    return r['passed']
if __name__=='__main__':
    os.chdir(ROOT)
    tag=sys.argv[1]
    tests=[(p,w) for w in EXTRA for p in POINTS if w not in ('stages','boundary') or p in ('base','narrow')]
    with cf.ProcessPoolExecutor(16) as pool:
        if not all(list(pool.map(run,[(p,w,tag,i) for i,(p,w) in enumerate(tests)]))):sys.exit(1)
