"""Check generated inputs, compiled GPU flags and effective gem5 parameters."""
import configparser
import hashlib
import json
from pathlib import Path
from tempfile import TemporaryDirectory

from arch_schema import digest, validate, vortex_flags, size_bytes
from arch_space import describe
from arch_xs import DEFAULT_CPU, ROOT
from gen_soc_config import combined_rcva, generate_all, validate_noc


def require(condition, message):
    if not condition:
        raise ValueError(message)


def sha(path):
    h = hashlib.sha256()
    with path.open('rb') as f:
        for chunk in iter(lambda: f.read(1 << 20), b''):
            h.update(chunk)
    return h.hexdigest()


def generated(point, expected=None):
    cfg = json.loads((point/'configs/resolved.json').read_text())
    validate(cfg)
    validate_noc(cfg['noc'])
    design = point/'configs/design.json'
    if design.exists():
        require(json.loads(design.read_text()) == describe(cfg), 'Stale derived parameters')
    if expected is not None:
        require(digest(cfg) == digest(expected), 'YAML changed, regenerate the point')
    with TemporaryDirectory() as tmp:
        generate_all(cfg, Path(tmp))
        for f in Path(tmp).rglob('*'):
            if f.is_file():
                target = point/f.relative_to(tmp)
                require(target.is_file() and f.read_bytes() == target.read_bytes(),
                        f'Stale or missing generated file {target}')
    return cfg


def check_flags(path, cfg):
    flags = path.read_text().split()
    if not cfg['vortex']['l2_enable']:
        require(not any(f.split('=')[0] in ('-DVX_CFG_L2_ENABLE','-DVX_CFG_L2_ENABLED')
                        for f in flags),f'{path} unexpectedly enables Vortex L2')
    for flag in vortex_flags(cfg['vortex']).split():
        key = flag.split('=')[0]
        found = {v for v in flags if v.split('=')[0] == key}
        require(found == {flag}, f'{path} requires {flag}, found {found}')


def compiled(point, cfg, model, rtl):
    from build_litedram import parameters, board_args
    expected = parameters(cfg['memory']['ddr4'], **board_args(cfg))[2]
    require(json.loads((point/'rtl/memory/config.json').read_text()) == expected,
            'Stale DDR4 configuration')
    if model:
        stamp = point/'out/simx/simx_config.stamp'
        if point == ROOT and not stamp.exists():
            # Pre-Phase 3 build in this workspace.
            stamp = ROOT/'third_party/vortex/build_soc64/sim/simx/simx_config.stamp'
        check_flags(stamp, cfg)
        lib = point/'cmodel/gem5_ext/vortex_simx/libvortex_soc_simx.so'
        require(lib.stat().st_mtime_ns >= stamp.stat().st_mtime_ns, 'Stale SimX library')
    if rtl:
        obj = point/'rtl/sim/obj_dir'
        record = obj/'Vsoc_top__verFiles.dat'
        check_flags(record, cfg)
        sources = record.read_text()
        base = point/'out/xs'
        if digest(cfg['cpu']) == DEFAULT_CPU:
            base = ROOT/'third_party/XiangShan'
        else:
            require((base/'build/validated.scala').read_bytes() == (base/'SocPointConfig.scala').read_bytes(),
                    'Stale XS RTL')
        require(json.loads((point/'rtl/constellation/Constellation.json').read_text()) == cfg['noc'],
                'Stale Constellation configuration')
        for src in (base/'build/rtl/XSTop.sv', point/'rtl/include/soc_arch_pkg.sv',
                    point/'rtl/constellation/Constellation.sv', point/'rtl/memory/LiteDDR4.v',
                    point/'rtl/memory/ddr_params.svh'):
            require(f'"{src}"' in sources, f'Wrong Verilator input, expected {src}')
            require(src.stat().st_mtime_ns <= (obj/'Vsoc_top').stat().st_mtime_ns,
                    f'RTL build older than {src}')


def effective(point, cfg, ini):
    p = configparser.ConfigParser(interpolation=None, strict=False)
    with ini.open() as f:
        p.read_file(f)
    def verify(section, **values):
        for name, expected in values.items():
            actual = p[section][name]
            if type(expected) is bool:
                ok = p[section].getboolean(name) == expected
            elif type(expected) is int:
                ok = float(actual) == expected
            else:
                ok = actual == str(expected)
            require(ok, f'{section}.{name} expected {expected}, got {actual}')
    cpu, noc, mem = cfg['cpu'], cfg['noc'], cfg['memory']
    verify('system',cache_line_size=cpu['cacheline_bytes'])
    count = cpu['num_cores']
    cores = [x for x in p.sections() if x.startswith('system.cpu') and 'numROBEntries' in p[x]]
    require(len(cores)==count, f'Expected {count} CPUs, found {cores}')
    for i in range(count):
        suffix = str(i).zfill(len(str(count-1))) if count > 1 else ''
        core = 'system.cpu'+suffix
        verify(core, numROBEntries=cpu['rob_size'], decodeWidth=cpu['decode_width'],
               renameWidth=cpu['rename_width'], commitWidth=cpu['commit_width'],
               LQEntries=cpu['lq_size'], SQEntries=cpu['sq_size'])
        for cache in ('l1i','l1d','l2','l3'):
            size = size_bytes(cpu[cache+'_size'])
            ways = cpu[cache+'_assoc']
            if cache == 'l2' and count > 1:
                bank = f'system.l2_caches{suffix}'
                verify(bank, size=size, assoc=ways, num_slices=4)
                verify(bank+'.replacement_policy', num_sets=size//(64*ways), num_ways=ways)
            elif cache == 'l2':
                for idx in range(4):
                    bank = f'system.l2_wrappers{suffix}.slices{idx}.inner_cache'
                    verify(bank, size=size//4, assoc=ways)
                    verify(bank+'.replacement_policy', num_sets=size//(4*64*ways), num_ways=ways)
            else:
                section = 'system.l3' if cache == 'l3' else core+'.'+cache[-1]+'cache'
                verify(section, size=size, assoc=ways)
    for section in ('system.clk_domain','system.cpu_clk_domain'):
        verify(section, clock=cfg['soc']['clock_period_ns']*1000)
    verify('system.soc_noc', rows=noc['rows'], cols=noc['cols'], vcs=noc['virtual_channels'],
           fifo_depth=noc['router_fifo_depth'], y_first=noc['routing']=='yx_dor',
           combine_rcva=combined_rcva(noc), router_bits=noc['router_payload_bits'],
           dram_base=mem['dram_base'], dram_size=mem['dram_size'],
           memory_signature=sha(point/'rtl/memory/config.json'),
           memory_library=point/'out/memory/base/libddr_fast.so')
    if (point/'configs/design.json').is_file():
        verify('system.soc_noc', popnet_library=point/'cmodel/popnet/libpopnet_soc.so')
    verify('system.vortex_gpu', library=point/'cmodel/gem5_ext/vortex_simx/libvortex_soc_simx.so')
