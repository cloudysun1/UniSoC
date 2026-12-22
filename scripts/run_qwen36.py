"""After sourcing scripts/env.sh, run this script from the SoC root."""
import json
import os
import shutil
import subprocess
import run_compare as rc
from run_qwen import ROOT, POINT

os.chdir(ROOT)
build = ROOT/'out/qwen36'
rc.LOGS_DIR = ROOT/'results/qwen36'
os.environ['SOC_MEMORY'] = 'fast'
def host(mode):
    subprocess.run(['/usr/bin/python3','scripts/qwen36.py',mode],check=True)

for f in ('configs/resolved.json','rtl/memory/config.json'):
    if (ROOT/f).read_bytes() != (POINT/f).read_bytes():
        raise RuntimeError(f'Default hardware mismatch: {f}')
subprocess.run(['python3','scripts/arch_archive.py'],check=True)
host('capture')
(build/'sw/include').mkdir(parents=True,exist_ok=True)
shutil.copyfile(POINT/'sw/include/soc_mmap.h',build/'sw/include/soc_mmap.h')
subprocess.run(['make','-C','sw',f'ARCH_DIR={build}','QWEN_LAYER_REPLAY=1',
                'CPU_WORKLOADS=04_qwen_qproj','GPU_KERNELS=qwen_qproj_kernel','all'],check=True)
wl = dict(name='05_qwen_vtrace',cpu_bin=build/'sw/build/04_qwen_qproj.bin',
          gpu_bin=build/'sw/build/qwen_qproj_kernel.bin',max_cycles=4000000)
for mode in ('fast','rtl'):
    res = rc.run_gem5(wl,None,POINT) if mode=='fast' else rc.run_rtl(wl,None)
    (rc.LOGS_DIR/(mode+'.json')).write_text(json.dumps(res,indent=2)+'\n')
    print(res,flush=True)
    if not res['passed']:
        raise RuntimeError(res['log'])
    host(mode)
