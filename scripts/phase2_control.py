"""Repeat the GPU workloads with only the extra CBO.FLUSH service disabled."""
from concurrent.futures import ThreadPoolExecutor

from phase2_gpu_check import CASES, workload
from phase2_run import OUT, rc, run


def control(wl):
    dest = OUT / 'control' / 'unmodeled'
    dest.mkdir(exist_ok=True, parents=True)
    run(wl, dest, rc.GEM5_CFG, 'fast', ['--disable-cmo-service'])


if __name__ == '__main__':
    workloads = list(rc.WORKLOADS[1:])
    for name in ('04_offset', '05_reverse'):
        firmware = OUT / 'holdout' / name / (name + '.bin')
        workloads.append(dict(rc.WORKLOADS[2], name=name, cpu_bin=firmware))
    workloads.extend(workload(name) for name in CASES)
    with ThreadPoolExecutor(3) as pool:
        list(pool.map(control, workloads))
