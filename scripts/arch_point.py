"""Generate, build and test one isolated SoC design point."""
import argparse
import csv
import json
import os
from pathlib import Path
import subprocess
import sys

from arch_space import plan, presets, overlay
import arch_check
import arch_xs
import run_compare as rc
from arch_schema import digest
from gen_soc_config import ROOT, candidate, prepare, resolve, write_changed


def build_popnet(point, noc):
    flags = '-DSOC_UNIDIRECTIONAL_TORUS' if noc['topology']=='torus' else ''
    lib = point/'cmodel/popnet'
    lane = 'torus' if flags else 'standard'
    subprocess.run(['make','-j6','-C','cmodel/popnet',f'OBJ={point}/out/popnet/{lane}',
                    f'ARCH_STAMP={point}/configs/resolved.json',
                    f'LIB={lib}/libpopnet_soc.so',f'FABRIC_FLAGS={flags}'],cwd=ROOT,check=True)
    return lib


def check_fabric(point, cfg):
    from gen_soc_config import combined_rcva
    noc = cfg['noc']
    lib = build_popnet(point, noc)
    obj = point/'paired'
    top = point/'rtl/constellation/Constellation.sv'
    subprocess.run([sys.executable,ROOT/'scripts/build_constellation.py','--point',point],check=True)
    subprocess.run(['make','-C',ROOT/'benchmarks/noc/paired',f'TOP={top}',f'OBJ={obj}',
                    f'LIB={lib}'],check=True)
    params = [noc['router_fifo_depth'],noc['virtual_channels'],int(noc['routing']=='yx_dor'),
              noc['router_payload_bits'],int(combined_rcva(noc)),noc['cols'],noc['rows']]
    data = subprocess.check_output([obj/'check',*map(str,params)],text=True)
    write_changed(point/'check.csv',data)
    rows = list(csv.DictReader(data.splitlines()))
    arch_check.require(len(rows)==18 and all(int(r['inject_mismatch'])==0 and
                       int(r['delivery_mismatch'])==0 and r['rtl_stalls']==r['popnet_stalls']
                       for r in rows),f'NoC mismatch, see {point}/check.csv')
    print('Paired NoC PASS',sum(int(r['flits']) for r in rows),'flits')


def build(point, fast, rtl):
    from build_litedram import generate, board_args
    def run(*args):
        subprocess.run(args, check=True, cwd=ROOT)
    arch = f'ARCH_DIR={point}'
    cfg = arch_check.generated(point)
    generate(cfg['memory']['ddr4'], point/'rtl/memory', **board_args(cfg))
    run('make', '-C', 'sw', arch, 'all')
    if fast:
        build_popnet(point, cfg['noc'])
        run('make','-f','scripts/simx.mk',f'SOC_ROOT={ROOT}',arch,'simx_so')
        run('make','-C','cmodel/memory',f'D={point}/rtl/memory',f'OBJ={point}/out/memory/base','fast')
    if rtl:
        arch_xs.ensure(point)
        run(sys.executable, 'scripts/build_constellation.py', '--point', point)
        sim = point/'rtl/sim'
        sim.mkdir(exist_ok=True, parents=True)
        run('make','-C',sim,'-f',ROOT/'rtl/sim/Makefile',arch,'all')
    arch_check.compiled(point,cfg,fast,rtl)
    for engine, selected in (('fast',fast),('rtl',rtl)):
        if selected:
            snapshot = artifacts(point,cfg,engine)
            write_changed(point/'configs'/(engine+'.json'),json.dumps(snapshot,indent=2)+'\n')


def artifacts(point,cfg,engine):
    files = ['configs/arch.mk','configs/resolved.json','rtl/memory/config.json',
             'sw/include/soc_mmap.h']
    files.extend('sw/build/'+w[key].name for w in rc.WORKLOADS
                 for key in ('cpu_bin','gpu_bin') if w[key])
    shared = []
    if engine == 'fast':
        shared = [rc.GEM5_BIN, rc.GEM5_CFG, ROOT/'cmodel/configs/xs_cpu.py']
        # Pre-extension Phase 3 captures used the shared network library.
        if (point/'configs/design.json').is_file():
            files.append('cmodel/popnet/libpopnet_soc.so')
        else:
            shared.append(ROOT/'cmodel/popnet/libpopnet_soc.so')
        files += ['out/simx/simx_config.stamp','cmodel/configs/soc_arch_params.py',
                  'cmodel/gem5_ext/vortex_simx/libvortex_soc_simx.so',
                  'out/memory/base/libddr_fast.so','rtl/memory/controller.hh']
    else:
        files += ['rtl/sim/obj_dir/Vsoc_top','rtl/sim/obj_dir/Vsoc_top__verFiles.dat',
                  'rtl/constellation/Constellation.sv','rtl/memory/LiteDDR4.v',
                  'rtl/memory/ddr_params.svh','rtl/include/soc_arch_pkg.sv',
                  'out/xs/SocPointConfig.scala']
        if cfg['cpu']['num_cores']>1:
            files.append('rtl/include/soc_harts.svh')
        if digest(cfg['cpu']) != arch_xs.DEFAULT_CPU:
            files.append('out/xs/build/rtl/XSTop.sv')
        else:
            shared.append(ROOT/'third_party/XiangShan/build/rtl/XSTop.sv')
    return dict(id=digest(cfg), files={f:arch_check.sha(point/f) for f in files},
                shared={str(f.relative_to(ROOT)):arch_check.sha(f) for f in shared})


