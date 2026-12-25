from run import DEST, g, rc, require
from phase2_traffic import analyze
from tempfile import TemporaryDirectory
from pathlib import Path
import csv
def run():
    data=[]
    for p,w in [('base','02_vortex_vecadd'),('narrow','02_vortex_vecadd'),('base','mixed')]:
        folder=DEST/p/'traces'
        ref=g.read(g.DEST/p/'rtl'/(w+'.json'))['metrics']
        log=(folder/(w+'.log')).read_text()
        metrics=rc.parse_metrics(log)
        require('[PASS] '+w in log and all(ref[k]==v for k,v in metrics.items()),w)
        for mode,path in [('rtl',folder/(w+'.csv')),('legacy',folder/(w+'.legacy.csv')),('shared',DEST/p/'after'/(w+'.csv'))]:
            with TemporaryDirectory() as tmp:
                clean=Path(tmp)/mode/'trace.csv'
                clean.parent.mkdir()
                clean.write_text(''.join(l for l in path.read_text().splitlines(True) if ',P,' not in l))
                v=analyze(clean,1)['launches'][0]
            row=dict(point=p,workload=w,mode=mode,**{k:f for k,f in v.items() if k not in ('R','W')})
            for op in 'RW':
                for key,x in v[op].items():row[op+'_'+key]=x
            data.append(row)
            print(p,w,mode,v['cpu_accepts'],v['direction_changes'],v['address_multiset'][:8],v['issue_order'][:8],v['W'])
    with (DEST/'flows.csv').open('w',newline='') as file:
        writer=csv.DictWriter(file,fieldnames=list(data[0]))
        writer.writeheader()
        writer.writerows(data)
if __name__=='__main__':run()
