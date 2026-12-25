"""Drive gem5 from the narrow Constellation with the corrected PopNet in lockstep."""
from replay import ROOT, WORK, DEST, rc, g, os, require, cf, json
import re
def run(w):
    p='narrow'
    path=ROOT/'out/noc_attribution'/p/'fabric'
    os.environ.update(POP_REFERENCE=str(WORK/'pop/libpopnet_soc.so'),SOC_DDR_EGRESS='shared',SOC_MEMORY='fast')
    rc.LOGS_DIR=DEST/p/'live'
    rc.LOGS_DIR.mkdir(exist_ok=True,parents=True)
    r=rc.run_gem5(g.workload(p,w),None,path)
    log=(rc.LOGS_DIR/(w+'_gem5.log')).read_text()
    data=re.findall(r'NOC_TOTAL (\d+) (\d+) (\d+)',log)
    require(r['passed'] and 'NOC_DIFF' not in log and len(data)==1,w)
    cycles,accepted,delivered=map(int,data[0])
    ref=g.read(DEST/p/'after'/(w+'.json'))
    require(cycles*1000==ref['metrics']['gem5_simTicks'] and accepted==delivered,w)
    require(all(k=='gem5_hostSeconds' or r['metrics'][k]==v for k,v in ref['metrics'].items()),w)
    r.update(accepted=accepted,delivered=delivered)
    (rc.LOGS_DIR/(w+'.json')).write_text(json.dumps(r,indent=2)+'\n')
    return w,cycles,delivered
if __name__=='__main__':
    import sys
    sys.path.insert(0,str(ROOT/'benchmarks/noc/attribution'))
    # Use the original harness's isolated file layout, with this run's
    # PopNet loaded by absolute path only for the checker.
    import importlib.util
    spec=importlib.util.spec_from_file_location('layout',ROOT/'benchmarks/noc/attribution/run.py')
    layout=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(layout)
    layout.setup('narrow','fabric')
    with cf.ProcessPoolExecutor(7) as pool: print(list(pool.map(run,g.ROI)))
