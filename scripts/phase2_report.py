"""Check Phase 2 captures and produce the paired SoC report from raw measurements."""
import configparser
import csv
import itertools
import json

from phase2_run import ROOT, OUT
from phase2_traffic import analyze, origins
import run_compare as rc
from phase2_gpu_check import CASES, DEST
from phase2_probe_report import collect_probes, probe_report, PROBES
from phase2_training import MODES, TRAIN
from phase2_flush import NAME as PROBE, DEST as PROBE_DIR

DEFAULT = [w['name'] for w in rc.WORKLOADS]
ALT = ['04_offset','05_reverse']
POINTS = {'xy8':'','xy2':'shallow','yx8':'yx','holdout':'holdout'}
STEPS = {'before':'Phase 1', 'tracker':'GPU 桥', 'stream':'流预取',
         'ni':'出口及响应槽', 'llc':'L3 预取入队', 'round1':'首轮含 BOP 顺序', 'round2':'第二轮', 'fast':'本轮最终'}
GPU = 'concurrent_gpu_cycles'
CPU = 'cpu_stream_cycles'
TOTAL = 'total_soc_cycles'
SOLO = 'solo_gpu_cycles'
KEYS = (GPU,CPU,'concurrent_total_cycles',TOTAL)


def read(path):
    return json.loads(path.read_text())


def verify(condition, info):
    if not condition:
        raise ValueError(info)


def load(folder, name, model, capture):
    rtl = model=='rtl'
    path = folder/model
    log = path/(name+('_rtl.log' if rtl else '_gem5.log'))
    raw = log.read_text()
    metrics = rc.parse_metrics(raw)
    verify('[PASS] '+name in raw and metrics.get('errors')==0 and metrics[TOTAL]>0,log)
    if rtl:
        stat = read(path/(name+'_rtl_stats.json'))
        verify(stat['exited'] and stat['exit_code']==0 and stat['sim_cycles']==stat['soc_cycles_reg'],log)
    else:
        data = read(path/(name+'.json'))
        if model in MODES:
            verify(data['extra']==['--stream-training',model],log)
        if model in ('mmio_off','sbuffer_off'):
            switch = '--disable-mmio-service' if model=='mmio_off' else '--disable-sbuffer-model'
            verify(data['extra']==[switch],log)
        if model=='unmodeled':
            verify(data['extra']==['--disable-cmo-service'],log)
        verify(metrics==data['metrics'] and data['mode']==('rtl' if model=='hybrid' else 'fast'),log)
        verify("cause='SoC SIM_EXIT' code=0" in raw,log)
    result = dict(metrics=metrics, stats=({'rtl_'+k:v for k,v in stat.items()} if rtl else data['stats']))
    if capture:
        short = name in ALT
        if name in PROBES:
            launches = 4 if name in (PROBES[1],PROBES[3]) else 0
        else:
            launches = 0 if name==PROBE else 1 if name in CASES else min(2,int(name[:2])-1)
        trace = analyze(path/(name+'.csv'), launches,
                        1024 if short else 4096,0x90106000 if short else 0x90100000)
        verify(trace['injected']==trace['completed'],(log,trace))
        for op,k in [('R','read'),('W','write')]:
            field = 'rtl_mem_'+k+'_reqs' if rtl else 'gem5_noc_mem'+k.title()+'s'
            verify(trace['accepted'].get(op,0)==result['stats'][field],(log,op))
        result['trace'] = trace
    return result


