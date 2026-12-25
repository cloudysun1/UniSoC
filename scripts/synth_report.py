"""Summarize a checked Yosys SoC run by instance, counting each memory as one cell."""
import argparse
from collections import Counter
from functools import lru_cache
import json
from pathlib import Path


def summarize(path):
    stats = json.loads(path.read_text())
    modules = stats['modules']

    @lru_cache(None)
    def walk(name):
        counts = Counter()
        for kind, n in modules[name]['num_cells_by_type'].items():
            if kind.startswith('$'):
                counts[kind] += n
            else:
                for key, value in walk('\\'+kind).items():
                    counts[key] += n * value
        return counts

    def row(counts):
        return {'cells': sum(counts.values()), 'memory_cells': counts['$mem_v2'],
                'latches': sum(n for k, n in counts.items() if 'LATCH' in k.upper()),
                'flip_flop_cells': sum(n for k, n in counts.items() if 'DFF' in k.upper())}

    total = walk('\\soc_top')
    if row(total)['cells'] != stats['design']['num_cells']:
        raise ValueError(f'Hierarchy mismatch in {path}')
    subsystems = {k: row(walk('\\'+k)) for k in modules['\\soc_top']['num_cells_by_type']
                  if not k.startswith('$')}
    return {'tool': stats['creator'], 'total': row(total), 'subsystems': subsystems,
            'cell_types': dict(sorted(total.items()))}


if __name__ == '__main__':
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--out', type=Path, default=Path(__file__).resolve().parents[1]/'out/synth/system')
    args = ap.parse_args()
    report = {name: summarize(args.out/file) for name, file in
              [('word', 'stat.json'), ('generic', 'gates.json')]}
    print(json.dumps(report, indent=2))
