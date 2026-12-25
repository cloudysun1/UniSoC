"""After gating the candidate, check both modes against the frozen measurements."""
import os
from replay import g, ROOT, DEST, WORK, setup, rc, require, cf
from run import FW, POINTS, EXTRA
import itertools
def verify(test):
    p,w,mode=test
    if w in EXTRA:
        wl=dict(name=w,cpu_bin=FW/(w+'.bin'),gpu_bin=FW/'kernel.bin',max_cycles=600000)
        ref=g.read(DEST/p/('before' if mode=='legacy' else 'after')/(w+'.json'))
    else:
        wl=g.workload(p,w)
        ref=(g.read(g.DEST/p/'fast'/(w+'.json')) if mode=='legacy'
             else g.read(DEST/p/'after'/(w+'.json')))
    opt=ROOT/'out/interface'/p
    os.environ['SOC_DDR_EGRESS']=mode
    os.environ['SOC_MEMORY']='fast'
    rc.LOGS_DIR=opt/'verify'/mode
    rc.LOGS_DIR.mkdir(exist_ok=True,parents=True)
    if mode=='legacy' and p in ('base','narrow') and w in ('02_vortex_vecadd','mixed'):
        os.environ['SOC_TRAFFIC']=str(DEST/p/'traces'/(w+'.legacy.csv'))
    else:os.environ.pop('SOC_TRAFFIC',None)
    r=rc.run_gem5(wl,None,opt)
    require(r['passed'],r['log'])
    d={k:v for k,v in ref['metrics'].items() if k!='gem5_hostSeconds' and r['metrics'].get(k)!=v}
    require(not d,str((test,d)))
    return (p,w,mode,r['metrics'][g.ROI.get(w,'roi_cycles')])
if __name__=='__main__':
    import csv
    tests=list(itertools.product(g.POINTS,g.ROI,['shared','legacy']))
    tests+=list(itertools.product(POINTS,['affine','stride'],['shared','legacy']))
    for p in g.POINTS:setup(p)
    with cf.ProcessPoolExecutor(20) as pool:
        rows=list(pool.map(verify,tests))
    with (DEST/'modes.csv').open('w',newline='') as file:
        out=csv.writer(file);out.writerow(['point','test','mode','cycles']);out.writerows(rows)
    print('verified',len(rows))