def collect():
    summary = {}
    untraced = read(ROOT/'results/phase2/no_trace/partial_summary.json')
    phase1 = read(ROOT/'results/memory_calibration/comparison_summary.json')
    base = rc.load_config(ROOT/"configs/soc_arch.yaml")["noc"]
    # Verify the original controller, sources, binaries and captures by
    # content. Live builds still use rc.check_memory's freshness checks.
    from arch_archive import verify_phase2
    verify_phase2()
    verify(base['routing']=='xy_dor' and base['router_fifo_depth']==8,'Expected default XY8')
    for point,folder in POINTS.items():
        d = OUT/folder
        cfg = base
        if point in ('xy2','yx8'):
            cfg = read(d/'rtl/Constellation.json')
            expected = dict(base,router_fifo_depth=2) if point=='xy2' else dict(base,routing='yx_dor')
            verify(cfg==expected,point)
        summary[point] = {}
        for name in ALT if point=='holdout' else DEFAULT:
            models = ['rtl','before','fast','hybrid']
            if point=='xy8' and name==DEFAULT[2]:
                models.extend(list(STEPS)[1:-3])
            items = {m:load(d,name,m,m!='rtl' or point in ('xy8','holdout')) for m in models}
            for m in models:
                if m=='rtl':
                    continue
                ini = configparser.ConfigParser(interpolation=None,strict=False)
                ini.read(d/m/(name+'_m5out/config.ini'))
                params = ini['system.soc_noc']
                verify(params.getint('fifo_depth')==cfg['router_fifo_depth'] and
                       params.getboolean('y_first')==(cfg['routing']=='yx_dor') and
                       params.getint('router_bits')==cfg['router_payload_bits'] and
                       params.getint('vcs')==cfg['virtual_channels'] and
                       params.getint('rows')==cfg['rows'] and params.getint('cols')==cfg['cols'] and
                       params['memory_library'].endswith('libddr_rtl.so' if m=='hybrid'
                                                        else 'libddr_fast.so'),(point,name,m))
                if 'trace' in items['rtl']:
                    def signature(which):
                        return [x['address_multiset'] for x in items[which]['trace'].get('launches',[])]
                    verify(signature(m)==signature('rtl'),(point,name,m,'GPU traffic'))
            if point=='xy8':
                verify(untraced[name]['cmodel']['passed'],name)
                counts = untraced[name]['cmodel']['metrics']
                verify(all(counts[k]==v for k,v in items['fast']['metrics'].items()),(name,'trace'))
                for cur,prev in [('rtl','rtl'),('before','fast')]:
                    got = {**items[cur]['metrics'],**items[cur]['stats']}
                    old = phase1[name][prev]['metrics'].copy()
                    for counts in (got,old):
                        counts.pop('gem5_hostSeconds',None)
                    verify(got==old,(point,name,cur))
            if point=='xy8' and name==DEFAULT[2]:
                items['round1'] = load(OUT/'round1',name,'fast',True)
                items['round2'] = read(OUT/'round2/summary.json')['points']['xy8'][name]['fast']
            if 'hybrid' in items:
                verify(items['fast']['metrics']==items['hybrid']['metrics'],(point,name,'controller'))
                verify(items['fast']['trace']==items['hybrid']['trace'],(point,name,'traffic'))
            summary[point][name] = items
    summary['gpu_validation'] = {}
    for name in CASES:
        items = {m:load(DEST,name,m,True) for m in ('rtl','previous','fast','hybrid')}
        verify(items['fast']['metrics']==items['hybrid']['metrics'],(name,'GPU controller'))
        verify(items['fast']['trace']==items['hybrid']['trace'],(name,'GPU traffic'))
        sig = {x['trace']['launches'][0]['address_multiset'] for x in items.values()}
        verify(len(sig)==1,(name,'GPU address mismatch'))
        summary['gpu_validation'][name] = items
    summary['control'] = {}
    for group in ('xy8', 'holdout', 'gpu_validation'):
        for name, items in summary[group].items():
            if name == DEFAULT[0]:
                continue
            ctrl = load(OUT/'control', name, 'unmodeled', True)
            for launch, ref in zip(ctrl['trace']['launches'], items['rtl']['trace']['launches']):
                verify(launch['address_multiset']==ref['address_multiset'], (name,'control GPU traffic'))
            summary['control'][name] = ctrl
    summary['training'] = {m:load(TRAIN,DEFAULT[2],m,True) for m in MODES}
    for label, v in summary['training'].items():
        name = DEFAULT[2]
        origin = origins(TRAIN/label/(name+'.csv'),TRAIN/label/(name+'.origin.csv'))
        verify(sum(origin['outside'].values())==v['trace']['stream_outside_reads'], label)
        v['origin'] = origin
    selected = summary['xy8'][DEFAULT[2]]['fast']
    verify(summary['training']['filtered']['metrics']==selected['metrics'],'Training profile')
    verify(summary['training']['filtered']['trace']==selected['trace'],'Training trace')
    probe = {m:load(PROBE_DIR,PROBE,m,True) for m in ('rtl','unmodeled','fast','hybrid')}
    ref = probe['rtl']['metrics']
    unmodeled = probe['unmodeled']['metrics']
    costs = [round((ref[k]-unmodeled[k])/256)
             for k in ('absent_cycles','clean_cycles','dirty_cycles')]
    verify(costs == [20,55,64],('Recheck CMO cost calibration',costs))
    verify(probe['fast']['metrics']==probe['hybrid']['metrics'],PROBE)
    verify(probe['fast']['trace']==probe['hybrid']['trace'],PROBE)
    summary['handoff'] = probe
    collect_probes(summary,load,verify,DEFAULT[0])
    return summary


