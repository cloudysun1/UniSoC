"""Check CPU timing boundaries, store masks, launch phases and host service."""
import csv
from collections import Counter

from phase2_probes import DEST, PROBES, refresh_period
from phase2_run import OUT


def rows(path):
    with path.open() as stream:
        return list(csv.DictReader(stream))


def store_window(folder, name, items, verify):
    # The two firmware images have one CSR pair separated by the
    # measured store count. Do not infer boundaries from UART times.
    rtl = items['rtl']['metrics']
    events = rows(folder/'rtl'/(name+'.host.csv'))
    csr = [int(r['cycle']) for r in events if r['event']=='csr']
    counter = [int(r['cycle']) for r in events if r['event']=='counter_read']
    pairs = [(a,b) for a,b in zip(csr,csr[1:]) if b-a==rtl['seq_32k_wr_cycles']]
    verify(len(pairs)==1 and len(counter)==65, (name, pairs, len(counter)))
    start, end = pairs[0]
    def inside(r):
        return 0x82001000 <= int(r['addr'],16) < 0x82009000
    masks = [r for r in rows(folder/'rtl'/(name+'.masks.csv'))
             if inside(r) and start <= int(r['cycle']) < end]
    alloc = [r for r in masks if r['allocation']=='1']
    verify(len(alloc)==len({r['addr'] for r in alloc})==512, name)
    full = (1 << 64) - 1
    for r in alloc:
        verify((int(r['mask'],16)==full)==(r['full']=='1'),r)
    partial = Counter(r['addr'] for r in alloc if r['full']=='0')
    merged = Counter(r['addr'] for r in masks if r['allocation']=='0')
    def reads(model):
        return Counter(r['addr'] for r in rows(folder/model/(name+'.csv'))
                       if r['point']=='I' and r['src']=='0' and r['op']=='R' and inside(r))
    verify(partial==reads('rtl'), (name,'partial store DDR addresses'))
    if name.startswith('01'):
        verify(partial==merged, (name,'store merge'))
        masks_by_addr = {}
        for r in masks:
            a = r['addr']
            masks_by_addr[a] = masks_by_addr.get(a,0) | int(r['mask'],16)
        verify(all(v==full for v in masks_by_addr.values()),name)
    return dict(start=start, end=end, last_mmio=counter[63],
                overlapping=sum(start<=t<end for t in counter[:64]),
                first_allocation=int(alloc[0]['cycle']), partial=sum(partial.values()),
                merged=sum(merged.values()), reads=sum(reads('fast').values()))


def store_sweep(verify):
    # Sweep regions are disjoint. The firmware also reads them back, so
    # count all DDR reads, without attributing every read to a store.
    name = PROBES[0]
    masks = rows(DEST/'rtl'/(name+'.masks.csv'))
    reads = {m: [int(r['addr'], 16) for r in rows(DEST/m/(name+'.csv'))
                 if r['point']=='I' and r['src']=='0' and r['op']=='R']
             for m in ('rtl', 'sbuffer_off', 'fast')}
    sweep = []
    for i in range(5):
        start = 0x82001000 + i * 0x40000
        end = start + (4096 << i)
        alloc = [r for r in masks if r['allocation']=='1' and start <= int(r['addr'],16) < end]
        expected = set(range(start, end, 64))
        verify(len(alloc)==len(expected) and {int(r['addr'],16) for r in alloc}==expected,
               (name, i, 'store lines'))
        for r in alloc:
            verify((int(r['mask'],16)==(1<<64)-1)==(r['full']=='1'),r)
        partial = {int(r['addr'],16) for r in alloc if r['full']=='0'}
        verify(partial.issubset(reads['rtl']), (name, i, 'partial store DDR addresses'))
        counts = {m:sum(start <= a < end for a in addrs) for m,addrs in reads.items()}
        sweep.append(dict(kib=4<<i, lines=len(alloc), partial=len(partial), **counts))
    return sweep


def collect_probes(data, load, verify, main):
    tests = {}
    for name in PROBES:
        items = {m:load(DEST,name,m,True) for m in ('rtl','round2','fast','hybrid')}
        control = 'mmio_off' if name in (PROBES[2],PROBES[5],PROBES[6]) else 'sbuffer_off'
        if name not in (PROBES[1],PROBES[3]):
            items[control] = load(DEST,name,control,True)
        for key in ('metrics','trace'):
            verify(items['fast'][key]==items['hybrid'][key],(name,key))
        if name in (PROBES[1],PROBES[3]):
            for i in range(4):
                sig = {v['trace']['launches'][i]['address_multiset'] for v in items.values()}
                verify(len(sig)==1,(name,i))
        tests[name] = items
    data['probes'] = tests
    data['store_sweep'] = store_sweep(verify)
    data['windows'] = {
        main:store_window(OUT, main, data['xy8'][main],verify),
        PROBES[4]:store_window(DEST, PROBES[4], tests[PROBES[4]],verify),
    }
    ctl, snap = (tests[PROBES[i]] for i in (6,5))
    def incremental(items,key,prior=None):
        def value(model):
            m = items[model]['metrics']
            return m[key] - (m[prior] if prior else 0)
        return round((value('rtl')-value('mmio_off'))/32)
    costs = [incremental(ctl,'dcr_cycles'),incremental(ctl,'ctrl_cycles'),incremental(ctl,'status_cycles'),
             incremental(snap,'snapshot_64_cycles','snapshot_32_cycles')]
    verify(costs==[41,64,16,15], ('MMIO calibration changed',costs))
    data['mmio_costs'] = dict(zip(('dcr_write','ctrl_write','device_read','counter_read'), costs))
    verify(data['windows'][PROBES[4]]['overlapping']==0, 'Unisolated store probe')
    period = refresh_period()
    for model in ('rtl', 'fast'):
        for i, launch in enumerate(tests[PROBES[3]][model]['trace']['launches']):
            target = (6+11*i)*period + (6500 if i%2 else 2400)
            verify(launch['start']>=target, ('Early GPU request',model,i))



