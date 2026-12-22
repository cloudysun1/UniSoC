"""Capture the unmodified default SoC with the passive Verilator harness."""
from concurrent.futures import ThreadPoolExecutor
import os
import subprocess

from phase2_run import ROOT, OUT
import run_compare as rc


def capture(wl, dest):
    name = wl['name']
    dest.mkdir(exist_ok=True, parents=True)
    cmd = [ROOT/'out/phase2/trace_soc','--cpu-bin',wl['cpu_bin'],
           '--max-cycles',str(max(850000,wl['max_cycles'])),
           '--stats-json',dest/(name+'_rtl_stats.json')]
    if wl['gpu_bin']:
        cmd.extend(['--gpu-bin',wl['gpu_bin']])
    log = dest/(name+'_rtl.log')
    env = dict(os.environ, SOC_TRAFFIC=str(dest/(name+'.csv')))
    if name in ('01_noc_mem_bench', '10_store_probe', '14_fenced_store'):
        env['SOC_STORE_MASKS'] = str(dest/(name+'.masks.csv'))
    if name in ('01_noc_mem_bench', '14_fenced_store'):
        env['SOC_HOST_EVENTS'] = str(dest/(name+'.host.csv'))
    with log.open('w') as f:
        subprocess.run(cmd,check=True,env=env,
                       stdout=f,stderr=subprocess.STDOUT)
    if '[PASS] '+name not in log.read_text():
        raise RuntimeError(log)


if __name__=='__main__':
    rc.check_network(False,True)
    rc.check_memory([],True)
    subprocess.run(['bash','scripts/trace_rtl.sh'],check=True,cwd=ROOT)
    with ThreadPoolExecutor(3) as pool:
        list(pool.map(lambda w:capture(w,OUT/'rtl'),rc.WORKLOADS))
