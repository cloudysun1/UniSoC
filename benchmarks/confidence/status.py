"""Count unique jobs from artifacts so a resume doesn't inflate the counts."""
from collections import Counter
from pathlib import Path
import json,time
base=Path(__file__).resolve().parents[2]
root=base/'out/confidence'
builds=Counter()
jobs=Counter()
for p in root.glob('c?g?r?'):
    f=p/'build.log'
    if not f.is_file():
        builds['prepare']+=1
        continue
    with f.open('rb') as tail:
        tail.seek(max(0,f.stat().st_size-2048))
        last=tail.read().decode(errors='replace')
    builds['ok' if (p/'READY').exists() else 'error' if 'Traceback' in last else
           'fast' if (p/'rtl/sim/obj_dir/Vsoc_top').exists() else
           'compile' if (p/'rtl/sim/obj_dir/Vsoc_top.mk').exists() else
           'elaborate' if (p/'rtl/constellation/Constellation.sv').exists() else 'prepare']+=1
for p in (base/'results/confidence').glob('c?g?r?/*/*.json'):
    if p.name.endswith('_rtl_stats.json'):continue
    result=json.loads(p.read_text())
    jobs[p.parent.name+(' PASS' if result['passed'] else ' FAIL')]+=1
print(time.ctime(),dict(builds),dict(jobs))
log=(root/'runs.log').read_text().splitlines() if (root/'runs.log').exists() else []
for l in [s for s in log if s.endswith(' FAIL') or 'Error:' in s][-3:]:print(l[:170])
