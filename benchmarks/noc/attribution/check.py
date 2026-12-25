"""Verify the 2x56 live substitutions against the archived generalization run."""
from run import g, OUT, ROOT, POINTS, MODES, require, sha
import csv, re
from pathlib import Path

dest=ROOT/'results/noc_attribution'
dest.mkdir(exist_ok=True,parents=True)
rows=[]
for p in POINTS:
    orig=g.point(p)
    for w,metric in g.ROI.items():
        baseline=g.read(g.DEST/p/'fast'/(w+'.json'))
        rtl=g.read(g.DEST/p/'rtl'/(w+'.json'))
        require(baseline['stamp']==rtl['stamp'] and baseline['passed'] and rtl['passed'],w)
        a,b=baseline['metrics'],rtl['metrics']
        row=dict(point=p,workload=w,metric=metric,full_rtl=b[metric],cmodel=a[metric])
        for mode in MODES:
            folder=OUT/p/mode/'logs'
            r=g.read(folder/(w+'.json'))
            require(r['passed'] and r['returncode']==0 and r['metrics']['errors']==0,w)
            ini=(folder/(w+'_m5out')/'config.ini').read_text()
            def library(key):
                return Path(re.search('^'+key+'=(.*)$',ini,re.M)[1]).resolve(strict=True)
            pop=library('popnet_library')
            mem=library('memory_library')
            if mode=='fabric':
                src='base' if p in ('cpu128','gpu4','ddr250') else p
                require(pop==OUT/src/'fabric.so' and mem==(orig/'out/memory/base/libddr_fast.so').resolve(),w)
                log=Path(r['log']).read_text()
                data=re.findall(r'NOC_TOTAL (\d+) (\d+) (\d+)',log)
                require(len(data)==1 and 'NOC_DIFF' not in log,w)
                steps,received,sent=map(int,data[0])
                require(received==sent and received>0 and steps*1000==a['gem5_simTicks'],w)
                row.update(elapsed_cycles=steps,injected=received,delivered=sent)
            else:
                require(mem.name=='libddr_rtl.so' and pop==(orig/'cmodel/popnet/libpopnet_soc.so').resolve(),w)
            row[mode+'_roi']=r['metrics'][metric]
            row[mode+'_delta']=r['metrics'][metric]-a[metric]
            row[mode+'_metric_diffs']=sum(a.get(k)!=r['metrics'].get(k)
                for k in set(a)|set(r['metrics']) if k!='gem5_hostSeconds')
            row[mode+'_lib_sha256']=sha(pop if mode=='fabric' else mem)
        rows.append(row)
with (dest/'comparison.csv').open('w',newline='') as f:
    writer=csv.DictWriter(f,fieldnames=list(rows[0]))
    writer.writeheader()
    writer.writerows(rows)
print(len(rows),{k:sum(r[k] for r in rows) for k in ['elapsed_cycles','injected','delivered','fabric_metric_diffs','ddr_metric_diffs']})
