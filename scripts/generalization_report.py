"""Verify same-image results and compute cycle and ranking errors, no tuning."""
import csv
import itertools
import json
import math
import re
from statistics import mean,median
from pathlib import Path
from generalization import DEST,POINTS,OLD,NEW,ROI,read
from arch_check import require
from arch_schema import digest

ORDER=['02_vortex_vecadd','03_hetero_concurrent',*NEW]
SHORT=dict(zip(ORDER,['VecAdd','Stream+SAXPY','Chase','GEMM','Gather','Mixed','K8']))

def table(file, rows):
    with (DEST/file).open('w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]))
        w.writeheader()
        w.writerows(rows)

def pct(c,r):
    return 100*(c/r-1)

def stats(rows):
    e=sorted(abs(x['err_pct']) for x in rows)
    return dict(n=len(e),mape=mean(e),median=median(e),p95=e[math.ceil(.95*len(e))-1],
                maximum=max(e),bias=mean(x['err_pct'] for x in rows))

def gather():
    rows=[]
    secondary=[]
    fw={}
    qrow=None
    for p in POINTS:
        meta=read(DEST/p/'manifest.json')
        require(meta['point']==p and digest(meta['cfg'])==meta['arch_id'],p)
        for w in ORDER:
            a,b=[read(DEST/p/e/(w+'.json')) for e in ['fast','rtl']]
            require(a['stamp']==b['stamp'],f'{p}/{w} pair mismatch')
            for result in (a,b):
                require(result['passed'] and result['metrics']['errors']==0 and result['returncode']==0,w)
                require(all(result['stamp'][k]==meta[k] for k in meta if k!='cfg') and result['workload']==w,p)
                require(result['stamp']['firmware']==fw.setdefault(w,result['stamp']['firmware']),w)
                if w=='key8':
                    bits=re.findall(r'\[QROW\] (\d+)',Path(result['log']).read_text())
                    if qrow is None:
                        qrow=bits
                    require(len(bits)==8 and bits==qrow,f'K8 output mismatch {p}')
            require(b['metrics']['rtl_exited'] and b['metrics']['rtl_exit_code']==0,w)
            c,r=a['metrics'],b['metrics']
            key=ROI[w]
            require(c[key]>0 and r[key]>0,w)
            rows.append(dict(point=p,workload=w,metric=key,fast=c[key],rtl=r[key],err_pct=pct(c[key],r[key]),
                      fast_s=a['wall_seconds'],rtl_s=b['wall_seconds']))
            for k in sorted(c.keys()&r.keys()):
                secondary.append(dict(point=p,workload=w,metric=k,fast=c[k],rtl=r[k],
                                      err_pct=pct(c[k],r[k]) if r[k] else ''))
    require(fw['mixed']['gpu_bin']==fw['gather']['gpu_bin'],'Gather GPU mismatch')
    table('pairs.csv',rows)
    table('metrics.csv',secondary)
    (DEST/'firmware.json').write_text(json.dumps(fw,indent=2)+'\n')
    return rows,secondary

def ranking(rows,suffix=''):
    ranked=[]
    comparisons=[]
    for w in ORDER:
        items=[x for x in rows if x['workload']==w]
        x=sorted(items,key=lambda v:v['fast'])
        y=sorted(items,key=lambda v:v['rtl'])
        group=[]
        for a,b in itertools.combinations(items,2):
            dc=b['fast']-a['fast']
            dr=b['rtl']-a['rtl']
            gap=100*abs(dr)/min(a['rtl'],b['rtl'])
            choice=('both_tied' if dc==dr==0 else 'rtl_tied' if not dr else
                    'model_tied' if not dc else 'same' if dc*dr>0 else 'reversed')
            group.append(dict(workload=w,point_a=a['point'],point_b=b['point'],
                              fast_delta=dc,rtl_delta=dr,rtl_gap_pct=gap,order=choice))
        comparisons.extend(group)
        tie=[v['point'] for v in x if v['fast']==x[0]['fast']]
        best=[v['point'] for v in y if v['rtl']==y[0]['rtl']]
        significant=[v for v in group if v['rtl_gap_pct']>2]
        ranked.append(dict(workload=w,model_best='/'.join(tie),rtl_best='/'.join(best),
            chosen=x[0]['point'],
            top1_regret_pct=pct(x[0]['rtl'],y[0]['rtl']),
            top1_tie_worst_pct=pct(max(v['rtl'] for v in x if v['point'] in tie),y[0]['rtl']),
            top3='/'.join(v['point'] for v in x[:3]),
            top3_regret_pct=pct(min(v['rtl'] for v in x[:3]),y[0]['rtl']),
            same=sum(v['order']=='same' for v in group),
            reversed=sum(v['order']=='reversed' for v in group),
            tied=sum('tied' in v['order'] for v in group),
            gap_over_2=len(significant),correct_over_2=sum(v['order']=='same' for v in significant)))
    table('ranking'+suffix+'.csv',ranked)
    table('order'+suffix+'.csv',comparisons)
    return ranked

def diagnostics(secondary):
    fields={'02_vortex_vecadd':['gpu_cycles'],
            '03_hetero_concurrent':['solo_gpu_cycles','concurrent_gpu_cycles','cpu_stream_cycles'],
            'chase':['cold_cycles','warm_cycles'],'gemm':['gpu_cycles'],'gather':['gpu_cycles'],
            'mixed':['gpu_cycles','cpu_stream_cycles'],'key8':['gpu_cycles']}
    stages=[]
    for w,keys in fields.items():
        for k in keys:
            samples=[x for x in secondary if x['workload']==w and x['metric']==k]
            require(len(samples)==len(POINTS),w+'/'+k)
            worst=max(samples,key=lambda x:abs(x['err_pct']))
            stages.append(dict(workload=w,metric=k,worst=worst['point'],**stats(samples)))
    table('stages.csv',stages)
    return stages

def changes(rows):
    base={r['workload']:r for r in rows if r['point']=='base'}
    deltas=[]
    for r in rows:
        if r['point']=='base':
            continue
        ref=base[r['workload']]
        fast=pct(r['fast'],ref['fast'])
        rtl=pct(r['rtl'],ref['rtl'])
        deltas.append(dict(point=r['point'],workload=r['workload'],fast_change_pct=fast,
                           rtl_change_pct=rtl,change_error_pp=fast-rtl))
    table('changes.csv',deltas)
    return sorted(deltas,key=lambda d:abs(d['change_error_pp']),reverse=True)

def offload_breakdown(rows,secondary):
    by_key={(x['point'],x['workload'],x['metric']):x for x in secondary}
    out=[]
    for r in rows:
        p,w=r['point'],r['workload']
        if w not in ['02_vortex_vecadd','gemm','gather','key8']:
            continue
        window=by_key[p,w,'offload_wall_cycles'] if w=='key8' else r
        device=by_key[p,w,'gpu_cycles']
        item=dict(point=p,workload=w)
        for e in ('fast','rtl'):
            item[e+'_gpu']=device[e]
            item[e+'_other_offload']=window[e]-device[e]
            item[e+'_after_offload']=r[e]-window[e]
        for stage in ('gpu','other_offload','after_offload'):
            item['delta_'+stage]=item['fast_'+stage]-item['rtl_'+stage]
        out.append(item)
    table('offload.csv',out)
    return out

def heatmap(rows,ranked,summary):
    parts=['''<!doctype html><html lang="zh-CN"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>SoC · 跨架构与负载验证</title>
<style>
body{font:15px/1.6 system-ui,sans-serif;background:#f3f6f8;color:#13283c;margin:4vw auto;padding:0 20px;max-width:1110px}
h1{font-size:clamp(24px,4vw,36px);letter-spacing:.02em;margin:.2em 0}
small,p{color:#455b70}small{letter-spacing:.1em}b{color:#005f68}
section{background:white;padding:20px;border-radius:16px;margin:24px 0;overflow:auto}
table{width:100%;text-align:right;font-variant-numeric:tabular-nums;border-spacing:4px;white-space:nowrap}
td,th{padding:.65em;border-radius:5px}th:first-child{text-align:left}th{font-weight:530}
td{background:#f3f6f8}td:hover{outline:2px solid #283f55}
label{display:inline-block;padding:5px 14px;border-radius:18px;cursor:pointer;background:#e9eff4;margin:0 6px 8px 0}
input{position:absolute;opacity:0}input:checked+label{background:#173752;color:white}
input:focus-visible+label{outline:3px solid #38858b}
article{display:none}#m0:checked~.m0,#m1:checked~.m1,#m2:checked~.m2{display:block}
a{color:#006065}h2{font-size:19px;margin:.25em 0}
</style><body><small>SoC &nbsp; / &nbsp; XS-GEM5 · SimX · PopNet &nbsp; / &nbsp; Verilator</small>
<h1>跨架构与负载验证</h1>''']
    parts.append(f'目标阶段 MAPE &nbsp; <b>{summary[0]["mape"]:.2f}%</b>　新配置 × 新负载 &nbsp; <b>{summary[4]["mape"]:.2f}%</b>　共 {len(rows)} 组验证通过')
    parts.append('<section>')
    modes=['周期误差','CModel 周期','RTL 周期']
    for i,name in enumerate(modes):
        parts.append(f'<input type=radio name=mode id=m{i} {"checked" if i==0 else ""}><label for=m{i}>{name}</label>')
    for i,key in enumerate(('err_pct','fast','rtl')):
        legend=('蓝色表示低估，橙色表示高估。颜色深度在 ±15% 饱和。悬停查看配对周期。'
                if not i else '绿色标出各负载的最少周期，含并列。悬停查看配对周期。')
        parts.append(f'<article class=m{i}><p>{legend}</p><table><tr><th>负载</th>'+''.join(f'<th>{p}</th>' for p in POINTS)+'</tr>')
        for w in ORDER:
            values=[x for x in rows if x['workload']==w]
            best=min(x[key] for x in values)
            parts.append(f'<tr><th>{SHORT[w]}</th>')
            for v in values:
                val=v[key]
                if i:
                    color='#ade6d4' if val==best else '#f3f6f8'
                    label=f'{val:,}'
                else:
                    rgb='41,147,214' if val<0 else '245,147,47'
                    color=f'rgba({rgb},{min(abs(val)/15,1)*.58:.3f})'
                    label=f'{val:+.2f}%'
                title='CModel {fast:,} · RTL {rtl:,} · {err_pct:+.2f}%'.format(**v)
                parts.append(f'<td style="background:{color}" title="{title}">{label}</td>')
            parts.append('</tr>')
        parts.append('</table></article>')
    parts.append('''<p>后四列是新增整机配置，后五行是新增测试。K8 仅测 Qwen3-8B 的一小段 K 投影。</p></section>
<section><h2>用 CModel 筛选候选架构</h2><p>损失为所选架构比 RTL 最快点多花的周期百分比。前三复选只比较 CModel 排名前三的 RTL 周期。并列按上表列顺序打破。</p>
<table><tr><th>负载</th><th>CModel 最快</th><th>RTL 最快</th><th>只选第一损失</th><th>前三复选损失</th></tr>''')
    for r in ranked:
        parts.append(f'<tr><th>{SHORT[r["workload"]]}</th>'+('<td>{model_best}</td><td>{rtl_best}</td>'
                     '<td>{top1_regret_pct:.2f}%</td><td>{top3_regret_pct:.2f}%</td></tr>').format(**r))
    parts.append('</table></section><a href="report.md">完整统计</a>　<a href="pairs.csv">配对数据</a>　<a href="metrics.csv">各阶段计数</a></body></html>')
    (DEST/'index.html').write_text('\n'.join(parts)+'\n')

def report():
    rows,secondary=gather()
    ranked=ranking(rows)
    fixed=ranking([r for r in rows if r['point']!='ddr250'],'_200mhz')
    stages=diagnostics(secondary)
    deltas=changes(rows)
    offload=offload_breakdown(rows,secondary)
    groups={'全部':rows}
    for is_new_arch,is_new_task in itertools.product((False,True),repeat=2):
        tag=('新配置' if is_new_arch else '旧配置')+' × '+('新增负载' if is_new_task else '回归负载')
        groups[tag]=[x for x in rows if (x['point'] not in OLD)==is_new_arch and (x['workload'] in NEW)==is_new_task]
    groups['新增负载（全部配置）']=[x for x in rows if x['workload'] in NEW]
    for w in ORDER:
        groups[SHORT[w]]=[x for x in rows if x['workload']==w]
    for p in POINTS:
        groups[p]=[x for x in rows if x['point']==p]
    summary=[dict(group=k,**stats(v)) for k,v in groups.items()]
    table('summary.csv',summary)
    lines=['# 冻结 CModel 的跨配置、跨负载验证','',
        '[交互热图](index.html) · [新增 20 组分析](new_points.md) · [方法与计时边界](../../benchmarks/generalization/README.md) · [目标阶段](pairs.csv) · [所有配对指标](metrics.csv) · [分组统计](summary.csv) · [架构排序](ranking.csv) · [两两比较](order.csv)','',
        f'全部 {len(rows)} 对执行通过功能、固件摘要和进程退出检查。K8 的 8 个 FP32 结果在全部运行中逐位一致。旧配置含 base、xy2、yx8 和 proof。全部配置均为单核香山、1 GHz。每项从复位独立运行，未按结果修改任何校准参数。','',
        '## 目标阶段周期误差','',
        '每项为 100 × (CModel / RTL − 1)，正号表示模型估计偏慢。各单元格等权，目标阶段按负载预先指定。旧回归中的 VecAdd 取卸载窗口，SAXPY 取并发窗口，和早期的全程 0.61% 指标口径不同。','',
        '|负载|'+'|'.join(POINTS)+'|','|---|'+'---:|'*len(POINTS)]
    for w in ORDER:
        lines.append('|'+SHORT[w]+'|'+''.join(f"{v['err_pct']:+.2f}%|" for v in rows if v['workload']==w))
    lines+=['','## 分组绝对百分比误差','','|组别|样本数|均值|中位数|P95|最大|','|---|---:|---:|---:|---:|---:|']
    for s in summary:
        lines.append('|{group}|{n}|{mape:.2f}%|{median:.2f}%|{p95:.2f}%|{maximum:.2f}%|'.format(**s))
    lines+=['','## 搜索代价','','每个负载在这 8 个点中选最快架构。损失按选中点的 RTL 周期相对 RTL 最快点的增幅计算。Top 3 取 CModel 前三再用 RTL 复选。最后一列分母为 RTL 差距超过 2% 的点对，分子为两端严格同序的对数。并列按设计点固定顺序选择。','',
            '|负载|模型最快|RTL 最快|Top 1 损失|Top 3 损失|同序／反向／含并列|差距 >2% 同序|','|---|---|---|---:|---:|---|---|']
    for r in ranked:
        lines.append('|{workload}|{model_best}|{rtl_best}|{top1_regret_pct:.2f}%|{top3_regret_pct:.2f}%|{same} / {reversed} / {tied}|{correct_over_2} / {gap_over_2}|'.format(**r))
    for label,items in [('全体',ranked),('固定 DDR 控制器频率',fixed)]:
        hits=sum(r['top1_regret_pct']==0 for r in items)
        correct=sum(r['correct_over_2'] for r in items)
        count=sum(r['gap_over_2'] for r in items)
        lines+=['',f'{label}的第一名命中 {hits}/{len(items)}。RTL 差距超过 2% 的点对中，严格同序 {correct}/{count}。']
    lines+=['','### 固定 DDR 控制器 200 MHz 的补充分析','','从已测矩阵中排除 ddr250，保留其余 7 个点。这是看到结果后增加的敏感性分析，沿用同一批样本。[排序数据](ranking_200mhz.csv) · [点对](order_200mhz.csv)','','|负载|模型最快|RTL 最快|Top 1 损失|Top 3 损失|','|---|---|---|---:|---:|']
    for r in fixed:
        lines.append('|{workload}|{model_best}|{rtl_best}|{top1_regret_pct:.3f}%|{top3_regret_pct:.3f}%|'.format(**r))
    lines+=['','## 相对默认架构的周期变化','','各端分别对同一负载的 base 归一化，正数表示变慢。下表列出两端变化差距最大的 7 项。[全部变化](changes.csv)','','|负载|配置|CModel 变化|RTL 变化|相差百分点（模型减 RTL）|','|---|---|---:|---:|---:|']
    for d in deltas[:7]:
        lines.append('|{workload}|{point}|{fast_change_pct:+.2f}%|{rtl_change_pct:+.2f}%|{change_error_pp:+.2f}|'.format(**d))
    lines+=['','## 分阶段检查','','[原始统计](stages.csv) 按每项 8 个点汇总。并发时 CPU 和 GPU 的计时可能重叠，误差不能相加。','','|负载|字段|MAPE|平均有符号误差|最大绝对误差|最大误差配置之一|','|---|---|---:|---:|---:|---|']
    for stage in stages:
        lines.append('|{workload}|{metric}|{mape:.2f}%|{bias:+.2f}%|{maximum:.2f}%|{worst}|'.format(**stage))
    lines+=['','## GPU 卸载窗口的误差分解','','下表取四核 GPU 点。差值为 CModel 减 RTL，单位为周期。卸载其余部分等于主机测得的卸载窗口减 GPU 计数，包含启动、同步及计时边界差异。K8 的后续部分还包括归约等操作。[非并发卸载窗口明细](offload.csv)','','|负载|GPU 差值|卸载其余部分差值|后续部分差值|合计差值|','|---|---:|---:|---:|---:|']
    for item in offload:
        if item['point']=='gpu4':
            total=sum(v for k,v in item.items() if k.startswith('delta_'))
            lines.append(('|{workload}|{delta_gpu:+d}|{delta_other_offload:+d}|{delta_after_offload:+d}|'+f'{total:+d}|').format(**item))
    lines+=['','## 固件全程与目标阶段对照','','仅比较两端都提供 total_soc_cycles 的相同样本。K8 未提供该指标。','',
            '|负载|目标阶段 MAPE|固件全程 MAPE|','|---|---:|---:|']
    for w in ORDER:
        full=[x for x in secondary if x['workload']==w and x['metric']=='total_soc_cycles']
        if full:
            lines.append(f"|{SHORT[w]}|{stats(groups[SHORT[w]])['mape']:.2f}%|{stats(full)['mape']:.2f}%|")
    full=[x for x in secondary if x['metric']=='total_soc_cycles']
    keys={(x['point'],x['workload']) for x in full}
    matched=[x for x in rows if (x['point'],x['workload']) in keys]
    require(len(full)==len(matched)==48,'incomplete firmware windows')
    lines.append(f"|相同的 {len(full)} 组|{stats(matched)['mape']:.2f}%|{stats(full)['mape']:.2f}%|")
    lines+=['','## 解释范围','','本轮为定向压力测试。样本集中在小工作集和短内核，未覆盖多核 CPU、大模型整层、板级硬件等。P95 用最近秩法，小样本可能等于最大值。新旧分组的误差差异同时受问题难度和硬件行为影响，不能单独证明过拟合。']
    (DEST/'report.md').write_text('\n'.join(lines)+'\n')
    heatmap(rows,ranked,summary)
    print('\n'.join(lines))

if __name__=='__main__':
    report()
