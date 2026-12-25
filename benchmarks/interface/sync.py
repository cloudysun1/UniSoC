"""Compile the revised timing firmware, then pair the four short tests and two base checks."""
import concurrent.futures as cf
import os
import sys
from replay import ROOT, WORK, g, setup, job
from report import SHORT, LONG

sys.path.insert(0,str(ROOT/'benchmarks/generalization'))
import prepare

def build():
    prepare.out=WORK/'sync'
    prepare.out.mkdir(exist_ok=True,parents=True)
    for w in ['02_vortex_vecadd','03_hetero_concurrent']:
        prepare.compile_one(w,ROOT/'sw/workloads'/(w+'.c'))
    for w,flags in [('gather',[]),('gemm',['-DMATMUL']),('mixed',['-DMIXED'])]:
        prepare.compile_one(w,ROOT/'benchmarks/generalization/host.c',flags=flags)
    (prepare.out/'qwen_fixture.h').write_bytes((g.OUT/'fw/qwen_fixture.h').read_bytes())
    prepare.compile_one('key8',ROOT/'sw/workloads/04_qwen_qproj.c')

if __name__=='__main__':
    os.chdir(ROOT)
    build()
    tests=[('base',w) for w in LONG]+[(p,w) for w in SHORT for p in g.POINTS]
    for p in g.POINTS:
        setup(p)
    # At 396 bits the slot is already shared. Only the narrow point needs
    # a second CModel run. Never use previously timed RTL with new firmware.
    jobs=[(i,(p,w,mode)) for mode in ('sync_rtl','sync_after','sync_before')
          for i,(p,w) in enumerate(tests) if mode!='sync_before' or p=='narrow']
    with cf.ProcessPoolExecutor(24) as pool:
        if not all(list(pool.map(job,jobs))):sys.exit(1)