def network():
    total = flits = 0
    for fabric in ['constellation','xy_dor_2_2','yx_dor_8_2']:
        for suffix in ['','_ddr']:
            path = OUT/'network'/(fabric+suffix+'.csv')
            with path.open() as f:
                rows = list(csv.DictReader(f))
            verify(len({r['case'] for r in rows})==len(rows)==18,path)
            for r in rows:
                verify(all(int(r[k])==0 for k in ('inject_mismatch','delivery_mismatch','max_cycle_delta'))
                       and r['rtl_stalls']==r['popnet_stalls'] and r['rtl_last']==r['popnet_last']
                       and r['rtl_latency']==r['popnet_latency'] and int(r['flits'])>0,(path,r))
                total += 1
                flits += int(r['flits'])
    return dict(cases=total,flits=flits)


def memory():
    with (OUT/'memory/sweep/metrics.csv').open() as f:
        cases = list(csv.DictReader(f))
    verify(len(cases)==len({(r['point'],r['case']) for r in cases})==288,'memory coverage')
    verify(all(r['passed']=='1' for r in cases),'memory limits')
    exact = sum(r['admission_diff']==r['response_diff']=='0' and r['commands_equal']=='1'
                for r in cases)
    verify(exact==len(cases), ('controller timing', exact))
    return dict(cases=len(cases), exact=exact)



def pct(x,y):
    return f'{(x/y-1)*100:+.2f}%'


def metrics(items, k):
    return {m:v['metrics'][k] for m,v in items.items()}


def compare(items, key):
    v = metrics(items,key)
    r,b,f = v['rtl'],v['before'],v['fast']
    return f'|{key}|{r}|{b}|{pct(b,r)}|{f}|{pct(f,r)}|'


def ranks(data):
    rows = []
    for key in KEYS:
        for a,b in itertools.combinations(['xy8','xy2','yx8'],2):
            x,y = (metrics(data[p][DEFAULT[2]],key) for p in (a,b))
            dr,df = (y[m]-x[m] for m in ('rtl','fast'))
            label = '同向' if dr*df>0 else '逆序' if dr*df<0 else '并列' if dr==df else '单侧并列'
            rows.append(f"|{key}|{a} → {b}|{pct(y['rtl'],x['rtl'])}|{pct(y['fast'],x['fast'])}|{label}|")
    return rows