def probe_report(data, pct):
    tests = data['probes']
    out = ['','## 顺序写计时边界','',
           '通过连续两次 RTL CSR 事件的周期差定位写入窗口。重叠列只统计前一段的 64 个外设计数器读请求。14 在写计时前加了 I/O 屏障。','',
           '|固件|开始|结束|前段最后一次读注入|重叠笔数|首次写缺失分配|RTL 部分覆盖|RTL 合并|模型 DDR 读|',
           '|---|---:|---:|---:|---:|---:|---:|---:|---:|']
    for name, d in data['windows'].items():
        out.append(f"|{name}|{d['start']}|{d['end']}|{d['last_mmio']}|{d['overlapping']}|"
                   f"{d['first_allocation']}|{d['partial']}|{d['merged']}|{d['reads']}|")
    out.extend(['','## 10 顺序写的覆盖范围和读流量','',
                '逐行检查 RTL 分配地址和掩码，确认所有部分覆盖行均有对应的 DDR 读。读请求按缓冲区统计，包含写后校验阶段。','',
                '|KiB|RTL 分配行|RTL 部分覆盖行|RTL 读|关闭写缓冲区策略时的模型读|当前模型读|',
                '|---:|---:|---:|---:|---:|---:|'])
    for d in data['store_sweep']:
        out.append(f"|{d['kib']}|{d['lines']}|{d['partial']}|{d['rtl']}|{d['sbuffer_off']}|{d['fast']}|")
    out.extend(['','## 独立探针与上一轮模型对照','',
                '10 依次写入互不重叠的冷缓冲区。11 以自然速度重复启动，13 在写 START 前等待同一目标时刻。12 是连续读写，16 在读 STATUS 后加屏障。15 和 16 用于测量 MMIO 服务开销。','',
                '|固件|指标|RTL|上一轮|原误差|本轮|新误差|',
                '|---|---|---:|---:|---:|---:|---:|'])
    for name,items in tests.items():
        for k,r in items['rtl']['metrics'].items():
            if not k.endswith('_cycles'):
                continue
            prev,f = (items[m]['metrics'][k] for m in ('round2','fast'))
            out.append(f'|{name[:2]}|{k}|{r}|{prev}|{pct(prev,r)}|{f}|{pct(f,r)}|')
    out.extend(['','## 重复启动的首笔注入和读写次序','',
                '时间为首次注入的 SoC 周期。两端均执行相同的启动程序，没有从 RTL 回填模型时间。','',
                '|固件|启动|RTL 首笔|模型首笔|首笔差值|RTL 读写切换|模型读写切换|设备周期误差|',
                '|---|---|---:|---:|---:|---:|---:|---:|'])
    for name in (PROBES[1],PROBES[3]):
        items = tests[name]
        for i, letter in enumerate('abcd'):
            r,f = (items[m]['trace']['launches'][i] for m in ('rtl','fast'))
            key = 'launch_'+letter+'_cycles'
            err = pct(items['fast']['metrics'][key],items['rtl']['metrics'][key])
            out.append(f"|{name[:2]}|{letter}|{r['start']}|{f['start']}|{f['start']-r['start']:+}|"
                       f"{r['direction_changes']}|{f['direction_changes']}|{err}|")
    out.extend(['','## 单项开关对照','',
                '10 和 14 只关闭写缓冲区策略，12、15 和 16 只关闭 MMIO 额外服务。控制组使用本轮二进制。','',
                '|固件|指标|RTL|关闭|开启|','|---|---|---:|---:|---:|'])
    for name,items in tests.items():
        for mode in ('sbuffer_off','mmio_off'):
            if mode not in items:
                continue
            for k,v in items['rtl']['metrics'].items():
                if k.endswith('_cycles') and not k.startswith(('cold_', 'dram_', 'total_', 'mmio_')):
                    out.append(f"|{name[:2]}|{k}|{v}|{items[mode]['metrics'][k]}|{items['fast']['metrics'][k]}|")
    out.extend(['','16 分别测量 32 次 DCR 写、控制写和状态读。15 取 64 次与 32 次计数器读取的差值。'
                '以关闭附加开销时的模型为对照，RTL 多出的每次服务周期取整后分别为 41、64、16、15。',''])
    return out
