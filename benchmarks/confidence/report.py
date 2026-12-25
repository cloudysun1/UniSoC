"""Complete-case gate, finite population estimate and DSE diagnostics."""
import csv,math,statistics as st, itertools,argparse,collections
from design import ROOT,OUT,DEST,sample,point,json
from run import read,firmware,require,sha

def table(name,rows):
    with (DEST/name).open('w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]))
        w.writeheader()
        w.writerows(rows)

def tcrit(df,alpha):
    # Integrate Student t in theta=arctan(t/sqrt(df)). Scale the integral
    # by its value at pi/2. This also handles fractional Welch degrees.
    def integral(hi,n=1024):
        step=hi/n
        vals=(math.cos(step*i)**(df-1)*(4 if i%2 else 2) for i in range(1,n))
        return (1+math.cos(hi)**(df-1)+math.fsum(vals))*step/3
    lo=0.
    hi=math.pi/2
    target=(1-alpha)*integral(hi)
    for _ in range(42):
        mid=(lo+hi)/2
        if integral(mid)<target:lo=mid
        else:hi=mid
    return math.sqrt(df)*math.tan(mid)

def interval(by_stratum,pop):
    n=len(by_stratum[0])
    h=len(by_stratum)
    require(h==16 and all(len(s)==n for s in by_stratum) and n in (2,3,4),'incomplete layer')
    parts=[(1-n/pop)*st.variance(s)/(h*h*n) for s in by_stratum]
    v=sum(parts)
    require(v>0,'Zero estimated variance, examine distinct points')
    df=v*v/sum(x*x/(n-1) for x in parts)
    se=math.sqrt(v)
    value=st.mean(st.mean(s) for s in by_stratum)
    crit=tcrit(max(1.,df),.05/3)
    width=crit*se
    return dict(architectures=h*n,per_stratum=n,frame=h*pop,mean=value,df=df,standard_error=se,
                critical=crit,halfwidth=width,lower=max(0.,value-width),upper=value+width,goal=width<=2.)

def stats(rows):
    e=[r['error'] for r in rows]
    a=sorted(map(abs,e))
    return dict(n=len(e),mape=st.mean(a),median=st.median(a),p95=a[math.ceil(.95*len(a))-1],
                maximum=a[-1],bias=st.mean(e),over10=sum(x>10 for x in a),under=sum(x<0 for x in e))

def collect(n):
    pairs=[]
    tasks=firmware()
    entries=sample(n)
    seen=set()
    for meta,cfg in entries:
        p=meta['name']
        require(meta['id'] not in seen,p)
        seen.add(meta['id'])
        require(read(DEST/p/'resolved.json')==cfg,p)
        stamp=dict(id=meta['id'],egress='legacy')
        for e in ['fast','rtl']:
            stamp[e]=sha(point(p)/'configs'/(e+'.json'))
            spec=read(DEST/p/(e+'.json'))
            require(spec['id']==meta['id'] and read(point(p)/'configs'/(e+'.json'))==spec,p)
        for t in tasks:
            w=t['name']
            k=t['metric']
            a,b=[read(DEST/p/e/(w+'.json')) for e in ('fast','rtl')]
            for e,r in [('fast',a),('rtl',b)]:
                require(r['signature']==dict(stamp=stamp,workload=t,engine=e),f'{p} {w} {e}')
                require(r['passed'] and r['returncode']==0 and r['metrics']['errors']==0 and r['metrics'][k]>0,(p,w,e))
            require(a['ddr_egress']=='legacy' and b['metrics']['rtl_exited'] and b['metrics']['rtl_exit_code']==0,w)
            require(a.get('outputs')==b.get('outputs') and a['metrics'].get('check')==b['metrics'].get('check'),(p,w))
            c,r=a['metrics'],b['metrics']
            row=dict(point=p,cpu=meta['cpu'],gpu=meta['gpu'],rep=meta['round'],family=t['family'],workload=w,
                     metric=k,cmodel=c[k],rtl=r[k],error=100*(c[k]/r[k]-1))
            for aux in ['gpu_cycles','cpu_cycles','offload_wall_cycles']:
                if aux in c:require(r[aux]>0 and c[aux]>0,w)
                row[aux+'_cmodel']=c.get(aux,'')
                row[aux+'_rtl']=r.get(aux,'')
                row[aux+'_error']=100*(c[aux]/r[aux]-1) if aux in c else ''
            pairs.append(row)
    require(len(pairs)==24*16*n,'incomplete matrix')
    return pairs,entries

def summarize(n):
    pairs,entries=collect(n)
    groups={}
    for key in ('point','family','workload'):
        bucket=collections.defaultdict(list)
        for r in pairs:bucket[r[key]].append(r)
        groups[key]=bucket
    per={p:stats(rows) for p,rows in groups['point'].items()}
    strata=collections.defaultdict(list)
    for meta,_ in entries:
        strata[meta['cpu'],meta['gpu']].append(per[meta['name']]['mape'])
    ci=interval(list(strata.values()),entries[0][0]['frame_per_stratum'])
    require(abs(ci['mean']-stats(pairs)['mape'])<1e-9,'weight mismatch')
    summary=[dict(group='all',name='matrix',**stats(pairs))]
    for k,v in groups.items():
        for label,rows in v.items():
            summary.append(dict(group=k,name=label,**stats(rows)))
    for key in ('cpu','gpu','noc.router_payload_bits','noc.virtual_channels','noc.router_fifo_depth',
                'noc.routing','noc.topology','memory.ddr4.controller_div','memory.ddr4.cmd_depth'):
        for v in sorted(set(m[key] for m,_ in entries)):
            selected=[r for m,_ in entries if m[key]==v for r in groups['point'][m['name']]]
            summary.append(dict(group=key,name=v,**stats(selected)))
    for k in ('gpu_cycles','cpu_cycles','offload_wall_cycles'):
        summary.append(dict(group='device',name=k,**stats([{'error':r[k+'_error']} for r in pairs if r[k+'_error']!=''])))
    left=[dict(excluded=f,**stats([r for r in pairs if r['family']!=f])) for f in groups['family']]
    ranks=[]
    for w,v in groups['workload'].items():
        order=sorted(v,key=lambda x:(x['cmodel'],x['point']))
        best=min(v,key=lambda x:(x['rtl'],x['point']))
        gap=[(a,b) for a,b in itertools.combinations(v,2) if abs(a['rtl']-b['rtl'])>.02*min(a['rtl'],b['rtl'])]
        wins=sum((a['rtl']-b['rtl'])*(a['cmodel']-b['cmodel'])>0 for a,b in gap)
        ranks.append(dict(workload=w,model=order[0]['point'],rtl=best['point'],gap_pairs=len(gap),same=wins,
                          **{f'loss{k}':100*(min(x['rtl'] for x in order[:k])/best['rtl']-1) for k in (1,3,5)}))
    tag=DEST/f'look{16*n}'
    tag.mkdir(exist_ok=True)
    for name,data in [('pairs',pairs),('summary',summary),('rank',ranks),('exclude',left)]:
        table(tag.name+'/'+name+'.csv',data)
    (tag/'estimate.json').write_text(json.dumps(ci,indent=2)+'\n')
    print(json.dumps(ci),flush=True)
    return ci

if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--rounds',type=int,choices=[2,3,4],default=2)
    args=parser.parse_args()
    summarize(args.rounds)
