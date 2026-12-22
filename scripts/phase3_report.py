"""Recheck and summarize the Phase 3 validation fixtures without changing the models."""
import json
from arch_check import effective, generated, require, sha
from arch_point import artifacts
from arch_check import compiled
from arch_schema import digest
from gen_soc_config import ROOT
from run_compare import WORKLOADS, parse_metrics

DEST = ROOT/'results/phase3'


def read(path):
    return json.loads(path.read_text())


def collect():
    rows = read(DEST/'noc.json')
    require(len(rows)==len({r['sv_sha256'] for r in rows})==24,'NoC matrix')
    for row in rows:
        fabric = ROOT/'out/phase3/fabrics'/row['id']/'rtl/constellation/Constellation.sv'
        require(row['lint']=='PASS' and row['sv_sha256']==sha(fabric),fabric)
    data = {}
    count = 0
    for label in ('base','proof','edge'):
        point = ROOT/'out/phase3'/label
        cfg = generated(point)
        compiled(point,cfg,True,label=='proof')
        for engine in (('fast','rtl') if label=='proof' else ('fast',)):
            expected = artifacts(point,cfg,engine)
            for name in expected['shared']:
                snapshot = DEST/'original'/name
                if snapshot.is_file():
                    expected['shared'][name] = sha(snapshot)
            require(read(point/'configs'/(engine+'.json'))==expected,f'Changed capture {label}/{engine}')
        results = {}
        for w in WORKLOADS:
            name = w['name']
            if label=='edge' and not name.startswith('02'):
                continue
            pair = {}
            engines = ('fast','rtl') if label=='proof' and name.startswith('02') else ('fast',)
            for mode in engines:
                folder = point/'results'/mode
                result = read(folder/(name+'.json'))
                require(result['passed'] and result['id']==digest(cfg) and result['workload']==name,name)
                require(result['build_sha256']==sha(point/'configs'/(mode+'.json')),mode)
                firmware = {key:sha(point/'sw/build'/w[key].name) for key in ('cpu_bin','gpu_bin') if w[key]}
                require(firmware==result['firmware'],firmware)
                log = (folder/(name+('_gem5.log' if mode=='fast' else '_rtl.log'))).read_text()
                raw = parse_metrics(log)
                require('[PASS] '+name in log and raw.get('errors')==0 and
                        all(result['metrics'][k]==v for k,v in raw.items()),name)
                if mode=='fast':
                    effective(point,cfg,folder/(name+'_m5out/config.ini'))
                if label=='base':
                    baseline = read(ROOT/'results/phase2/fast'/(name+'.json'))['metrics']
                    require(raw==baseline,name)
                    count += len(baseline)
                pair[mode] = raw
            results[name] = dict(firmware=firmware,metrics=pair)
        data[label] = dict(id=digest(cfg),config=cfg,results=results)
    result = dict(noc_rtl=len(rows),default_counters=count,points=data)
    (DEST/'summary.json').write_text(json.dumps(result,indent=2)+'\n')
    print('Reproduced',count,'default counters')


if __name__ == '__main__':
    collect()
