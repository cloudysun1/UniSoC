"""Generate GPU validation workloads with different read/write mixes."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import argparse
import subprocess
from phase2_run import ROOT, OUT, run
from phase2_rtl import capture
import run_compare as rc

DEST = OUT/'gpu_validation'
CASES = {
    '06_copy': ('a[gid]', '(int32_t)(i * 3 + 7)'),
    '07_reverse_add': ('a[gid] + b[args->n - 1 - gid]',
                       '(int32_t)(i * 3 + 7) + 1000 - (int32_t)(VEC_N - 1 - i)'),
    '08_fill': ('(int32_t)(gid * 5 + 11)', '(int32_t)(i * 5 + 11)'),
}


def workload(name):
    d = DEST/name
    return dict(rc.WORKLOADS[1], name=name, cpu_bin=d/'cpu.bin', gpu_bin=d/'gpu.bin')


def build(name):
    d = DEST/name
    d.mkdir(exist_ok=True,parents=True)
    op, reference = CASES[name]
    cpu = (ROOT/'sw/workloads/02_vortex_vecadd.c').read_text().replace('02_vortex_vecadd',name)
    gpu = (ROOT/'sw/kernels/vecadd_kernel.c').read_text()
    cpu = cpu.replace('(int32_t)(i * 3 + 7) + (int32_t)(1000 - (int32_t)i)',reference)
    gpu = gpu.replace('a[gid] + b[gid]',op)
    for v in ('a','b'):
        if v+'[' not in op:
            gpu = ''.join(line for line in gpu.splitlines(keepends=True)
                          if 'const volatile int32_t *'+v+' =' not in line)
    if 'int32_t exp = '+reference+';' not in cpu or 'c[gid] = '+op+';' not in gpu:
        raise ValueError('Workload template changed')
    for target, src, march, start, linker in [
        ('cpu',cpu,'rv64imafdc','sw/common/start.S','sw/common/linker_cpu.ld'),
        ('gpu',gpu,'rv64imafd','sw/kernels/vx_kernel_start.S','sw/kernels/linker_gpu.ld')]:
        base=d/target
        base.with_suffix('.c').write_text(src)
        subprocess.run(['riscv64-unknown-elf-gcc','-march='+march,'-mabi=lp64d','-mcmodel=medany',
                        '-O2','-ffreestanding','-nostdlib','-nostartfiles','-static','-Wall','-Wextra',
                        '-Isw/include','-T',linker,start,base.with_suffix('.c'),'-o',base.with_suffix('.elf'),
                        '-lgcc'],check=True,cwd=ROOT)
        subprocess.run(['riscv64-unknown-elf-objcopy','-O','binary',base.with_suffix('.elf'),
                        base.with_suffix('.bin')],check=True)


def test(name, model):
    d = DEST/model
    d.mkdir(exist_ok=True,parents=True)
    if model=='rtl':
        build(name)
        capture(workload(name),d)
    else:
        run(workload(name),d,rc.GEM5_CFG,'rtl' if model=='hybrid' else 'fast')


if __name__=='__main__':
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('model',choices=['fast','hybrid','rtl'])
    args=ap.parse_args()
    with ThreadPoolExecutor(3) as pool:
        list(pool.map(lambda name:test(name,args.model),CASES))