def report(data, net, mem):
    lines = ['# Phase 2 整机校准与跨配置验证','',
             '所有误差按 (CModel / 对应 RTL − 1) × 100% 计算。周期取固件计数器。校准前为 Phase 1 快速模型，校准后为同一组参数下的快速模型。','',
             '默认点的三个固件均复现 Phase 1 的全部 RTL 和校准前计数器。当前快速模型开关探针的固件指标相同。三个设计点九组和默认点新增十三组测试中，快速与混合 CModel 的固件计数器和分源统计逐项相同。','',
             f"独立内存回归 {mem['exact']} 组的接受、响应和 DFI 命令时序一致。另有 32 组刷新定向测试由 `make phase2-check` 运行。",'',
             f"独立网络 {net['cases']} 组，共 {net['flits']:,} 个 flit。注入、到达和阻塞检查均通过。测试范围见[方法说明](../../docs/phase2.md)。",'']
    prev = read(OUT/'round2/summary.json')['points']
    lines.extend(['## 默认配置整机汇总','',
                  '01 至 08 的全程按固件等权统计，09 至 16 单列。固件全程可能掩盖局部时间差。','',
                  '|固件|RTL|第二轮|原误差|第三轮|新误差|','|---|---:|---:|---:|---:|---:|'])
    per_run = []
    for group in ('xy8','holdout','gpu_validation'):
        for name, items in data[group].items():
            r, b, f = (v['metrics'][TOTAL] for v in
                       (items['rtl'],prev[group][name]['fast'],items['fast']))
            verify(prev[group][name]['rtl']['metrics']==items['rtl']['metrics'],(name,'RTL baseline'))
            lines.append(f'|{name}|{r}|{b}|{pct(b,r)}|{f}|{pct(f,r)}|')
            per_run.append((abs(b/r-1)*100,abs(f/r-1)*100))
    for label, values in zip(('第二轮','第三轮'),zip(*per_run)):
        lines.extend(['',f'{label}全程平均绝对百分比误差为 {sum(values)/len(values):.2f}%，最大绝对误差为 {max(values):.2f}%。'])
    lines.append('')
    header = ['|指标|RTL|校准前|原误差|校准后|新误差|','|---|---:|---:|---:|---:|---:|']
    for name,items in data['xy8'].items():
        lines.extend(['## '+name,'']+header)
        for key in items['rtl']['metrics']:
            if key.endswith('cycles') or key.startswith('conc_dram'):
                lines.append(compare(items,key))
        lines.append('')
    items = data['xy8'][DEFAULT[2]]
    lines.extend(['## 03 逐步加入机制','',
                  '每行包含上面已启用的改动。顺序会影响差值，不能把每一步当作独立贡献。','',
                  '|累计改动|单跑 GPU|并发 GPU|并发误差|CPU Stream|CPU 误差|固件全程|',
                  '|---|---:|---:|---:|---:|---:|---:|'])
    ref = items['rtl']['metrics']
    for m,label in STEPS.items():
        v = items[m]['metrics']
        lines.append(f"|{label}|{v[SOLO]}|{v[GPU]}|{pct(v[GPU],ref[GPU])}|{v[CPU]}|{pct(v[CPU],ref[CPU])}|{v[TOTAL]}|")
    lines.extend(['','## 单跑 GPU 的访问次序','',
                  '默认配置和留出测试的各次 GPU 启动都已逐一核对读写请求的地址、长度和重数。表中为 GPU 独占内存窗口。','',
                  '|负载|模型|读/写|写峰值在途|读写切换|CPU 请求|',
                  '|---|---|---:|---:|---:|---:|'])
    for name in DEFAULT[1:]+ALT:
        for m in ('rtl','before','fast'):
            v = data['holdout' if name in ALT else 'xy8'][name][m]['trace']['launches'][0]
            lines.append(f"|{name[:2]}|{m}|{v['R']['count']}/{v['W']['count']}|{v['W']['peak']}|{v['direction_changes']}|{v['cpu_accepts']}|")
    lines.extend(['','## 同一 SAXPY 内核在不同固件中的单跑表现','',
                  '顺序比较以各自 03 的单跑为参照，逐项比较注入的读写方向、地址与拍数，忽略时间。读写切换按 DDR 接收顺序统计。开始时刻为首笔 GPU 请求注入时刻。','',
                  '|负载|模型|开始时刻|顺序同 03|读写切换|平均读接收到响应|设备周期|',
                  '|---|---|---:|---|---:|---:|---:|'])
    for name in [DEFAULT[2],*ALT]:
        for m in ('rtl','fast','hybrid'):
            row = data['holdout' if name in ALT else 'xy8'][name][m]
            first = row['trace']['launches'][0]
            ref = data['xy8'][DEFAULT[2]][m]['trace']['launches'][0]
            same = '是' if first['issue_order']==ref['issue_order'] else '否'
            lines.append(f"|{name[:2]}|{m}|{first['start']}|{same}|{first['direction_changes']}|{first['R']['m_d']}|{row['metrics'][SOLO]}|")
    lines.extend(['','## 03 并发 GPU 请求窗口','',
                  '从第二次启动的首笔 GPU 请求开始，到其最后一个 DDR 响应。每列的读和写以斜线分隔。延迟是每笔请求的平均 SoC 周期。','',
                  '|模型|GPU 读/写|峰值在途读/写|注入到 AXI 接收|AXI 接收到响应|同期 CPU 请求|主设备切换|读写切换|',
                  '|---|---:|---:|---:|---:|---:|---:|---:|'])
    sources = {'rtl':'RTL',**STEPS}
    for m,label in sources.items():
        v = items[m]['trace']['launches'][1]
        pairs = '|'.join(f"{v['R'][k]}/{v['W'][k]}" for k in ['count','peak','i_m','m_d'])
        lines.append(f"|{label}|{pairs}|{v['cpu_accepts']}|{v['source_changes']}|{v['direction_changes']}|")
    lines.extend(['','## 03 全程 CPU 流地址区间','',
                  '统计整个固件访问附近区间的 CPU 请求。该区间包含两个数组前后的推测读取，和固件并发计数器的时间及地址范围不同。','',
                  '|模型|读请求|数组内不同地址|数组外不同地址|其中低于 A 首址|写请求|',
                  '|---|---:|---:|---:|---:|---:|'])
    for m,label in sources.items():
        v = items[m]['trace']
        lines.append(f"|{label}|{v['stream_reads']}|{v['stream_inside_unique']}|{v['stream_outside_unique']}|{v['stream_below_a']}|{v['stream_writes']}|")
    for name,items in data['holdout'].items():
        lines.extend(['','## 留出负载 '+name,'']+header+[compare(items,k) for k in (SOLO,*KEYS)])
    lines.extend(['','## 第三轮 GPU 验证','',
                  '各组使用同一固件和内核，核验 GPU 请求地址、方向、长度和重数。下表只计算 GPU 设备周期。','',
                  '|负载|RTL|第二轮|原误差|第三轮|新误差|RTL 读写切换|模型读写切换|',
                  '|---|---:|---:|---:|---:|---:|---:|---:|'])
    previous = read(OUT/'round2/summary.json')['points']
    for name in [DEFAULT[1],DEFAULT[2],*ALT,*CASES]:
        if name in CASES:
            items = data['gpu_validation'][name]
            prev = previous['gpu_validation'][name]['fast']
        else:
            group = 'holdout' if name in ALT else 'xy8'
            items = data[group][name]
            prev = previous[group][name]['fast']
        key = SOLO if name in ALT+[DEFAULT[2]] else 'gpu_cycles'
        r,b,f = (v['metrics'][key] for v in (items['rtl'],prev,items['fast']))
        switches = [items[m]['trace']['launches'][0]['direction_changes'] for m in ('rtl','fast')]
        lines.append(f"|{name}|{r}|{b}|{pct(b,r)}|{f}|{pct(f,r)}|{switches[0]}|{switches[1]}|")
    lines.extend(['','## 首次加载训练的分步实验','',
                  '固定本轮 GPU 桥，按顺序加入约束。来源取 DDR 入口的 XS 请求元数据。数组外列按请求数统计。','',
                  '|训练条件|并发 GPU|CPU Stream|数组外读|流预取|BOP|其他|低于 A 首址|',
                  '|---|---:|---:|---:|---:|---:|---:|---:|'])
    labels = ['接受请求时训练','限制首次发射','补排队受阻的未命中','补数据 bank 冲突的未命中','训练队列入队前过滤重放']
    for label, item in zip(labels,data['training'].values()):
        counts = item['origin']['outside']
        total = sum(counts.values())
        stream,bop = counts.get('SStream',0),counts.get('HWP_BOP',0)
        v = item['metrics']
        lines.append(f"|{label}|{v[GPU]}|{v[CPU]}|{total}|{stream}|{bop}|{total-stream-bop}|{item['trace']['stream_below_a']}|")
    lines.extend(['','## 全程与计算窗口','',
                  '03、04、05 只扣除并发窗口，其余负载扣除从卸载到等待完成的窗口。窗口外含初始化、缓存维护、结果检查等，03 至 05 还含单跑。','',
                  '|负载|RTL 全程|模型全程|全程误差|RTL 窗口外|模型窗口外|窗口外差值|',
                  '|---|---:|---:|---:|---:|---:|---:|'])
    for group in ['xy8','holdout','gpu_validation']:
        for name,items in data[group].items():
            if name==DEFAULT[0]:
                continue
            window = 'concurrent_total_cycles' if name in ALT+[DEFAULT[2]] else 'offload_wall_cycles'
            r,f = (items[m]['metrics'] for m in ('rtl','fast'))
            ro,fo = r[TOTAL]-r[window],f[TOTAL]-f[window]
            lines.append(f"|{name}|{r[TOTAL]}|{f[TOTAL]}|{pct(f[TOTAL],r[TOTAL])}|{ro}|{fo}|{fo-ro:+}|")
    lines.extend(['','## 09 缓存维护探针','',
                  '与 GPU 测试共用 16 KiB 窗口。每轮执行 256 条 cbo.flush。两次 absent 分别在脏行和干净行被清理后立即重复操作。','',
                  '|指标|RTL|未增加维护开销|快速模型|误差|差值|','|---|---:|---:|---:|---:|---:|'])
    for k,v in data['handoff']['rtl']['metrics'].items():
        if k.endswith('_cycles'):
            f = data['handoff']['fast']['metrics'][k]
            old = data['handoff']['unmodeled']['metrics'][k]
            lines.append(f"|{k}|{v}|{old}|{f}|{pct(f,v)}|{f-v:+}|")
    lines.extend(['','## 维护开销对独立负载的影响','',
                  '09 探针给出缺失、干净、脏行的每行额外开销 20、55、64 拍。以下负载未参与这三项参数的计算。','',
                  '|负载|RTL 全程|加入前|原误差|加入后|新误差|','|---|---:|---:|---:|---:|---:|'])
    old = data['control']
    for group in ['xy8','holdout','gpu_validation']:
        for name,items in data[group].items():
            if name==DEFAULT[0]:
                continue
            v = metrics(items,TOTAL)
            r,b,f = v['rtl'],old[name]['metrics'][TOTAL],v['fast']
            lines.append(f"|{name}|{r}|{b}|{pct(b,r)}|{f}|{pct(f,r)}|")
    lines.extend(['','## 维护开销与单跑 SAXPY 的时序敏感性','',
                  '各行使用同一模型二进制，关闭组只关闭额外维护开销。切换统计从首笔 GPU 请求至最后一次 DDR 响应。','',
                  '|固件|关闭时注入|开启时注入|关闭时切换|开启时切换|关闭时设备周期|开启时设备周期|RTL 设备周期|',
                  '|---|---:|---:|---:|---:|---:|---:|---:|'])
    for name in [DEFAULT[2], *ALT]:
        items = data['holdout' if name in ALT else 'xy8'][name]
        a,b = (v['trace']['launches'][0] for v in (old[name], items['fast']))
        lines.append(f"|{name}|{a['start']}|{b['start']}|{a['direction_changes']}|{b['direction_changes']}|"
                     f"{old[name]['metrics'][SOLO]}|{items['fast']['metrics'][SOLO]}|{items['rtl']['metrics'][SOLO]}|")
    lines.extend(probe_report(data,pct))
    lines.extend(['','## NoC 设计点','',
                  'xy8 是默认配置。xy2 只改 FIFO 深度，yx8 只改路由顺序。所有点使用各自整机 RTL 作为分母。','',
                  '|设计点|负载|指标|RTL|校准前|原误差|校准后|新误差|',
                  '|---|---|---|---:|---:|---:|---:|---:|'])
    for point in ['xy8','xy2','yx8']:
        for name,items in data[point].items():
            keys = (TOTAL,) if name==DEFAULT[0] else ('gpu_cycles',TOTAL) if name==DEFAULT[1] else (SOLO,*KEYS)
            lines.extend(f'|{point}|{name[:2]}'+compare(items,k) for k in keys)
    lines.extend(['','## 03 排序检查','',
                  '变化量相对箭头左端。负值代表周期减少。按原始周期严格比较，接近零的差异也计入，不能据此认定微小收益可复现。','',
                  '|指标|设计点|RTL 变化|快速模型变化|排序|','|---|---|---:|---:|---|',*ranks(data),''])
    return '\n'.join(lines)


if __name__=='__main__':
    net = network()
    mem = memory()
    data = collect()
    content = report(data,net,mem)
    (OUT/'summary.json').write_text(json.dumps(dict(network=net,memory=mem,points=data),indent=2)+'\n')
    (OUT/'report.md').write_text(content)
    print('Validated captures and counters.',net,mem,'Reversed:',content.count('逆序'),
          'Ties on one side only:',content.count('单侧并列'))
