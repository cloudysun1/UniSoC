"""Generate shorter, disjoint-buffer concurrent validation loads from workload 03."""
import argparse
import concurrent.futures
from phase2_rtl import capture
import subprocess
from phase2_run import ROOT, OUT, run
import run_compare as rc


def prepare(reverse):
    name = '05_reverse' if reverse else '04_offset'
    dest = OUT/'holdout'/name
    dest.mkdir(exist_ok=True,parents=True)
    src = (ROOT/'sw/workloads/03_hetero_concurrent.c').read_text()
    src = src.replace('03_hetero_concurrent',name).replace('4096','1024')
    src = src.replace('0x90100000ULL','0x90106000ULL').replace('256 KB cold','64 KB cold')
    src = src.replace('8192 lines miss 32 MB L3','two cold buffers')
    if reverse:
        src=src.replace('cpu_a[l * 8ULL]','cpu_a[(CPU_LINES-1-l) * 8ULL]')
        src=src.replace('cpu_b[l * 8ULL]','cpu_b[(CPU_LINES-1-l) * 8ULL]')
    (dest/(name+'.c')).write_text(src)
    binary=dest/(name+'.bin')
    subprocess.run(['riscv64-unknown-elf-gcc','-march=rv64imafdc','-mabi=lp64d','-mcmodel=medany',
                    '-O2','-ffreestanding','-nostdlib','-nostartfiles','-static','-Wall','-Wextra',
                    '-Isw/include','-T','sw/common/linker_cpu.ld','sw/common/start.S',dest/(name+'.c'),
                    '-o',dest/(name+'.elf'),'-lgcc'],check=True,cwd=ROOT)
    subprocess.run(['riscv64-unknown-elf-objcopy','-O','binary',dest/(name+'.elf'),binary],check=True)
    return dict(rc.WORKLOADS[2],name=name,cpu_bin=binary)


def execute(reverse):
    name='05_reverse' if reverse else '04_offset'
    dest=OUT/'holdout'/args.label
    dest.mkdir(exist_ok=True,parents=True)
    if args.label=='rtl':
        capture(prepare(reverse), dest)
    else:
        wl=dict(rc.WORKLOADS[2],name=name,cpu_bin=OUT/'holdout'/name/(name+'.bin'))
        run(wl,dest,rc.GEM5_CFG,'rtl' if args.label=='hybrid' else 'fast')


if __name__=='__main__':
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('label', choices=('fast','hybrid','rtl'))
    args=ap.parse_args()
    with concurrent.futures.ThreadPoolExecutor(2) as pool:
        list(pool.map(execute,[False,True]))
