"""Supported parameter domains for the paired board. Fixed interfaces fail closed."""
import hashlib
import json

# These are hardware/firmware constraints, not defaults for omitted fields.
CPU = dict(config_name='DefaultConfig', num_cores=(1,2,4,8,16), xlen=64, rst_vec=0x80000000,
           decode_width=8, rename_width=8, commit_width=8,
           rob_size=(128, 160, 192, 208, 224, 256), lq_size=(96, 112, 120, 128),
           sq_size=(32, 64), l1i_size=('32kB', '64kB'), l1i_assoc=(4,8),
           l1d_size=('32kB', '64kB'), l1d_assoc=(4,8), l2_size=('512kB','1MB', '2MB', '4MB'),
           l2_assoc=(4,8,16), l3_size=('2MB','4MB','8MB', '16MB', '32MB', '64MB'), l3_assoc=(8,16), cacheline_bytes=64)
DCR = ('startup_addr0 startup_addr1 kernel_entry0 kernel_entry1 startup_arg0 startup_arg1 '
       'block_dim_x block_dim_y block_dim_z grid_dim_x grid_dim_y grid_dim_z lmem_size '
       'block_size warp_step_x warp_step_y warp_step_z cluster_dim_x cluster_dim_y cluster_dim_z').split()
GPU = dict(xlen=64, num_clusters=1, num_cores=range(1,33), num_warps=(4,8), num_threads=(4,8),
           l2_enable=(0,1), l3_enable=0, dcache_writeback=0, mem_block_size=64,
           axi_data_width=256, axi_addr_width=64, dcr_cache_flush=0,
           **{'dcr_'+k:i for i,k in enumerate(DCR,16)})
DDR = dict(controller_div=(2,4,5), auto_precharge=bool, bank_alignment=(8192,16384,32768,65536),
           **{k:range(2,257) for k in 'cmd_depth read_depth write_depth read_time write_time max_outstanding'.split()})
NOC = dict(topology=str, rows=int, cols=int, routing=str, virtual_networks=2, flit_data_bits=256,
           flit_data_bytes=32, router_fifo_depth=int, router_pipe_latency=2, virtual_channels=int,
           terminal_payload_bits=396, router_payload_bits=int, combine_rcva=('auto',False,True),
           link_flits_per_cycle=1, nodes={k:dict(x=int, y=int, id=int, role=str)
           for k in ['xs_cpu','vortex_gpu','periph_hub','dram_ctrl']})
SCHEMA = dict(
    soc=dict(name=str, clock_hz=(500000000,10**9), clock_period_ns=(1,2)), cpu=CPU, vortex=GPU, noc=NOC,
    memory=dict(dram_base=0x80000000, dram_size=(1<<29,1<<30,1<<31), ddr4=DDR, dram_latency_cycles=20,
                dram_bandwidth_gbps=32, regions=dict(cpu_fw_base=0x80000000, cpu_fw_size=0x1000000,
                cpu_stack_top=0x80fff000, gpu_kernel_base=0x81000000, gpu_kernel_size=0x1000000, shared_arg_base=0x82000000,
                shared_buf_base=0x82001000, flush_scratch_base=0x84000000, flush_scratch_size=0x8000000)),
    mmio=dict(uart_base=0x40600000, uart_size=4096, sim_exit_off=0xff0, soc_cycle_off=0xff8,
              noc_perf_base=0x50000000, noc_perf_size=4096, vortex_base=0x50010000, vortex_size=65536))


def size_bytes(s):
    if not isinstance(s, str) or s[-2:] not in ('kB','MB','GB') or not s[:-2].isdecimal():
        raise ValueError(f'Expected a binary size in kB/MB/GB, got {s!r}')
    return int(s[:-2]) * {'kB':1024,'MB':1<<20,'GB':1<<30}[s[-2:]]


def validate(value, rule=SCHEMA, path=''):
    if isinstance(rule, dict):
        if not isinstance(value, dict):
            raise ValueError(f'{path} must be a mapping')
        if rule is GPU and value.get('l2_enable') == 1:
            rule = dict(rule, l2_size=('256kB','384kB','512kB','1MB','1536kB','2MB','3MB','4MB','6MB','8MB'),
                        l2_assoc=(4,8,12,16,24,32))
        if set(rule) != set(value):
            raise ValueError(f'{path} missing or unknown keys {set(rule)^set(value)}')
        for k, sub in rule.items():
            validate(value[k], sub, (path+'.'+k).strip('.'))
        if path == 'vortex' and value['l2_enable']:
            # Size / (128-byte line * ways * power-of-two banks) must be 2**n.
            sets, rem = divmod(size_bytes(value['l2_size']),128*value['l2_assoc'])
            if rem or not sets or (sets & (sets-1)):
                raise ValueError('Vortex L2 needs a power-of-two set count, try 12 ways for 384kB/1536kB/3MB/6MB')
        if rule is SCHEMA:
            hz = value['soc']['clock_hz']
            div = value['memory']['ddr4']['controller_div']
            if hz * value['soc']['clock_period_ns'] != 10**9:
                raise ValueError('Clock period does not match frequency')
            if hz not in (200000000*div, 250000000*div):
                raise ValueError('LiteDRAM requires SoC clock / controller_div = 200 or 250 MHz')
        return
    if isinstance(rule, type):
        ok = type(value) is rule
    else:
        choices = rule if isinstance(rule, (tuple,range)) else (rule,)
        ok = any(type(x) is type(value) and x == value for x in choices)
    if not ok:
        raise ValueError(f'{path}={value!r} is unsupported, expected {rule}')


def digest(cfg):
    return hashlib.sha256(json.dumps(cfg, sort_keys=True, separators=(',',':')).encode()).hexdigest()


def vortex_flags(vx):
    fields = ('num_clusters','num_cores','num_warps','num_threads','dcache_writeback')
    extra = []
    if vx['l2_enable']:
        extra = ['-DVX_CFG_L2_ENABLE', f"-DVX_CFG_L2_SIZE={size_bytes(vx['l2_size'])}",
                 f"-DVX_CFG_L2_NUM_WAYS={vx['l2_assoc']}", '-DVX_CFG_L2_WRITEBACK=0']
    return ' '.join([f"-DVX_CFG_XLEN={vx['xlen']}", f"-DVX_CFG_XLEN_{vx['xlen']}",
                     *(f'-DVX_CFG_{k.upper()}={vx[k]}' for k in fields),
                     '-DVX_CFG_LSU_STACK_INTERLEAVE_DISABLE', *extra])
