"""Stream all verified builds into paired, resumable whole-SoC jobs."""
import os, re, time, argparse, resource, traceback, subprocess
from concurrent.futures import ProcessPoolExecutor, wait, FIRST_COMPLETED
from design import ROOT, OUT, DEST, sample, point, json
import run_compare as rc
from arch_check import require, effective, sha
from arch_point import verify
from firmware import FW, NAMES, Q

def read(path):
    return json.loads(path.read_text())
def save(path,data):
    tmp=path.with_suffix('.writing')
    tmp.write_text(json.dumps(data,indent=2)+'\n')
    tmp.replace(path)

def test_job(item):
    name,stamp,t,eng=item
    w=t['name']
    p=point(name)
    d=DEST/name/eng
    if name=='pilot':
        p=ROOT/'out/rank-check-hsjo1i/base'
        d=OUT/'pilot'/eng
    d.mkdir(parents=True,exist_ok=True)
    f=d/(w+'.json')
    sig=dict(stamp=stamp,workload=t,engine=eng)
    if f.exists():
        old=read(f)
        require(old['signature']==sig,str(f)+' input changed')
        if old['passed']:return name,w,eng,True
    rc.LOGS_DIR=d
    resource.setrlimit(resource.RLIMIT_CORE,(0,0))
    os.environ.update(SOC_DDR_EGRESS='legacy',SOC_MEMORY='fast')
    wl=dict(name=w,cpu_bin=FW/w/'cpu.bin',gpu_bin=FW/w/'gpu.bin' if t['gpu'] else None,max_cycles=2000000)
    if eng=='rtl':
        rc.RTL_BIN=p/'rtl/sim/obj_dir/Vsoc_top'
        if name=='pilot':rc.RTL_BIN=ROOT/'rtl/sim/obj_dir/Vsoc_top'
        r=rc.run_rtl(wl,None)
    else:
        r=rc.run_gem5(wl,None,p)
        if r['passed']:effective(p,read(p/'configs/resolved.json'),d/(w+'_m5out/config.ini'))
    r['signature']=sig
    r['passed']=bool(r['passed'] and r['metrics'].get(t['metric'],0)>0)
    if w in Q:
        r['outputs']=re.findall(r'\[QROW\] (\d+)',(d/(w+('_rtl.log' if eng=='rtl' else '_gem5.log'))).read_text())
        r['passed'] &= len(r['outputs'])==Q[w][2]
    save(f,r)
    return name,w,eng,r['passed']

def firmware():
    tasks=read(DEST/'firmware.json')
    require([t['name'] for t in tasks]==NAMES,'workload set')
    for t in tasks:
        for k in ('cpu','gpu'):
            if t[k]:require(sha(FW/t['name']/(k+'.bin'))==t[k],t['name'])
    return tasks

def validate(entry):
    row,cfg=entry
    name=row['name']
    p=point(name)
    require((p/'READY').read_text()==row['id'],name)
    verify(p,cfg,True,True)
    require((p/'sw/include/soc_mmap.h').read_bytes()==(ROOT/'sw/include/soc_mmap.h').read_bytes(),name+' memory map')
    stamp=dict(id=row['id'],fast=sha(p/'configs/fast.json'),rtl=sha(p/'configs/rtl.json'),egress='legacy')
    (DEST/name).mkdir(exist_ok=True)
    for f in ['resolved','fast','rtl']:
        save(DEST/name/(f+'.json'),read(p/'configs'/(f+'.json')))
    return stamp

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--pilot',action='store_true')
    parser.add_argument('--jobs',type=int,default=44)
    parser.add_argument('--rounds',type=int,choices=[2,3,4],default=2)
    parser.add_argument('--wait',action='store_true')
    parser.add_argument('--only',nargs='+')
    parser.add_argument('--engines',nargs='+',default=['fast','rtl'])
    args=parser.parse_args()
    os.chdir(ROOT)
    tests=firmware()
    if args.only:tests=[t for t in tests if t['name'] in args.only]
    entries={'pilot':None} if args.pilot else {e[0]['name']:e for e in sample(args.rounds)}
    failures=[]
    pending={}
    # Start the longer cases first to reduce the tail.
    tests.sort(key=lambda t: t['name'] not in Q)
    with ProcessPoolExecutor(args.jobs) as pool:
        while entries or pending:
            for name,entry in list(entries.items()):
                if entry and not (point(name)/'READY').is_file():continue
                sig=validate(entry) if entry else 'pilot'
                for t in tests:
                    for eng in args.engines:
                        item=(name,sig,t,eng)
                        pending[pool.submit(test_job,item)]=item
                del entries[name]
            if not pending:
                if not args.wait: break
                time.sleep(15)
                continue
            done,_=wait(pending,timeout=15,return_when=FIRST_COMPLETED)
            for future in done:
                name,_,t,eng=pending.pop(future)
                try:ok=future.result()[-1]
                except Exception:
                    traceback.print_exc()
                    ok=False
                print(time.ctime(),name,t['name'],eng,'PASS' if ok else 'FAIL',flush=True)
                if not ok:failures.append((name,t['name'],eng))
    if entries or failures:raise SystemExit(f'missing={list(entries)} failed={failures}')
if __name__=='__main__':main()
