"""Isolated and restartable builds. Run under source scripts/env.sh."""
from design import ROOT, OUT, DEST, gs, sample, point, json, sys
from arch_check import sha, require, compiled
import arch_point as ap, arch_xs
import shutil, subprocess, os, threading, traceback, time, argparse
from concurrent.futures import ThreadPoolExecutor
from build_litedram import board_args, generate

locks=[threading.Lock() for _ in range(4)]
prep_slots=threading.Semaphore(4)
simx_lock=threading.Lock()
simx_cache={}
def build(entry):
    row,cfg=entry
    p=point(row['name'])
    p.mkdir(exist_ok=True,parents=True)
    log=(p/'build.log').open('a')
    def run(*cmd,cwd=ROOT):
        print(time.ctime(),*cmd,file=log,flush=True)
        subprocess.run(cmd,cwd=cwd,check=True,stdout=log,stderr=subprocess.STDOUT)
    try:
        if (p/'READY').exists():
            ap.verify(p,cfg,True,True)
            return True
        gs.prepare(cfg,p)
        cpu=row['cpu']
        if cpu:
            with locks[cpu]:
                first={1:ROOT/'out/generalization/cpu128',2:ROOT/'out/phase3/proof',3:point('c3g0r0')}[cpu]
                target=p/'out/xs/build'
                if not (first/'out/xs/build/validated.scala').is_file():
                    first=point(f'c{cpu}g0r0')
                    if not (first/'out/xs/SocPointConfig.scala').is_file() and first!=p:
                        # Another worker can reach this lock before the first
                        # point is prepared. Elaborate locally in that case.
                        first=p
                    if first!=p:
                        arch_xs.ensure(first)
                if p!=first:
                    if not (first/'out/xs/build/validated.scala').exists():
                        raise RuntimeError(f'CPU dependency unavailable: {first}')
                    if not target.exists():target.symlink_to(first/'out/xs/build',target_is_directory=True)
                    require((target/'validated.scala').read_text()==arch_xs.scala(cfg['cpu']),'CPU mismatch')
                arch_xs.ensure(p)
        else:arch_xs.ensure(p)
        with prep_slots:
            run(sys.executable,'scripts/build_litedram.py','--point',p)
            run(sys.executable,'scripts/build_constellation.py','--point',p)
        sim=p/'rtl/sim'
        sim.mkdir(exist_ok=True,parents=True)
        mk=OUT/'sim.mk'
        run('make','-f',mk,f'ARCH_DIR={p}','obj_dir/Vsoc_top.mk',cwd=sim)
        with cxx:
            run('make','-f',mk,f'ARCH_DIR={p}',f'JOBS={args.jobs}','all',cwd=sim)
        with prep_slots:
            run('make','-C','sw',f'ARCH_DIR={p}','all')
            run('make','-C','cmodel/popnet','-j4',f'OBJ={p}/out/popnet/standard',f'LIB={p}/cmodel/popnet/libpopnet_soc.so')
            run('make','-C','cmodel/memory',f'D={p}/rtl/memory',f'OBJ={p}/out/memory/base','fast')
        gpu=row['gpu']
        with simx_lock:
            if gpu not in simx_cache:
                run('make','-f','scripts/simx.mk',f'SOC_ROOT={ROOT}',f'ARCH_DIR={p}','simx_so')
                simx_cache[gpu]=p
            elif simx_cache[gpu]!=p:
                for f in ('out/simx/simx_config.stamp','cmodel/gem5_ext/vortex_simx/libvortex_soc_simx.so'):
                    (p/f).parent.mkdir(exist_ok=True,parents=True)
                    shutil.copy2(simx_cache[gpu]/f,p/f)
        compiled(p,cfg,True,True)
        for engine in ['fast','rtl']:
            (p/'configs'/(engine+'.json')).write_text(json.dumps(ap.artifacts(p,cfg,engine),indent=2)+'\n')
        ap.verify(p,cfg,True,True)
        (p/'READY').write_text(row['id'])
        print('READY',time.ctime(),p.name,flush=True)
        return True
    except Exception:
        traceback.print_exc(file=log)
        print('FAILED',time.ctime(),p.name,flush=True)
        return False
    finally:log.close()
if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--rounds',type=int,choices=[2,3,4],default=2)
    parser.add_argument('--parallel',type=int,default=12)
    parser.add_argument('--compilers',type=int,default=6)
    parser.add_argument('--jobs',type=int,default=12)
    parser.add_argument('--only',nargs='+')
    args=parser.parse_args()
    os.chdir(ROOT)
    OUT.mkdir(exist_ok=True,parents=True)
    os.environ['JAVA_TOOL_OPTIONS']='-XX:ActiveProcessorCount=4'
    os.environ['OPENBLAS_NUM_THREADS']='1'
    mk=(ROOT/'rtl/sim/Makefile').read_text()
    require('--threads 4' in mk,'Verilator flags changed')
    gs.write_changed(OUT/'sim.mk',mk.replace('--threads 4','--threads 1'))
    cxx=threading.Semaphore(args.compilers)
    entries=sample(args.rounds)
    if args.only:entries=[e for e in entries if e[0]['name'] in args.only]
    with ThreadPoolExecutor(args.parallel) as pool:
        if not all(list(pool.map(build,entries))):sys.exit(1)
