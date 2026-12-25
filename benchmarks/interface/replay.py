"""Run paired points without modifying the frozen binaries, manifests or prior results."""
import itertools
from run import ROOT, DEST, g, rc, sha, require, EXTRA
import os, sys, json
import concurrent.futures as cf
from arch_check import effective
WORK=ROOT/'out/interface'
def setup(p):
    local=WORK/p
    for f in ['cmodel/configs','cmodel/gem5_ext','rtl/memory','out/memory/base/libddr_fast.so','cmodel/popnet/libpopnet_soc.so']:
        path=local/f
        path.parent.mkdir(exist_ok=True,parents=True)
        target=WORK/'pop/libpopnet_soc.so' if 'popnet' in f else g.point(p)/f
        if not path.is_symlink():path.symlink_to(target)
        require(path.resolve(strict=True)==target.resolve(strict=True),f)
def job(args):
    idx,(p,w,tag)=args
    archived=g.read(g.DEST/p/'manifest.json')
    wl=g.workload(p,w)
    if tag in ['sync_rtl','sync_before','sync_after']:
        wl['cpu_bin']=WORK/'sync'/(w+'.bin')
    elif w in EXTRA:
        raise ValueError(w)
    ref=g.read(g.DEST/p/'fast'/(w+'.json'))
    fw={k:sha(wl[k]) for k in ('cpu_bin','gpu_bin') if wl[k]}
    require(fw.get('gpu_bin')==ref['stamp']['firmware'].get('gpu_bin'),w)
    if tag=='after': require(fw==ref['stamp']['firmware'],w)
    rc.LOGS_DIR=DEST/p/tag
    rc.LOGS_DIR.mkdir(exist_ok=True,parents=True)
    if tag=='sync_rtl':
        rc.RTL_BIN=Path(archived['rtl'])
        require(sha(rc.RTL_BIN)==archived['rtl_sha'],p)
        prev=os.sched_getaffinity(0)
        group=set(range(idx*4,idx*4+4))
        if group<=prev:os.sched_setaffinity(0,group)
        try:r=rc.run_rtl(wl,None)
        finally:os.sched_setaffinity(0,prev)
    else:
        os.environ['SOC_MEMORY']='fast'
        os.environ['SOC_DDR_EGRESS']='legacy' if tag=='sync_before' else 'shared'
        if tag=='after' and p in ('base','narrow') and w in ['mixed','02_vortex_vecadd']:
            os.environ['SOC_TRAFFIC']=str(rc.LOGS_DIR/(w+'.csv'))
        else:os.environ.pop('SOC_TRAFFIC',None)
        point=g.point(p) if tag=='sync_before' else WORK/p
        r=rc.run_gem5(wl,None,point)
        if r['passed']:effective(point,archived['cfg'],rc.LOGS_DIR/(w+'_m5out/config.ini'))
        r['popnet_sha']=sha(point/'cmodel/popnet/libpopnet_soc.so')
    r.update(arch_id=archived['arch_id'],firmware=fw)
    (rc.LOGS_DIR/(w+'.json')).write_text(json.dumps(r,indent=2)+'\n')
    print(tag,p,w,r['passed'],r['metrics'].get(g.ROI[w]),flush=True)
    return r['passed']
if __name__=='__main__':
    os.chdir(ROOT)
    modes=sys.argv[1].split(',')
    pts=sys.argv[2].split(',') if len(sys.argv)>2 else g.POINTS
    tasks=sys.argv[3:] or list(g.ROI)
    for p in pts:setup(p)
    with cf.ProcessPoolExecutor(24) as pool:
        if not all(list(pool.map(job,enumerate(itertools.product(pts,tasks,modes))))):sys.exit(1)
