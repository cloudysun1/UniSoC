"""Keep the model-only A/B, time-boundary A/B and untouched validation separate."""
import csv, math, re
from statistics import mean,median
from run import DEST, g, POINTS, require
from pathlib import Path
SHORT=['02_vortex_vecadd','gemm','gather','mixed']
LONG=['03_hetero_concurrent','key8']
def get(p,tag,w):
    root=g.DEST if tag in ('old','reference') else DEST
    tag={'old':'fast','reference':'rtl'}.get(tag,tag)
    row=g.read(root/p/tag/(w+'.json'))
    require(row['passed'] and row['returncode']==0 and row['metrics']['errors']==0,str((p,w,tag)))
    return row

def store(name,rows):
    with (DEST/name).open('w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=rows[0].keys())
        w.writeheader()
        w.writerows(rows)

def pct(a,b):
    return 100*(a/b-1)

def record(p,w,group):
    if group=='original':
        tags=('reference','old','after')
    elif group=='holdout':
        tags=('rtl','before','after')
    else:
        tags=('sync_rtl','sync_before' if p=='narrow' else 'sync_after','sync_after')
    samples=[get(p,t,w) for t in tags]
    stamps=[s.get('stamp',s) for s in samples]
    for key in ('firmware','arch_id'):
        require(all(s[key]==stamps[0][key] for s in stamps),str((p,w,group,key)))
    r,l,c=[s['metrics'] for s in samples]
    require(r['rtl_exited'] and r['rtl_exit_code']==0,w)
    if w=='key8':
        vals=[re.findall(r'\[QROW\] (\d+)',Path(s['log']).read_text()) for s in samples]
        require(len(vals[0])==8 and vals[0]==vals[1]==vals[2],group)
    key=g.ROI.get(w,'roi_cycles')
    item=dict(group=group,point=p,workload=w,metric=key,rtl=r[key],legacy=l[key],shared=c[key],
              legacy_err=pct(l[key],r[key]),shared_err=pct(c[key],r[key]))
    for name,m in [('rtl',r),('legacy',l),('shared',c)]:
        item[name+'_full']=m.get('total_soc_cycles','')
        item[name+'_gpu']=m.get('gpu_cycles',m.get('concurrent_gpu_cycles',''))
        item[name+'_overhead']=(m.get('offload_wall_cycles',m[key])-m['gpu_cycles']
                                if w in SHORT[:3]+['key8','affine'] else '')
    return item

def summarize(group,rows,mode,field=''):
    pairs=[(r[mode+field],r['rtl'+field]) for r in rows if r['rtl'+field]!='']
    errors=[pct(a,b) for a,b in pairs]
    ordered=sorted(map(abs,errors))
    return dict(group=group,mode=mode,field=field or 'ROI',n=len(errors),mape=mean(ordered),
                median=median(ordered),p95=ordered[math.ceil(.95*len(ordered))-1],maximum=max(ordered),
                mean_signed=mean(errors))

def rank(group,rows,mode):
    result=[]
    for w in dict.fromkeys(r['workload'] for r in rows):
        items=[r for r in rows if r['workload']==w]
        if len(items)<2:continue
        selected=sorted(items,key=lambda x:x[mode])
        best=min(items,key=lambda x:x['rtl'])
        result.append(dict(group=group,workload=w,mode=mode,selected=selected[0]['point'],
            rtl_best=best['point'],regret=pct(selected[0]['rtl'],best['rtl']),
            top3_regret=pct(min(r['rtl'] for r in selected[:3]),best['rtl'])))
    return result

def report():
    original=[record(p,w,'original') for w in g.ROI for p in g.POINTS]
    holdout=[record(p,w,'holdout') for w in ['affine','stride'] for p in POINTS]
    updated=[record(p,w,'fenced') for w in SHORT for p in g.POINTS]
    longer=[record('base',w,'fenced') for w in LONG]
    groups={'original_56':original,'holdout_8':holdout,
            'old_short_32':[r for r in original if r['workload'] in SHORT],
            'fenced_short_32':updated,'old_long_2':[r for r in original if r['point']=='base' and r['workload'] in LONG],
            'fenced_long_2':longer}
    for prefix,rows in [('old',groups['old_short_32']),('fenced',updated)]:
        groups[prefix+'_solo_24']=[r for r in rows if r['workload']!='mixed']
        for w in SHORT:
            groups[prefix+'_'+w]=[r for r in rows if r['workload']==w]
    summary=[];ranks=[]
    for name,items in groups.items():
        for mode in ['legacy','shared']:
            for field in ['', '_full','_gpu']:
                if any(r['rtl'+field]!='' for r in items):
                    summary.append(summarize(name,items,mode,field))
            ranks.extend(rank(name,items,mode))
    store('pairs.csv',original+holdout+updated+longer)
    store('summary.csv',summary)
    store('ranking.csv',ranks)
    lines=['# 接口回归与独立验证','','[方法、结论和限制](README.md) · [周期数据](pairs.csv) · [分组统计](summary.csv) · [选型损失](ranking.csv) · [请求轨迹分析](flows.csv)','',
        'legacy 是当前默认的出口逻辑，shared 在窄链路上让 AXI 与网络共用一个出口槽。396 位时两种模式相同。old 采用原始固件，fenced 采用相同的带屏障固件分别运行两端。各行仅在本行范围内对比。','',
        '|组别|出口|组数|目标阶段 MAPE|P95|最大误差|','|---|---|---:|---:|---:|---:|']
    for r in summary:
        if r['field']=='ROI':
            lines.append('|{group}|{mode}|{n}|{mape:.2f}%|{p95:.2f}%|{maximum:.2f}%|'.format(**r))
    lines+=['','## 非并发短内核的卸载窗口','','窗口减设备计数后，比较 CModel 与 RTL 剩余时间的差值。这里取每组绝对差值的中位数。','']
    for label in ['old_short_32','fenced_short_32']:
        for m in ['legacy','shared']:
            diffs=[abs(r[m+'_overhead']-r['rtl_overhead']) for r in groups[label] if r['rtl_overhead']!='']
            lines.append(f'- {label} {m}，{len(diffs)} 组，中位数 {median(diffs):.1f} 周期')
    lines+=['','## 同一固件下的架构选择','','按当前点序打破并列。损失是选中配置的 RTL 周期相对本负载 RTL 最快点的增幅。','','|组别|模式|第一名命中|最坏损失|前三复选最坏损失|','|---|---|---:|---:|---:|']
    for name in ('original_56','holdout_8','old_short_32','fenced_short_32'):
        for mode in ('legacy','shared'):
            v=[r for r in ranks if r['group']==name and r['mode']==mode]
            lines.append(f"|{name}|{mode}|{sum(r['regret']==0 for r in v)}/{len(v)}|{max(r['regret'] for r in v):.2f}%|{max(r['top3_regret'] for r in v):.2f}%|")
    lines+=['','## 新计时窗口与独立验证明细','','正号表示 CModel 估计的周期更多。','',
            '|组别|负载|架构|RTL|默认|共用出口槽|默认误差|共用出口槽误差|','|---|---|---|---:|---:|---:|---:|---:|']
    for r in updated+longer+holdout:
        lines.append('|{group}|{workload}|{point}|{rtl}|{legacy}|{shared}|{legacy_err:+.2f}%|{shared_err:+.2f}%|'.format(**r))
    (DEST/'report.md').write_text('\n'.join(lines)+'\n')
if __name__=='__main__':report()
