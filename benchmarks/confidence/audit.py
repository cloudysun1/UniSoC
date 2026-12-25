"""Optional independent numerical check. Uses NumPy and SciPy outside the SoC toolchain."""
import sys, csv, json, math
from pathlib import Path
import numpy as np
from scipy.stats import t

def check(condition):
    if not condition:
        raise ValueError('audit mismatch')

def read(p):
    with p.open(newline='') as f:
        return list(csv.DictReader(f))

def audit(n):
    d=Path(__file__).resolve().parents[2]/'results/confidence'
    tag=d/f'look{n}'
    draw=read(d/'draw.csv')[:n]
    ci=json.loads((tag/'estimate.json').read_text())
    check(n in (32,48,64) and ci['architectures']==n and len({r['id'] for r in draw})==n)
    fw=json.loads((d/'firmware.json').read_text())
    results=read(tag/'pairs.csv')
    check(len(fw)==24 and len(results)==24*n)
    table={(x['point'],x['workload']):x for x in results}
    raw=np.zeros((n,24,2),dtype=np.int64)
    for i,r in enumerate(draw):
        check(i%16==int(r['cpu'])+4*int(r['gpu']) and i//16==int(r['round']))
        for j,case in enumerate(fw):
            w=case['name']
            row=table[r['name'],w]
            for h,engine in enumerate(('fast','rtl')):
                data=json.loads((d/r['name']/engine/(w+'.json')).read_text())
                check(data['passed'] and data['signature']['stamp']['id']==r['id'])
                cycles=data['metrics'][case['metric']]
                check(cycles>0 and cycles==int(row[['cmodel','rtl'][h]]))
                raw[i,j,h]=cycles
    error=100.0*(raw[:,:,0]-raw[:,:,1])/raw[:,:,1]
    a=np.abs(error)
    layers=a.mean(axis=1).reshape(n//16,16)
    v=np.var(layers,axis=0,ddof=1)
    df=(n//16-1)*np.sum(v)**2/(v@v)
    se=math.sqrt(v.mean()*(1-n/9184)/n)
    w=t.isf(.05/6,df)*se
    def match(x,y):
        check(math.isclose(float(x),float(y),rel_tol=1e-8,abs_tol=1e-8))
    for k,x in dict(mean=a.mean(),lower=max(0,a.mean()-w),upper=a.mean()+w,halfwidth=w,df=df,standard_error=se).items():
        match(ci[k],x)
    check(ci['goal']==bool(w<=2))
    allstats=read(tag/'summary.csv')[0]
    for k,x in dict(median=np.median(a),p95=sorted(a.ravel())[math.ceil(.95*a.size)-1],maximum=a.max(),
                    mape=a.mean(),bias=error.mean(),over10=(a>10).sum()).items():
        match(allstats[k],x)
    names=np.array([r['name'] for r in draw])
    ranks={r['workload']:r for r in read(tag/'rank.csv')}
    for i,case in enumerate(fw):
        s=ranks[case['name']]
        c,rtl=raw[:,i,:].T
        order=np.lexsort((names,c))
        for k in (1,3,5):
            match(s[f'loss{k}'],100*(min(rtl[order[:k]])-rtl.min())/rtl.min())
        m,j=np.triu_indices(n,1)
        mask=100*np.abs(rtl[m]-rtl[j])>2*np.minimum(rtl[m],rtl[j])
        match(s['gap_pairs'],mask.sum())
        match(s['same'],np.sum(mask & ((rtl[m]-rtl[j])*(c[m]-c[j])>0)))
    print(f'Independent check PASS for {a.size} pairs and {len(ranks)} rankings. MAPE {a.mean():.6f}%, half-width {w:.6f} pp.')
if __name__=='__main__':
    audit(int(sys.argv[1]))
