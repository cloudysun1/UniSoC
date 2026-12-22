"""Translate architectural targets into native controls without rounding."""
from copy import deepcopy
import json
from pathlib import Path

from arch_schema import digest, size_bytes, validate

ROOT = Path(__file__).resolve().parents[1]
EXTRA = {'cpu.clock_hz', 'vortex.register_file_bytes', 'vortex.l2_size', 'vortex.l2_assoc',
         'noc.flit_words', 'noc.word_bits', 'noc.link_bandwidth_bps', 'memory.kind', 'memory.peak_bandwidth_Bps'}


def presets():
    apps = json.loads((ROOT/'configs/pdf_space.json').read_text())['applications']
    return {app+'.'+algo: {'memory.kind':'lpddr5', 'vortex.l2_enable':1,
                           **fields['base'], **fields[algo]}
            for app, fields in apps.items() for algo in ('manual','q','ppo')}


def overlay(name, overrides):
    keys = {entry.partition('=')[0] for entry in overrides}
    return [f'{k}={v}' for k,v in presets()[name].items() if k not in keys] + overrides


def positive(key, value):
    if type(value) is not int or value <= 0:
        raise ValueError(f'{key} must be a positive integer')
    return value


def rf_bytes(vx):
    # Architectural slots (including x0), RV64, 32 integer + 32 FP per lane.
    return vx['num_warps'] * vx['num_threads'] * 64 * 8


