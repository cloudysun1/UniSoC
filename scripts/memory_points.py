"""Independent DDR4 test points. The last four are held out from calibration."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import subprocess
from build_litedram import ROOT, generate, configuration

POINTS = {
    'base': {}, 'shallow': dict(cmd_depth=2), 'deep': dict(cmd_depth=16),
    'small_r':dict(read_depth=4), 'small_w':dict(write_depth=4),
    'limited':dict(max_outstanding=4), 'open':dict(auto_precharge=False),
    'aligned':dict(bank_alignment=32768),
    'hold_a':dict(bank_alignment=16384,cmd_depth=4,read_depth=8,write_depth=8),
    'hold_b':dict(cmd_depth=16,max_outstanding=8,auto_precharge=False),
    'hold_c':dict(controller_div=4,read_time=16,write_time=8),
    'hold_d':dict(controller_div=4,bank_alignment=65536,cmd_depth=4,read_depth=8,
                  write_depth=4,read_time=8,write_time=8,auto_precharge=False),
}


def build(name, target):
    obj=ROOT/'out/memory'/name
    path=ROOT/'rtl/memory' if name=='base' else obj/'src'
    obj.mkdir(parents=True,exist_ok=True)
    with (obj/(target+'.log')).open('w') as f:
        subprocess.run(['make','-C',ROOT/'cmodel/memory',target,f'OBJ={obj}',f'D={path}'],
                       check=True, stdout=f, stderr=subprocess.STDOUT)


if __name__=='__main__':
    import sys
    for name,params in POINTS.items():
        dest=ROOT/'rtl/memory' if name=='base' else ROOT/'out/memory'/name/'src'
        generate(dict(configuration(),**params),dest)
    with ThreadPoolExecutor(5) as pool:
        list(pool.map(lambda name:build(name,sys.argv[1] if len(sys.argv)>1 else 'all'),POINTS))