def verify(point,cfg,fast,rtl):
    arch_check.generated(point,cfg)
    arch_check.compiled(point,cfg,fast,rtl)
    for engine, selected in (('fast',fast),('rtl',rtl)):
        if selected:
            stamp = point/'configs'/(engine+'.json')
            arch_check.require(json.loads(stamp.read_text()) == artifacts(point,cfg,engine),
                               f'Stale {engine} artifacts. Rebuild this point.')
            print('Verified', engine, digest(cfg))


def simulate(point, cfg, engine, tests):
    rtl = engine == 'rtl'
    rc.LOGS_DIR = point/'results'/engine
    rc.LOGS_DIR.mkdir(parents=True,exist_ok=True)
    rc.RTL_BIN = point/'rtl/sim/obj_dir/Vsoc_top'
    os.environ['SOC_MEMORY'] = 'fast'
    for workload in rc.WORKLOADS:
        name = workload['name']
        if name[:2] not in tests:
            continue
        wl = dict(workload)
        for key in ('cpu_bin','gpu_bin'):
            if wl[key]:
                wl[key] = point/'sw/build'/wl[key].name
        output = rc.LOGS_DIR/(name+'.json')
        # A failed run must not leave an older PASS for this workload.
        output.unlink(missing_ok=True)
        if rtl:
            result = rc.run_rtl(wl,None)
        else:
            result = rc.run_gem5(wl,None,point)
        result['id'] = digest(cfg)
        result['build_sha256'] = arch_check.sha(point/'configs'/(engine+'.json'))
        result['firmware'] = {key:arch_check.sha(wl[key]) for key in ('cpu_bin','gpu_bin') if wl[key]}
        if not result['passed']:
            raise RuntimeError(f"{name} failed, see {result['log']}")
        if not rtl:
            arch_check.effective(point,cfg,rc.LOGS_DIR/(name+'_m5out/config.ini'))
        write_changed(output, json.dumps(result,indent=2)+'\n')
        print(engine, name, 'PASS', result['metrics']['total_soc_cycles'],flush=True)


def compare(point,tests):
    for wl in rc.WORKLOADS:
        name = wl['name']
        if name[:2] not in tests:
            continue
        fast, rtl = (json.loads((point/'results'/mode/(name+'.json')).read_text())
                     for mode in ('fast','rtl'))
        for key in ('id','workload','firmware'):
            arch_check.require(fast[key] == rtl[key], f'Pair mismatch in {key} of {name}')
        values = {}
        for key, ref in rtl['metrics'].items():
            if key.endswith('_cycles') and key in fast['metrics']:
                estimate = fast['metrics'][key]
                values[key] = dict(fast=estimate, rtl=ref,
                                   error_pct=(estimate/ref-1)*100 if ref else None)
        pair = dict(id=fast['id'], workload=name, firmware=fast['firmware'], metrics=values)
        write_changed(point/'results'/(name+'.json'), json.dumps(pair,indent=2)+'\n')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--config',type=Path)
    parser.add_argument('--set',action='append',default=[],metavar='KEY=VALUE')
    parser.add_argument('--out',type=Path, help='Defaults to out/points/<architecture hash>')
    parser.add_argument('--preset', choices=presets(), help='PDF table 6-3 hardware overlay')
    parser.add_argument('--plan',action='store_true',help='Export targets and backend constraints without building')
    group = parser.add_mutually_exclusive_group()
    group.add_argument('--build',choices=['fast','rtl','both'])
    group.add_argument('--verify',choices=['fast','rtl','both'], help='Check existing builds without regenerating')
    parser.add_argument('--run',choices=['01','02','03'],nargs='+')
    parser.add_argument('--check-noc',action='store_true',help='Compare PopNet and Constellation on 18 traffic traces')
    parser.add_argument('--check-xs',action='store_true',help='Compile and check Scala parameters without generating Verilog')
    args = parser.parse_args()
    if args.preset:
        args.set = overlay(args.preset,args.set)
    mode = args.build or args.verify
    if args.run and not mode:
        parser.error('--run requires --build or --verify')
    point = args.out.resolve() if args.out else None
    if point == ROOT:
        parser.error('Use a separate directory for DSE')
    path = args.config or ROOT/'configs/soc_arch.yaml'
    if point and not args.config and not args.set and (point/'configs/resolved.json').exists():
        path = point/'configs/resolved.json'
    if args.verify and args.check_noc:
        parser.error('--check-noc rebuilds the network. Run it separately from --verify.')
    if args.plan:
        if mode or args.check_xs or args.check_noc:
            parser.error('--plan is for target inspection only')
        plan(point,*candidate(path,args.set),write_changed)
        return
    cfg = resolve(path,args.set)
    point = point or ROOT/'out/points'/digest(cfg)
    if not args.verify:
        prepare(cfg,point)
    if args.check_noc:
        check_fabric(point,cfg)
    if args.check_xs:
        arch_xs.build(point/'out/xs')
    if mode:
        fast, rtl = mode in ('fast','both'), mode in ('rtl','both')
        if args.build:
            build(point,fast,rtl)
        verify(point,cfg,fast,rtl)
        if args.run:
            for wl in rc.WORKLOADS:
                if wl['name'][:2] in args.run:
                    (point/'results'/(wl['name']+'.json')).unlink(missing_ok=True)
            if fast:
                simulate(point,cfg,'fast',args.run)
            if rtl:
                simulate(point,cfg,'rtl',args.run)
            if fast and rtl:
                compare(point,args.run)


if __name__ == '__main__':
    main()
