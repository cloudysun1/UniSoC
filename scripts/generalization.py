"""Frozen paired evaluation on identical firmware. Run under scripts/env.sh."""
import argparse
import concurrent.futures as cf
import json
import os
from pathlib import Path
import sys

import arch_check as check
from arch_archive import verify_phase2
from arch_point import verify
from arch_schema import digest
import run_compare as rc

ROOT=rc.SOC_ROOT
OUT=ROOT/'out/generalization'
DEST=ROOT/'results/generalization'
POINTS=['base','xy2','yx8','proof','cpu128','gpu4','narrow','ddr250']
OLD=POINTS[:4]
ROI={'03_hetero_concurrent':'concurrent_total_cycles','key8':'projection_cycles',
     'mixed':'roi_cycles','chase':'roi_cycles','gemm':'roi_cycles','gather':'roi_cycles',
     '02_vortex_vecadd':'offload_wall_cycles'}
NEW=['chase','gemm','gather','mixed','key8']
ARCHIVE={'base':ROOT/'rtl/sim','xy2':ROOT/'out/phase2/shallow','yx8':ROOT/'out/phase2/yx'}

def point(p):
    local=OUT/p
    if p in ['base','proof'] and not local.exists():
        return ROOT/'out/rank-check-hsjo1i'/p
    return local

def read(path):
    return json.loads(path.read_text())

def validate(p):
    d=point(p)
    cfg=read(d/'configs/resolved.json')
    local_rtl=(d/'configs/rtl.json').is_file()
    verify(d,cfg,True,local_rtl or p not in OLD)
    rtl=d/'rtl/sim'
    if p in ARCHIVE and not local_rtl:
        rtl=ARCHIVE[p]
        base=read(ROOT/'configs/resolved.json')
        fabric={'xy2':'shallow','yx8':'yx'}.get(p)
        if fabric:
            base['noc']=read(ROOT/'results/phase2'/fabric/'rtl/Constellation.json')
        assert cfg==base
        check.check_flags(rtl/'obj_dir/Vsoc_top__verFiles.dat',cfg)
        manifest={s.split()[1]:s.split()[0] for s in (ROOT/'results/phase3/phase2_original.sha256').read_text().splitlines()}
        binary=rtl/'obj_dir/Vsoc_top'
        assert check.sha(binary)==manifest[str(binary.relative_to(ROOT))]
    if p=='proof' and not local_rtl:
        old=ROOT/'out/phase3/proof'
        verify(old,cfg,False,True)
        rtl=old/'rtl/sim'
    assert (d/'sw/include/soc_mmap.h').read_bytes()==(OUT/'xy2/sw/include/soc_mmap.h').read_bytes()
    exe=rtl/'obj_dir/Vsoc_top'
    return dict(point=p,arch_id=digest(cfg),rtl=str(exe),rtl_sha=check.sha(exe),
                fast_sha=check.sha(d/'configs/fast.json'),cfg=cfg)

def workload(p,name):
    if name not in NEW:
        w=next(dict(w) for w in rc.WORKLOADS if w['name']==name)
        for key in ['cpu_bin','gpu_bin']:
            w[key]=point(p)/'sw/build'/w[key].name
        return w
    k='gather' if name=='mixed' else name
    return dict(name=name,cpu_bin=OUT/'fw'/(name+'.bin'),
                gpu_bin=None if name=='chase' else OUT/'fw'/(k+'_kernel.bin'),max_cycles=1800000)

def execute(meta,name,engine):
    p=meta['point']
    w=workload(p,name)
    keys={key:check.sha(w[key]) for key in ('cpu_bin','gpu_bin') if w[key]}
    rc.LOGS_DIR=DEST/p/engine
    rc.LOGS_DIR.mkdir(exist_ok=True,parents=True)
    target=rc.LOGS_DIR/(name+'.json')
    stamp={**{k:v for k,v in meta.items() if k!='cfg'},'firmware':keys}
    if target.exists():
        previous=read(target)
        if previous['stamp']!=stamp:
            raise RuntimeError(f'Input changed for {target}, use a new result directory')
        if previous['passed']:
            return p,name,engine,'cached'
    os.environ['SOC_MEMORY']='fast'
    if engine=='fast':
        result=rc.run_gem5(w,None,point(p))
        if result['passed']:
            check.effective(point(p),meta['cfg'],rc.LOGS_DIR/(name+'_m5out')/'config.ini')
    else:
        rc.RTL_BIN=Path(meta['rtl'])
        # Optional host scheduling only. Keep the four Verilator threads on
        # one L3 domain on the EPYC server, then restore the worker's mask.
        affinity=OUT/'affinity.json'
        allowed=os.sched_getaffinity(0)
        assigned=read(affinity).get(p,{}).get(name,[]) if affinity.exists() else []
        try:
            if assigned and set(assigned)<=allowed:
                os.sched_setaffinity(0,assigned)
            result=rc.run_rtl(w,None)
            result['host_cpus']=sorted(os.sched_getaffinity(0)) if assigned else None
        finally:
            if assigned:
                os.sched_setaffinity(0,allowed)
    result['stamp']=stamp
    target.write_text(json.dumps(result,indent=2)+'\n')
    if not result['passed'] or not result['metrics'].get(ROI[name]):
        raise RuntimeError(result['log'])
    return p,name,engine,result['metrics'][ROI[name]]

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('points',nargs='+',choices=POINTS)
    ap.add_argument('--workloads',nargs='+',choices=list(ROI),default=list(ROI))
    ap.add_argument('--jobs',type=int,default=20)
    args=ap.parse_args()
    os.chdir(ROOT)
    if any(p in ARCHIVE and not (point(p)/'configs/rtl.json').exists() for p in args.points):
        verify_phase2()
    points=[validate(p) for p in args.points]
    for item in points:
        folder=DEST/item['point']
        folder.mkdir(parents=True,exist_ok=True)
        (folder/'manifest.json').write_text(json.dumps(item,indent=2)+'\n')
    errors=[]
    # Processes isolate run_compare's global paths. Each Verilated SoC uses four threads.
    with cf.ProcessPoolExecutor(max_workers=args.jobs) as pool:
        futures=[pool.submit(execute,m,n,e) for e in ['fast','rtl'] for n in args.workloads for m in points]
        for fut in cf.as_completed(futures):
            try:
                print(*fut.result(),flush=True)
            except Exception as error:
                print('FAIL',repr(error),flush=True)
                errors.append(error)
    if errors:
        sys.exit(f'{len(errors)} failures')
if __name__=='__main__':
    main()
