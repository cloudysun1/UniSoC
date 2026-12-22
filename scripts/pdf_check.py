"""Check the PDF presets, device settings, NoC traces and new CModel captures."""
import csv
import json
import subprocess

from arch_check import check_flags, effective, generated, require, sha
from arch_point import verify
from arch_schema import digest
from arch_space import describe, overlay, plan, presets
from gen_soc_config import ROOT, candidate, write_changed
from run_compare import parse_metrics

BASE = ROOT/'configs/soc_arch.yaml'
OUT = ROOT/'out/phase3'


def read(path):
    return json.loads(path.read_text())


def check_presets():
    summary = {}
    for name in presets():
        folder = OUT/'plans'/name
        entry = plan(folder,*candidate(BASE,overlay(name,[])),write_changed)
        status = dict(blockers=entry['blockers'], ramulator=entry['ramulator'])
        if entry['ramulator']:
            log = subprocess.check_output(['make','-C',ROOT/'cmodel/memory',
                         'lpddr5-probe',f'PLAN={folder}'],text=True)
            status['device_probe'] = next(line for line in log.splitlines()
                                          if line.startswith('PASS LPDDR5 device'))
        summary[name] = status
    return summary


def check_networks():
    points = {}
    for label in ('mesh','wide','torus','2x4','4x2','crossbar'):
        folder = OUT/('pdf-'+label)
        noc = generated(folder)['noc']
        sv = folder/'rtl/constellation/Constellation.sv'
        require(read(sv.with_suffix('.json'))==noc, label)
        csv_path = folder/'check.csv'
        rows = list(csv.DictReader(csv_path.read_text().splitlines()))
        flits = sum(int(r['flits']) for r in rows)
        require(len(rows)==18 and flits==12360 and all(
            r['inject_mismatch']==r['delivery_mismatch']=='0' and
            r['rtl_stalls']==r['popnet_stalls'] for r in rows),label)
        points[label] = dict(cases=len(rows), flits=flits, csv_sha256=sha(csv_path),
                             rtl_sha256=sha(sv), config=noc)
    return points


def check_systems():
    points = {}
    for label in ('default','dual','alt','dino-ddr4','16'):
        folder = OUT/('pdf-'+label)
        cfg = generated(folder)
        verify(folder,cfg,True,False)
        results = folder/'results/fast'
        runs = {}
        for idx in (('01','02','03') if label in ('default','dual') else ('02',)):
            result = read(next(results.glob(idx+'*.json')))
            name = result['workload']
            metrics = parse_metrics((results/(name+'_gem5.log')).read_text())
            require(result['id']==digest(cfg) and result['passed'] and metrics['errors']==0
                    and result['build_sha256']==sha(folder/'configs/fast.json')
                    and all(result['metrics'][k]==v for k,v in metrics.items()),label)
            effective(folder,cfg,results/(name+'_m5out/config.ini'))
            if label=='default':
                require(read(ROOT/'results/phase2/fast'/(name+'.json'))['metrics']==metrics,name)
            runs[name] = metrics
        points[label] = dict(id=digest(cfg), derived=describe(cfg), metrics=runs,
                             cpu=cfg['cpu'],gpu=cfg['vortex'],noc=cfg['noc'])
    return points


def check_rtl():
    folder = OUT/'pdf-dual'
    cfg = generated(folder)
    xs = folder/'out/xs'
    log = folder/'lint.log'
    check_flags(log,cfg)
    require((xs/'build/validated.scala').read_bytes()==(xs/'SocPointConfig.scala').read_bytes(),xs)
    dts = (xs/'build/XSTop.dts').read_text()
    require(dts.count('cpu@')==2 and dts.count('-cache-sets = <128>')==4, 'Unexpected XS tiles')
    require('--lint-only' in log.read_text() and 'Verilator: Walltime' in log.read_text()
            and '%Error' not in log.read_text(),'Missing RTL lint completion')
    files = [xs/'build/rtl/XSTop.sv',folder/'rtl/constellation/Constellation.sv',
             folder/'rtl/include/soc_arch_pkg.sv',folder/'rtl/include/soc_harts.svh',
             folder/'rtl/memory/LiteDDR4.v',log]
    return dict(id=digest(cfg), lint='PASS', files={str(p.relative_to(folder)):sha(p) for p in files})


def check_windows():
    windows = []
    for name in ('alt','dino-ddr4'):
        folder = OUT/('pdf-'+name)
        obj = folder/'out/memory/base'
        size = generated(folder)['memory']['dram_size']
        result = subprocess.check_output([obj/'address-check',obj/'libddr_fast.so',
                                          obj/'libddr_rtl.so'],text=True)
        require(result.count(f'PASS {size} bytes')==2,name)
        windows.append(size)
    return windows


if __name__=='__main__':
    report = dict(presets=check_presets(), networks=check_networks(), systems=check_systems(),
                  rtl=check_rtl(), ddr4_windows=check_windows())
    write_changed(ROOT/'results/phase3/pdf.json',json.dumps(report,indent=2)+'\n')
    print('Verified 12 PDF targets, 6 paired fabrics and 5 fast SoC configurations')
