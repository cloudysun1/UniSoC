"""Compile Constellation against the same Rocket-Chip classes as XiangShan."""
import argparse
import json
import re
from gen_soc_config import resolve, validate_noc, combined_rcva
import os
from pathlib import Path
import subprocess

parser = argparse.ArgumentParser()
parser.add_argument('--point', type=Path)
parser.add_argument('--variant', nargs=3, metavar=('ROUTING','DEPTH','VCS'),
                    help='Generate a standalone test point in out/noc only')
parser.add_argument('--bits',type=int)
parser.add_argument('--shape', type=int, nargs=2, metavar=('COLS','ROWS'), default=(2,2))
parser.add_argument('--split-rcva',action='store_true')
args = parser.parse_args()
root = Path(__file__).resolve().parents[1]
xs = root / "third_party/XiangShan/out"
src = root / "third_party/constellation/src/main/scala"
point = args.point.resolve() if args.point else root
out = point / "out/noc"
classes = out / "classes"
classes.mkdir(parents=True, exist_ok=True)

def paths(name):
    file = xs / (name + '.json')
    if not file.is_file():
        raise SystemExit(f"Missing {file}. Run make xs_rtl first.")
    return [item.split(':', 3)[3] for item in json.loads(file.read_text())['value']]

cp = os.pathsep.join(paths('xiangshan/compileClasspath') + paths('rocket-chip/scalaCompilerClasspath') + [str(classes),str(xs.parent/'rocket-chip/src/main/resources')])
plugin = paths('rocket-chip/scalacPluginClasspath')[0]
scala = [p for d in ['channel','router','noc','routing','topology','util'] for p in sorted((src/d).rglob('*.scala'))]
# XiangShan's Rocket-Chip keeps the crossing types in diplomacy.
for i, path in enumerate(scala):
    old = 'prci.{ClockCrossingType, NoCrossing}'
    if old in path.read_text():
        scala[i] = out / path.name
        if not scala[i].exists() or path.stat().st_mtime > scala[i].stat().st_mtime:
            scala[i].write_text(path.read_text().replace(old, 'diplomacy.{ClockCrossingType, NoCrossing}'))
scala += list((root/'rtl/constellation').glob('*.scala'))
java = ['java','-Xmx12G','-cp',cp]
if not (classes/'SocFabric.class').exists() or any(p.stat().st_mtime > (classes/'SocFabric.class').stat().st_mtime for p in scala):
    subprocess.run(java+['scala.tools.nsc.Main','-usejavacp','-language:reflectiveCalls','-Xplugin:'+plugin,'-d',classes,*scala],cwd=out,check=True)
noc = (json.loads((point/'configs/resolved.json').read_text()) if args.point else resolve(root/'configs/soc_arch.yaml'))['noc']
target = point/'rtl/constellation/Constellation.sv'
target.parent.mkdir(exist_ok=True, parents=True)
if args.variant:
    routing, depth, vcs = args.variant
    noc.update(routing=routing, router_fifo_depth=int(depth), virtual_channels=int(vcs))
    noc.update(router_payload_bits=args.bits or 396, combine_rcva=False if args.split_rcva else 'auto')
    x,y = args.shape
    noc.update(topology="line" if y==1 else "mesh", cols=x, rows=y)
    validate_noc(noc)
    suffix = (f"_{args.bits}b" if args.bits else "") + ("_split" if args.split_rcva else "")
    if (x,y)!=(2,2):
        suffix += f"_{x}x{y}"
    out = out / f"{routing}_{int(depth)}_{int(vcs)}{suffix}"
    out.mkdir(exist_ok=True)
    target = out/'Constellation.sv'
validate_noc(noc)
params = (noc["cols"],noc["rows"],int(noc["routing"]=="yx_dor"),
          noc["router_fifo_depth"],noc["virtual_channels"],noc["router_payload_bits"],int(combined_rcva(noc)),int(noc["topology"]=="torus"))
subprocess.run(java+['SocFabric',*map(str,params)],cwd=out,check=True)
# The standalone top has no diplomatic parent to infer ID widths or reset type.
fir = (out/'NoC.fir').read_text()
def specialize(m):
    line = re.sub(r'([ei][a-z]+_id) : UInt}', r'\1 : UInt<3>}', m[0])
    return line.replace('reset : Reset', 'reset : UInt<1>')
(out/'top.fir').write_text(re.sub(r'^    output io : .*router_clocks.*$', specialize, fir, flags=re.M))
subprocess.run(['firtool','top.fir','--default-layer-specialization=enable',
                '--disable-all-randomization','--strip-debug-info',
                '--lowering-options=disallowLocalVariables,disallowPackedArrays',
                '-o','NoC.sv'],cwd=out,check=True)
# Avoid module collisions with other independently generated Chisel blocks.
sv = (out/'NoC.sv').read_text()
names = re.findall(r'^module (\w+)', sv, re.M)
assert 'NoC' in names
sv = re.sub(r'\b('+'|'.join(names)+r')\b', r'Constellation_\1', sv)
if noc["router_payload_bits"] != 396 or noc["cols"]*noc["rows"] != 4:
    sv = re.sub(r'\bConstellation_NoC\b', 'Constellation_Inner', sv)
    sv = re.sub(r'\bConstellation_SocWidthAdapter\b', 'Constellation_NoC', sv)
    assert 'module Constellation_NoC(' in sv
if not target.exists() or target.read_text() != sv:
    target.write_text(sv)
target.with_suffix(".json").write_text(json.dumps(noc, indent=2) + "\n")
print(f"Generated {target}")