def describe(cfg):
    hz, vx, noc, mem = cfg['soc']['clock_hz'], cfg['vortex'], cfg['noc'], cfg['memory']
    return dict(cpu_clock_hz=hz, vortex_compute_cores=vx['num_clusters']*vx['num_cores'],
                register_file_bytes_per_core=rf_bytes(vx),
                gpu_shared_l2_bytes=size_bytes(vx['l2_size']) if vx['l2_enable'] else 0,
                link_bandwidth_bps=hz*noc['router_payload_bits']*noc['link_flits_per_cycle'],
                terminal_data_Bps=hz*noc['flit_data_bytes'],
                memory_kind='ddr4', address_window_bytes=mem['dram_size'],
                peak_bandwidth_Bps=hz*64//mem['ddr4']['controller_div'])


def lpddr5(capacity, bandwidth):
    # Bundled Ramulator LPDDR5.cpp, x16, 6400 MT/s, one rank per channel.
    # Density 32Gb has no refresh timing table in this revision.
    channels, rem = divmod(bandwidth, 12_800_000_000)
    if rem or not channels or channels & (channels-1):
        return None, 'LPDDR5_6400 x16 needs power-of-two channels at 12.8 GB/s each'
    density, rem = divmod(capacity, channels * (1<<27))
    if rem or density not in (2,4,8,16):
        return None, 'LPDDR5 capacity must use 2/4/8/16 Gb per x16 channel'
    dram = dict(impl='LPDDR5', org=dict(preset=f'LPDDR5_{density}Gb_x16',
                channel=channels, rank=1, channel_width=16), timing=dict(preset='LPDDR5_6400'))
    return dict(DRAM=dram, capacity=capacity, peak_Bps=bandwidth), None


def translate(request, explicit, validate_noc):
    cfg = deepcopy(request)
    soc, cpu, gpu, noc, mem = (cfg[k] for k in ('soc','cpu','vortex','noc','memory'))
    issues = []
    def assign(group, key, value):
        parent = cfg
        for name in group.split('.'):
            parent = parent[name]
        if group+'.'+key in explicit and (type(parent[key]) != type(value) or parent[key] != value):
            raise ValueError(f'Conflicting target and {group}.{key}')
        parent[key] = value

    if 'clock_hz' in cpu:
        hz = positive('cpu.clock_hz', cpu.pop('clock_hz'))
        assign('soc','clock_hz',hz)
        if 10**9 % hz == 0:
            assign('soc','clock_period_ns',10**9//hz)
        if hz == 500000000 and 'memory.ddr4.controller_div' not in explicit:
            mem['ddr4']['controller_div'] = 2
    hz = positive('soc.clock_hz', soc['clock_hz'])
    if 'register_file_bytes' in gpu:
        target = positive('vortex.register_file_bytes',gpu.pop('register_file_bytes'))
        if target != rf_bytes(gpu):
            choices = [(w,t) for t in (gpu['num_threads'],4,8) for w in (4,8)
                       if w*t*512 == target
                       and ('vortex.num_threads' not in explicit or t == gpu['num_threads'])
                       and ('vortex.num_warps' not in explicit or w == gpu['num_warps'])]
            if not choices:
                issues.append('Register file conflicts with 512 bytes per thread x 4/8 threads x 4/8 warps')
            else:
                gpu['num_warps'], gpu['num_threads'] = choices[0]
    if 'flit_words' in noc:
        words = positive('noc.flit_words',noc.pop('flit_words'))
        if 'word_bits' not in noc:
            issues.append(f'{words}-word flit has no specified word width. Supply noc.word_bits.')
        else:
            assign('noc','router_payload_bits',words*positive('noc.word_bits',noc.pop('word_bits')))
            explicit = explicit | {'noc.router_payload_bits'}
    if 'link_bandwidth_bps' in noc:
        bw = positive('noc.link_bandwidth_bps',noc.pop('link_bandwidth_bps'))
        bits, rem = divmod(bw,hz)
        if rem:
            issues.append('Link bandwidth is not an integral flit width at this clock')
        else:
            if 'noc.router_payload_bits' in explicit and bits != noc['router_payload_bits']:
                issues.append('Link bandwidth conflicts with physical width and one flit per cycle')
            else:
                assign('noc','router_payload_bits',bits)
    kind = mem.pop('kind','ddr4')
    if kind not in ('lpddr5','ddr4'):
        raise ValueError('memory.kind must be ddr4 or lpddr5')
    capacity = positive('memory.dram_size',mem['dram_size'])
    bw = mem.pop('peak_bandwidth_Bps',None)
    ramulator = None
    if kind == 'lpddr5':
        if any(k.startswith('memory.ddr4.') for k in explicit):
            raise ValueError('Cannot override DDR4 controls for LPDDR5')
        ramulator, error = lpddr5(capacity, positive('memory.peak_bandwidth_Bps',bw))
        if error:
            issues.append(error)
        issues.append('LPDDR5 requires a new SoC controller and PHY. The paired board uses DDR4.')
    elif bw is not None:
        div, rem = divmod(hz*64,positive('memory.peak_bandwidth_Bps',bw))
        if rem:
            issues.append('DDR4 peak bandwidth cannot be represented by this divider')
        else:
            assign('memory.ddr4','controller_div',div)
    try:
        validate(cfg)
    except ValueError as error:
        issues.append(str(error))
    try:
        validate_noc(noc)
    except ValueError as error:
        issues.append(str(error))
    return cfg, issues, ramulator


def plan(point, request, cfg, issues, ramulator, write):
    target = deepcopy(request)
    # Hide inherited controls superseded by target parameters.
    if target['memory'].get('kind')=='lpddr5':
        for k in ('ddr4','dram_latency_cycles','dram_bandwidth_gbps'):
            target['memory'].pop(k,None)
    if 'clock_hz' in target['cpu']:
        target['soc'] = cfg['soc']
    if 'register_file_bytes' in target['vortex']:
        for k in ('num_warps','num_threads'):
            target['vortex'][k] = cfg['vortex'][k]
    if 'flit_words' in target['noc'] and 'word_bits' not in target['noc']:
        target['noc'].pop('router_payload_bits',None)
    elif 'link_bandwidth_bps' in target['noc']:
        target['noc']['router_payload_bits'] = cfg['noc']['router_payload_bits']
    record = dict(target=target, native_supported=not issues, blockers=issues,
                  ramulator=ramulator)
    if not issues:
        record.update(native_id=digest(cfg), derived=describe(cfg))
    point = point or ROOT/'out/plans'/digest(record)
    path = point/'plan.json'
    if point == ROOT or (point/'configs/arch.json').exists() or (
            path.exists() and json.loads(path.read_text()) != record):
        raise ValueError('Choose a separate plan directory')
    write(path,json.dumps(record,indent=2)+'\n')
    if ramulator:
        write(point/'ramulator.yaml',json.dumps(ramulator,indent=2)+'\n')
    print(path, f'native_supported={not issues}', *issues, sep='\n')
    return record
