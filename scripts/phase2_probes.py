"""Length and launch sensitivity checks for the paired SoC."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import json
import subprocess

from phase2_run import OUT, ROOT, rc, run
from phase2_rtl import capture

PROBES = ('10_store_probe', '11_launch_probe', '12_mmio_probe', '13_timed_launch', '14_fenced_store', '15_snapshot_probe', '16_fenced_mmio')
DEST = OUT / 'probes'


def refresh_period():
    memory = json.loads((ROOT/'rtl/memory/config.json').read_text())
    return memory['tREFI'] * memory['controller_div']


def workload(name):
    return dict(rc.WORKLOADS[2 if name in (PROBES[1], PROBES[3]) else 0],
                name=name, cpu_bin=rc.SW_BUILD / (name + '.bin'))


def build_timed():
    # Preserve the normal launch sequence through programming the DCRs.
    # Synchronize only the final START by polling the shared SoC clock.
    code = (ROOT/'sw/workloads/11_launch_probe.c').read_text()
    runtime = (ROOT/'sw/include/soc_runtime.h').read_text()
    begin = runtime.index('static inline void vx_launch_kernel(')
    end = runtime.index('static inline uint64_t vx_wait_done(', begin)
    launch = runtime[begin:end].replace('vx_launch_kernel(', 'launch_at(uint64_t when, ')
    start = '  mmio_write64(SOC_VORTEX_BASE + VX_MMIO_CTRL, VX_CTRL_START);'
    if launch.count(start) != 1:
        raise ValueError('Unexpected launch sequence')
    launch = launch.replace(start, '  while (soc_periph_cycles() < when) {}\n' + start)
    code = code.replace('11_launch_probe', PROBES[3]).replace('int main(void)', launch+'int main(void)')
    begin = code.index('    /* Vary the time')
    end = code.index('vx_launch_kernel(', begin) + len('vx_launch_kernel(')
    code = code[:begin] + f"""    /* Allow 11 refresh intervals between launches, alternating two phases. */
    const uint64_t target = (6 + 11 * k) * {refresh_period()}ULL + (k & 1 ? 6500 : 2400);
    if (soc_periph_cycles() >= target) ++errors;
    launch_at(target, """ + code[end:]
    compile_probe(PROBES[3], code)


def build_fenced():
    code = (ROOT/'sw/workloads/01_noc_mem_bench.c').read_text()
    marker = '  uint64_t t_seq_w0 = soc_rdcycle();'
    if code.count(marker) != 1:
        raise ValueError('Unexpected write benchmark')
    code = code.replace('01_noc_mem_bench', PROBES[4])
    fence = '  __asm__ volatile("fence iorw, iorw" ::: "memory");'
    compile_probe(PROBES[4], code.replace(marker, fence+'\n'+marker))


def compile_probe(name, code):
    src = DEST / (name+'.c')
    src.write_text(code)
    obj = src.with_suffix('.elf')
    subprocess.run(['riscv64-unknown-elf-gcc', '-march=rv64imafdc', '-mabi=lp64d',
                    '-mcmodel=medany', '-O2', '-ffreestanding', '-nostdlib',
                    '-nostartfiles', '-static', '-Wall', '-Wextra', '-Isw/include',
                    '-T', 'sw/common/linker_cpu.ld', 'sw/common/start.S', src,
                    '-o', obj, '-lgcc'], check=True, cwd=ROOT)
    subprocess.run(['riscv64-unknown-elf-objcopy', '-O', 'binary', obj,
                    workload(name)['cpu_bin']], check=True)


def execute(name, label):
    dest = DEST / label
    dest.mkdir(exist_ok=True, parents=True)
    wl = workload(name)
    if label == 'rtl':
        if name == PROBES[3]:
            build_timed()
        elif name == PROBES[6]:
            code = (ROOT/'sw/workloads/12_mmio_probe.c').read_text()
            marker = '        uint64_t t2 = soc_rdcycle();'
            fence = '        __asm__ volatile("fence iorw, iorw" ::: "memory");'
            if code.count(marker) != 1:
                raise ValueError('Unexpected status loop')
            compile_probe(name, code.replace(PROBES[2],name).replace(marker, fence+'\n'+marker))
        elif name == PROBES[4]:
            build_fenced()
        else:
            subprocess.run(['make', '-C', ROOT / 'sw', wl['cpu_bin']], check=True)
        capture(wl, dest)
    else:
        run(wl, dest, rc.GEM5_CFG, 'rtl' if label == 'hybrid' else 'fast')
        if label == 'fast' and name in (PROBES[2], PROBES[5], PROBES[6]):
            ctrl = DEST / 'mmio_off'
            ctrl.mkdir(exist_ok=True)
            run(wl, ctrl, rc.GEM5_CFG, 'fast', ['--disable-mmio-service'])
        if label == 'fast' and name in (PROBES[0], PROBES[4]):
            ctrl = DEST / 'sbuffer_off'
            ctrl.mkdir(exist_ok=True)
            run(wl, ctrl, rc.GEM5_CFG, 'fast', ['--disable-sbuffer-model'])


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label', choices=('rtl', 'fast', 'hybrid'))
    args = parser.parse_args()
    with ThreadPoolExecutor(2) as pool:
        list(pool.map(lambda name: execute(name, args.label), PROBES))
