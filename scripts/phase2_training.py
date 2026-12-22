"""Compare alternative load training events with the same GPU bridge and firmware."""
from concurrent.futures import ThreadPoolExecutor
from phase2_run import rc, run, OUT

MODES = ('observed','first','blocked','tags','filtered')
TRAIN = OUT/'training'


def run_case(label):
    dest = TRAIN/label
    dest.mkdir(exist_ok=True,parents=True)
    run(rc.WORKLOADS[2], dest, rc.GEM5_CFG, 'fast', ['--stream-training',label])


if __name__=='__main__':
    with ThreadPoolExecutor(4) as pool:
        list(pool.map(run_case,MODES))
