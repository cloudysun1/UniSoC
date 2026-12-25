"""Produce a readable offline report from the audited CSVs, without a simulator."""
import csv, json, statistics as st
from pathlib import Path
import argparse
DEST=Path(__file__).resolve().parents[2]/'results/confidence'
def load(path):
    with path.open(newline='') as f:
        return list(csv.DictReader(f))

def publish(tag):
    ci=json.loads((tag/'estimate.json').read_text())
    summary=load(tag/'summary.csv')
    pairs=load(tag/'pairs.csv')
    ranks=load(tag/'rank.csv')
    left=load(tag/'exclude.csv')
    def group(k):
        return [r for r in summary if r['group']==k]
    def pct(x):
        return f'{float(x):.2f}%'
    overall=group('all')[0]
    total=int(overall['n'])
    n=ci['architectures']
    assert total==n*24==len(pairs) and len(ranks)==24
    bykey={(r['point'],r['workload']):r for r in pairs}
    assert len(bykey)==total
    lo,hi=[op(float(r['mape']) for r in left) for op in (min,max)]
    worst=max(pairs,key=lambda r:abs(float(r['error'])))
    points=group('point')
    def span(rows):
        return ' 至 '.join(pct(op(float(r['mape']) for r in rows)) for op in (min,max))
    doc=[f'# SoC 配对验证 · {n} 个架构 × 24 个固定测试','',
         f"**平均绝对百分比误差（MAPE）为 {pct(ci['mean'])}**。按架构分层抽样的近似区间为 {pct(ci['lower'])} 至 {pct(ci['upper'])}，半宽 {ci['halfwidth']:.2f} 个百分点，{'达到' if ci['goal'] else '未达到'} 2 个百分点的精度目标。目标约束估计的不确定性，与模型合格门槛无关。",
         '',f"全部 {total} 对均通过功能、退出状态、配置和固件一致性校验。中位绝对误差 {pct(overall['median'])}，P95 为 {pct(overall['p95'])}，超过 10% 的有 {overall['over10']} 对（{pct(100*int(overall['over10'])/total)}）。平均有符号误差 {float(overall['bias']):+.2f}%，共 {overall['under']} 对低估周期。最大绝对误差来自 {worst['point']} 的 {worst['workload']}，CModel 为 {worst['cmodel']} 周期，RTL 为 {worst['rtl']} 周期，偏差 {float(worst['error']):+.2f}%。",
         '',f"各架构 MAPE 范围为 {span(points)}，各测试为 {span(group('workload'))}。每次去掉一个负载家族，剩余 20 项的 MAPE 为 {pct(lo)} 至 {pct(hi)}。该范围仅描述对负载组合的敏感性。",
         '',f"总体限定在 16 层合计 {ci['frame']:,} 个候选架构，每层无放回随机抽 {ci['per_stratum']} 个。固定 24 项等权，以每架构的平均值估计方差。采用有限总体修正和 Welch–Satterthwaite 近似（自由度 {ci['df']:.2f}）。为预定的三次查看，每次使用约 98.33% 双侧区间，目标为整体约 95% 覆盖。每层样本少，区间可能偏窄。未随机抽取应用，区间不涵盖换用新负载的风险。分组、尾部和排名为样本描述。", '',
         '以整机 RTL 的阶段周期为分母，偏差为 100 × (CModel / RTL − 1)。CPU 计循环，GPU 含发起和等待，并发计两端共同完成时间，Qwen 计投影含主机归约。每次整机复位，不含固件准备与启动到测量前的时间。Qwen 仅覆盖四个真实权重和激活的小块投影。各项均为短程序。','',
         '[交互矩阵](matrix.html) · [原始周期](pairs.csv) · [分组统计](summary.csv) · [逐测试排序](rank.csv) · [抽样清单](../draw.csv) · [预定方案](../../../benchmarks/confidence/PLAN.md)']
    def section(title,key):
        doc.extend(['','## '+title,'','| 分组 | 配对数 | MAPE | 中位绝对误差 | P95 | 最大 | 有符号均值 | 超过 10% 的对数 |',
                    '|---|---:|---:|---:|---:|---:|---:|---:|'])
        for r in group(key):
            doc.append('| '+' | '.join([r['name'],r['n']]+[pct(r[k]) for k in ('mape','median','p95','maximum','bias')]+[r['over10']])+' |')
    section('按负载家族','family')
    def mape(rows):
        return st.mean(abs(float(r['error'])) for r in rows)
    byround=[pct(mape(r for r in pairs if int(r['rep'])==i)) for i in range(n//16)]
    matching=sum(all(bykey[p['name'],'v23'][k]==bykey[p['name'],'q31'][k] for k in ('rtl','cmodel')) for p in points)
    doc.extend(['','## 负载权重与重复性','',
        f"按抽样轮次拆开，每轮各取 16 层中的一个架构，MAPE 依次为 {'、'.join(byround)}。这些轮次只用于描述样本差异。", '',
        f"v23 与 q31 的输入和权重不同，投影形状均为 4×4096。在 {matching}/{n} 个架构上，两项在各自模拟器中的投影周期均完全相同。去掉 q31，将余下 23 项等权，得到 {pct(mape(r for r in pairs if r['workload']!='q31'))}。若去掉全部 Qwen 项，将其余 20 项等权，得到 {pct(mape(r for r in pairs if r['family']!='Qwen slice'))}。主估计仍遵循原定权重。"])
    doc.extend(['','## CModel 筛选的代价','',
        f"逐测试在同一批 {n} 个实测架构中按 CModel 周期从小到大筛选，平局按编号，然后取候选中 RTL 最快者。损失为该点比同批 RTL 最快点多用的周期百分比。每个测试等权，有并列最优时任一最优点均算命中。", '',
        '| 候选数 | 命中最优 | 损失 ≤ 2% | 平均损失 | 中位损失 | 最坏损失 |','|---:|---:|---:|---:|---:|---:|'])
    for k in (1,3,5):
        losses=[float(r[f'loss{k}']) for r in ranks]
        doc.append(f"| {k} | {losses.count(0)}/24 | {sum(v<=2+1e-9 for v in losses)}/24 | {pct(st.mean(losses))} | {pct(st.median(losses))} | {pct(max(losses))} |")
    gaps=sum(int(r['gap_pairs']) for r in ranks)
    same=sum(int(r['same']) for r in ranks)
    agreement=pct(100*same/gaps) if gaps else '无符合条件的架构对'
    doc.extend(['',f"在同一测试内，将 RTL 周期相差超过较快者 2% 的架构两两比较。合计 {gaps} 对中，CModel 严格同序 {same} 对（{agreement}）。模型平局计为未判对。各对并不独立。此处只验证周期筛选，未检验 PPA 或全空间最优。"])
    flat=[r['workload'] for r in ranks if int(r['gap_pairs'])==0]
    if flat:
        relevant=[r for r in ranks if int(r['gap_pairs'])>0]
        doc.extend(['',f"其中 {'、'.join(flat)} 没有 RTL 性能差距超过 2% 的架构对。只看其余 {len(relevant)} 项，前五复选命中最优 {sum(float(r['loss5'])==0 for r in relevant)} 项，损失不超过 2% 的有 {sum(float(r['loss5'])<=2+1e-9 for r in relevant)} 项。"])
    for x in sorted(ranks,key=lambda r:-float(r['loss5']))[:1]:
        w=x['workload']
        order=sorted((r for r in pairs if r['workload']==w),key=lambda r:(int(r['cmodel']),r['point']))
        best=next(i for i,r in enumerate(order) if r['point']==x['rtl'])
        doc.extend(['',f"前五复选的最大损失来自 {w}。RTL 最快点 {x['rtl']} 为 {order[best]['rtl']} 周期，在 CModel 列表排第 {best+1}。前五候选中 RTL 最快为 {min(int(r['rtl']) for r in order[:5])} 周期，损失 {pct(x['loss5'])}。"])
    section('设备或子阶段计数（不并入主指标）','device')
    section('逐测试','workload')
    section('逐架构','point')
    (tag/'report.md').write_text('\n'.join(doc)+'\n')
    work=[r['name'] for r in group('workload')]
    draw={r['name']:r for r in load(DEST/'draw.csv')}
    data=[]
    for r in points:
        p=r['name']
        meta=draw[p]
        label=' · '.join(f"{k}={v}" for k,v in list(meta.items())[6:])
        data.append([p,label,[[int(bykey[p,w]['cmodel']),int(bykey[p,w]['rtl'])] for w in work]])
    page=Path(__file__).with_name('matrix.html').read_text()
    for key,value in [('TITLE',doc[0][2:]),('WORK',json.dumps(work)),('DATA',json.dumps(data)),('MEAN',pct(ci['mean']))]:
        page=page.replace('@'+key+'@',value)
    (tag/'matrix.html').write_text(page)

if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('architectures',type=int,choices=[32,48,64])
    publish(DEST/('look'+str(parser.parse_args().architectures)))
