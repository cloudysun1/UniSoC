"""Match DRAM-bound headers, accepted AXI requests and final responses."""
import csv
import hashlib
from collections import Counter, defaultdict, deque
from statistics import mean


def analyze(path, launches, lines=4096, b_base=0x90100000):
    queues = defaultdict(deque)
    outstanding = defaultdict(deque)
    events = []
    final = completed = 0
    with path.open() as f:
        for row in csv.DictReader(f):
            t, src, op = int(row['cycle']), int(row['src']), row['op']
            addr, beats, tag = int(row['addr'],16), int(row['beats']), int(row['id'])
            key = src, op
            if t < final or src not in (0,1) or op not in ('R','W'):
                raise ValueError((path,row))
            final = t
            if row['point']=='I':
                req = dict(i=t,src=src,op=op,addr=addr,beats=beats,ingress_id=tag)
                events.append(req)
                queues[key].append(req)
            elif row['point']=='M':
                req = queues[key].popleft()
                if (req['addr'],req['beats'])!=(addr,beats):
                    raise ValueError((path,req,row))
                if path.parent.name=='rtl' and req['ingress_id']!=tag:
                    raise ValueError((path,req,row))
                req.update(m=t,tag=tag)
                outstanding[key].append(req)
            elif row['point']=='D':
                req = outstanding[key].popleft()
                if req['tag']!=tag:
                    raise ValueError((path,req,row))
                req.update(d=t)
                completed += 1
            else:
                raise ValueError(row)
    if not completed or any(r['src'] for r in events if 'd' not in r):
        raise ValueError(f'Empty or incomplete GPU capture {path}')
    result = dict(injected=len(events), completed=completed, end_cycle=final,
                  waiting_for_M=sum(map(len,queues.values())),
                  waiting_for_D=sum(map(len,outstanding.values())),
                  accepted=dict(Counter(r['op'] for r in events if 'm' in r)))
    if not launches:
        return result
    gpu = [r for r in events if r['src']]
    starts = []
    for r in gpu:
        if r['addr']==0x81000000 and (not starts or r['i']-starts[-1]>5000):
            starts.append(r['i'])
    if len(starts)!=launches or gpu[0]['i']!=starts[0]:
        raise ValueError(f'Unexpected launches: {path}, {starts}')
    result['launches'] = []
    for start, stop in zip(starts,starts[1:]+[final+1]):
        group = [r for r in gpu if start<=r['i']<stop]
        end = max(r['d'] for r in group)
        if end>=stop:
            raise ValueError(f'Overlapping launches {path}')
        window = sorted((r for r in events if start<=r.get('m',-1)<=end),key=lambda r:r['m'])
        def switches(k):
            return sum(a[k]!=b[k] for a,b in zip(window,window[1:]))
        item = dict(start=start,end=end,cpu_accepts=sum(not r['src'] for r in window),
                    source_changes=switches('src'),direction_changes=switches('op'))
        # Preserve multiplicity but allow different issue ordering.
        addresses = [(r['op'],r['addr'],r['beats']) for r in group]
        item['address_multiset'] = hashlib.sha256(repr(sorted(addresses)).encode()).hexdigest()
        item['issue_order'] = hashlib.sha256(repr(addresses).encode()).hexdigest()
        for op in 'RW':
            batch = [r for r in group if r['op']==op]
            if not batch:
                item[op] = dict(count=0)
                continue
            # End-of-cycle occupancy. Retire completions at the same edge.
            delta = Counter(r['i'] for r in batch)
            delta.subtract(r['d'] for r in batch)
            depth = peak = 0
            for t in sorted(delta):
                depth += delta[t]
                peak = max(peak, depth)
            item[op] = dict(count=len(batch),peak=peak,
                            i_m=round(mean(r['m']-r['i'] for r in batch),2),
                            m_d=round(mean(r['d']-r['m'] for r in batch),2))
        result['launches'].append(item)
    if launches==2:
        region = [r for r in events if not r['src'] and 'm' in r
                  and 0x8ff00000<=r['addr']<0x91000000]
        reads = [r['addr'] for r in region if r['op']=='R']
        inside = {a for a in reads if any(base<=a<base+64*lines for base in (0x90000000,b_base))}
        result.update(stream_reads=len(reads),stream_distinct=len(set(reads)),
                      stream_outside_reads=sum(a not in inside for a in reads),
                      stream_below_a=len({a for a in reads if a<0x90000000}),
                      stream_inside_unique=len(inside),stream_outside_unique=len(set(reads)-inside),
                      stream_writes=len(region)-len(reads))
    return result


def origins(trace, sidecar):
    """Join CPU read metadata to each accepted AXI address by timestamp."""
    expected = []
    with trace.open() as f:
        for r in csv.DictReader(f):
            if r['point']=='M' and r['src']=='0' and r['op']=='R':
                expected.append((int(r['cycle']),int(r['addr'],16)))
    outside = Counter()
    below = Counter()
    actual = []
    with sidecar.open() as f:
        for t,addr,cmd,packet_source,request_source in csv.reader(f):
            a = int(addr,16)
            actual.append((int(t),a))
            if not 0x8ff00000 <= a < 0x91000000:
                continue
            if 0x90000000 <= a < 0x90040000 or 0x90100000 <= a < 0x90140000:
                continue
            # Request.py PrefetchSourceType. A missing source is not proof
            # of a demand load. The packet field may be reset on forwarding.
            src = {'0':'unattributed','1':'SStream','2':'SStride','3':'SPht',
                   '4':'HWP_BOP'}.get(request_source, 'source_'+request_source)
            outside[src] += 1
            if a < 0x90000000:
                below[src] += 1
    if actual!=expected:
        raise ValueError(f'Unmatched CPU reads in {sidecar}')
    return dict(reads=len(actual), outside=dict(outside), below=dict(below))
