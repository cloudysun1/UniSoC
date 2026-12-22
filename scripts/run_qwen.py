"""Default SoC Qwen3-8B projection. Run after sourcing scripts/env.sh."""
import argparse
import csv
import json
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess

import run_compare as rc

ROOT = rc.SOC_ROOT
POINT = ROOT / 'out/phase3/pdf-default'
BUILD = ROOT / 'out/qwen'
OUT = ROOT / 'results/qwen'
DATA = ROOT / 'benchmarks/models/q_proj_sample'
NAME = '04_qwen_qproj'
WL = dict(name=NAME, cpu_bin=BUILD/'sw/build'/f'{NAME}.bin',
          gpu_bin=BUILD/'sw/build/qwen_qproj_kernel.bin', max_cycles=3000000)


def prepare():
    for f in ('configs/resolved.json', 'rtl/memory/config.json'):
        if (POINT/f).read_bytes() != (ROOT/f).read_bytes():
            raise ValueError(f'Default hardware mismatch in {f}')
    subprocess.run(['python3', 'scripts/arch_archive.py'], check=True)
    inc = BUILD/'sw/include'
    inc.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(POINT/'sw/include/soc_mmap.h', inc/'soc_mmap.h')
    subprocess.run(['make', '-C', 'sw', f'ARCH_DIR={BUILD}', f'CPU_WORKLOADS={NAME}',
                    'GPU_KERNELS=qwen_qproj_kernel', 'all'], check=True)
    # Share all upstream components between the two CModel runs.
    hybrid = BUILD/'hybrid'
    lib = Path('out/memory/base/libddr_rtl.so')
    (hybrid/lib).parent.mkdir(parents=True, exist_ok=True)
    for f in ('cmodel', 'rtl', 'configs', lib):
        src = (ROOT if f == lib else POINT)/f
        dest = hybrid/f
        if not dest.is_symlink():
            dest.symlink_to(src)
        if dest.resolve(strict=True) != src.resolve(strict=True):
            raise ValueError(f'Unexpected hybrid input {dest}')


def run(mode):
    rc.LOGS_DIR = OUT/'hybrid' if mode == 'hybrid' else OUT
    rc.LOGS_DIR.mkdir(parents=True, exist_ok=True)
    os.environ['SOC_MEMORY'] = 'rtl' if mode == 'hybrid' else 'fast'
    if mode == 'rtl':
        result = rc.run_rtl(WL, None)
    else:
        result = rc.run_gem5(WL, None, BUILD/'hybrid' if mode == 'hybrid' else POINT)
    (rc.LOGS_DIR/f'{mode}.json').write_text(json.dumps(result, indent=2))
    print(mode, result, flush=True)
    if not result['passed']:
        raise RuntimeError(result['log'])


def report():
    ref = struct.unpack('<32f', (DATA/'output.f32').read_bytes())
    rows, results = {}, {}
    for mode in ('fast', 'hybrid', 'rtl'):
        folder = OUT/'hybrid' if mode == 'hybrid' else OUT
        res = json.loads((folder/f'{mode}.json').read_text())
        log = Path(res['log']).read_text()
        bits = list(map(int, re.findall(r'\[QROW\] (\d+)', log)))
        vals = struct.unpack('<32f', struct.pack('<32I', *bits))
        if not res['passed'] or not all(abs(x-y) <= 1e-5 for x,y in zip(vals, ref)):
            raise ValueError(f'{mode} output check failed')
        res['max_abs_error'] = max(abs(x-y) for x,y in zip(vals, ref))
        rows[mode], results[mode] = bits, res
    with (OUT/'outputs.csv').open('w') as f:
        w = csv.writer(f)
        w.writerow(['row', 'reference', *rows])
        values = [struct.unpack('<32f', struct.pack('<32I', *v)) for v in rows.values()]
        for i, v in enumerate(zip(ref, *values)):
            w.writerow([i, *v])
    with (OUT/'comparison.csv').open('w') as f:
        w = csv.writer(f)
        w.writerow(['metric', *results, 'fast_vs_rtl_pct', 'hybrid_vs_rtl_pct'])
        for key in results['fast']['metrics']:
            if all(key in r['metrics'] for r in results.values()):
                a,b,c = [r['metrics'][key] for r in results.values()]
                w.writerow([key,a,b,c, *((round((x/c-1)*100,4) if c else '') for x in (a,b))])
    summary = dict(results=results, bit_identical=rows['fast']==rows['hybrid']==rows['rtl'])
    (OUT/'summary.json').write_text(json.dumps(summary, indent=2)+'\n')
    print((OUT/'comparison.csv').read_text())


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--report-only', action='store_true')
    args = parser.parse_args()
    os.chdir(ROOT)
    if not args.report_only:
        prepare()
        for mode in ('fast', 'hybrid', 'rtl'):
            run(mode)
    report()
