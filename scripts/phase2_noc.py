"""Check the PopNet terminal model in both standalone and DDR4 modes."""
import csv
import json
from pathlib import Path
import subprocess
from concurrent.futures import ThreadPoolExecutor

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT/'results/phase2/network'
WORK = ROOT/'out/phase2'


def test(point):
    fabric = ROOT/point
    cfg = json.loads((fabric/'Constellation.json').read_text())
    expected = dict(rows=2, cols=2, router_payload_bits=396, terminal_payload_bits=396,
                    virtual_channels=2, combine_rcva='auto', router_pipe_latency=2,
                    link_flits_per_cycle=1)
    if any(cfg[k]!=v for k,v in expected.items()):
        raise ValueError(f'Unexpected fabric parameters in {fabric}')
    obj = WORK/fabric.name/'paired'
    obj.mkdir(parents=True,exist_ok=True)
    with (obj/'build.log').open('w') as log:
        subprocess.run(['make','-C',ROOT/'benchmarks/noc/paired',f'TOP={fabric}/Constellation.sv',
                        f'OBJ={obj}'],check=True,stdout=log,stderr=subprocess.STDOUT)
    for ddr in [False,True]:
        cmd = [obj/'check',str(cfg['router_fifo_depth']), '2',str(int(cfg['routing']=='yx_dor')),
               '396','1','2','2']
        if ddr:
            cmd.append('--ddr')
        res = subprocess.check_output(cmd,text=True)
        rows = list(csv.DictReader(res.splitlines()))
        label = fabric.name+('_ddr' if ddr else '')
        (OUT/(label+'.csv')).write_text(res)
        failures = [r['case'] for r in rows if r['delivery_mismatch']!='0'
                    or r['max_cycle_delta']!='0' or r['inject_mismatch']!='0' or r['rtl_stalls']!=r['popnet_stalls']]
        print(label,len(rows),sum(int(r['flits']) for r in rows),failures,flush=True)
        if failures or len(rows)!=18:
            raise RuntimeError(label)


if __name__=='__main__':
    OUT.mkdir(exist_ok=True,parents=True)
    with ThreadPoolExecutor(3) as pool:
        list(pool.map(test,['rtl/constellation','out/noc/yx_dor_8_2','out/noc/xy_dor_2_2']))
