"""Substitute one subsystem in isolated gem5 directories. No parameter changes."""
from pathlib import Path
import concurrent.futures as cf
import itertools, os, sys, json, resource
ROOT=Path(__file__).resolve().parents[3]
sys.path.insert(0,str(ROOT/'scripts'))
import generalization as g
import run_compare as rc
from arch_check import sha,require
OUT=ROOT/'out/noc_attribution'
POINTS=g.POINTS
MODES=['fabric','ddr']
def link(src,dst):
    dst.parent.mkdir(exist_ok=True,parents=True)
    if not dst.is_symlink(): dst.symlink_to(src)
    require(dst.resolve()==src.resolve(),str(dst))
def setup(p,m):
    orig=g.point(p)
    path=OUT/p/m
    for name in ('cmodel/configs','cmodel/gem5_ext','rtl/memory','out/memory/base/libddr_fast.so'):
        link(orig/name,path/name)
    lib=ROOT/'out/memory/base/libddr_rtl.so'
    if p in ('proof','ddr250'):
        lib=OUT/p/'memory/libddr_rtl.so'
    else:
        require(sha(orig/'rtl/memory/config.json')==sha(ROOT/'rtl/memory/config.json'),'DDR signature changed')
    link(lib,path/'out/memory/base/libddr_rtl.so')
    pop='cmodel/popnet/libpopnet_soc.so'
    fabric='base' if p in ('cpu128','gpu4','ddr250') else p
    link(OUT/fabric/'fabric.so' if m=='fabric' else orig/pop,path/pop)

def run(args):
    p,m,w=args
    resource.setrlimit(resource.RLIMIT_CORE,(0,0))
    ref=g.read(g.DEST/p/'fast'/(w+'.json'))
    fw=g.workload(p,w)
    for k,v in ref['stamp']['firmware'].items():
        require(sha(fw[k])==v,'changed firmware')
    os.environ['POP_REFERENCE']=str(g.point(p)/'cmodel/popnet/libpopnet_soc.so')
    os.environ['SOC_MEMORY']='rtl' if m=='ddr' else 'fast'
    rc.LOGS_DIR=OUT/p/m/'logs'
    rc.LOGS_DIR.mkdir(parents=True,exist_ok=True)
    r=rc.run_gem5(fw,None,OUT/p/m)
    (rc.LOGS_DIR/(w+'.json')).write_text(json.dumps(r,indent=2)+'\n')
    log=Path(r['log']).read_text()
    if not r['passed'] or (m=='fabric' and 'NOC_MATCH' not in log):
        return (*args,'FAIL',next((s for s in log.splitlines() if 'NOC_DIFF' in s or 'fatal:' in s or 'panic:' in s),r['log']))
    return (*args,r['metrics'][g.ROI[w]]-ref['metrics'][g.ROI[w]])
if __name__=='__main__':
    os.chdir(ROOT)
    for p,m in itertools.product(POINTS,MODES): setup(p,m)
    tasks=itertools.product(POINTS,MODES,sys.argv[1:] or g.ROI)
    with cf.ProcessPoolExecutor(24) as ex:
        out=list(ex.map(run,tasks))
        for row in out: print(*row)
        if any('FAIL' in r for r in out): sys.exit(1)
