"""Exercise both NoC generators on 24 configurations, without building the full SoC."""
from concurrent.futures import ThreadPoolExecutor
from itertools import product
import json
import subprocess
import sys

from arch_check import generated, require, sha
from arch_schema import digest
from gen_soc_config import ROOT, prepare, resolve


def fabric(combo):
    route, vc, depth, bits = combo
    cfg = resolve(ROOT/'configs/soc_arch.yaml', [
        f'noc.routing={route}', f'noc.virtual_channels={vc}', f'noc.router_fifo_depth={depth}',
        f'noc.router_payload_bits={bits}', 'noc.combine_rcva=auto'])
    point = ROOT/'out/phase3/fabrics'/digest(cfg)
    prepare(cfg, point)
    with (point/'generator.log').open('w') as log:
        subprocess.run([sys.executable, ROOT/'scripts/build_constellation.py','--point',point],
                       check=True, stdout=log,stderr=subprocess.STDOUT)
    generated(point, cfg)
    sv = point/'rtl/constellation/Constellation.sv'
    require(json.loads(sv.with_suffix('.json').read_text()) == cfg['noc'], str(sv))
    require('module Constellation_NoC(' in sv.read_text(), str(sv))
    with (point/'lint.log').open('w') as log:
        subprocess.run(['verilator','--lint-only','--top-module','Constellation_NoC',
                        '-Wno-WIDTH','-Wno-UNSIGNED','-Wno-CASEINCOMPLETE',sv],
                       check=True,stdout=log,stderr=subprocess.STDOUT)
    return dict(id=digest(cfg), routing=route, vcs=vc, depth=depth, bits=bits,
                sv_sha256=sha(sv), lint='PASS')


if __name__ == '__main__':
    grid = product(('xy_dor','yx_dor'), (2,4), (2,4,8), (256,396))
    with ThreadPoolExecutor(4) as pool:
        rows = list(pool.map(fabric,grid))
    dest = ROOT/'results/phase3'
    dest.mkdir(exist_ok=True,parents=True)
    (dest/'noc.json').write_text(json.dumps(rows,indent=2)+'\n')
    print('Generated', len(rows),'fabric configurations,',len({r['sv_sha256'] for r in rows}),'distinct RTL files')
