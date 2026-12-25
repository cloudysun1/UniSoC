#!/usr/bin/env python3
"""Map the checked SoC to generic gates in parallel, retaining inferred SRAMs."""
import argparse
import json
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).resolve().parents[1]


def run(yosys, folder, commands):
    folder.mkdir(parents=True, exist_ok=True)
    (folder/'run.ys').write_text(commands)
    with (folder/'run.log').open('w') as log:
        subprocess.run([yosys, '-Q', '-s', 'run.ys'], cwd=folder, stdout=log,
                       stderr=subprocess.STDOUT, check=True)


def split(source, folder, count):
    # Only split at module boundaries. Copy the port declarations of direct
    # dependencies into each job. No implementation is omitted at link time.
    data = source.read_bytes()
    head, *bodies = data.split(b'\nend\n')
    if bodies.pop().strip():
        raise ValueError('Incomplete RTLIL')
    auto, first = head.split(b'\n', 2)[1:]
    if not auto.startswith(b'autoidx '):
        raise ValueError('Expected Yosys write_rtlil -readable format')
    mods = {}
    for body in [first, *bodies]:
        name = re.search(rb'^module (\\\S+)$', body, re.M)[1]
        if name in mods or b'attribute \\blackbox ' in body:
            raise ValueError(name)
        mods[name] = body + b'\nend\n'
    groups = [set() for _ in range(count)]
    sizes = [0]*count
    for name in sorted(mods, key=lambda k: -len(mods[k])):
        idx = sizes.index(min(sizes))
        groups[idx].add(name)
        sizes[idx] += len(mods[name])
    for i, group in enumerate(groups):
        path = folder/str(i)
        path.mkdir(exist_ok=True, parents=True)
        with (path/'input.il').open('wb') as f:
            f.write(auto+b'\n')
            refs = set()
            for name in sorted(group):
                f.write(mods[name])
                refs.update(re.findall(rb'^  cell (\\\S+) ', mods[name], re.M))
            for name in sorted(refs-group):
                f.write(b'attribute \\blackbox 1\nmodule '+name+b'\n')
                ports = re.findall(rb'^  wire [^\n]*?\b(?:input|output|inout) \d+ [^\n]+$', mods[name], re.M)
                f.write(b'\n'.join(ports)+b'\nend\n')
    return groups


MAP = '''read_rtlil input.il
opt -fast
techmap
opt -fast
check -assert
write_rtlil -readable mapped.il
'''


def ports(netlist):
    # Compare the actual declarations, including directions, IDs and widths.
    pattern = re.compile(rb'^module (\\\S+)$|^  wire [^\n]*?\b(?:input|output|inout) \d+ [^\n]+$', re.M)
    found = {}
    for match in pattern.finditer(netlist):
        if match[1]:
            items = found[match[1]] = set()
        else:
            items.add(match[0])
    return found


def link(out, count, yosys):
    # The generated module declarations are for cross-partition ports only.
    # Require one implementation per original module and unchanged interfaces.
    paths = [out/'parts'/str(i) for i in range(count)]
    auto = 0
    for path in paths:
        log = (path/'run.log').read_text()
        if 'Found and reported 0 problems.' not in log or 'End of script.' not in log:
            raise ValueError(f'Unverified partition {path}')
        with (path/'mapped.il').open('rb') as f:
            f.readline()
            auto = max(auto, int(f.readline().split()[1]))
    target = out/'gates.il'
    seen = set()
    with target.with_suffix('.tmp').open('wb') as dst:
        dst.write(b'autoidx %d\n' % auto)
        for path in paths:
            original = (path/'input.il').read_bytes().split(b'\nattribute \\blackbox', 1)[0]
            interfaces = ports(original)
            expected = set(interfaces)
            actual = set()
            with (path/'mapped.il').open('rb') as stream:
                stream.readline()
                stream.readline()
                modules = stream.read().split(b'\nend\n')
            if modules.pop().strip():
                raise ValueError(f'Incomplete partition {path}')
            for body in modules:
                if b'attribute \\blackbox ' in body:
                    continue
                name = re.search(rb'^module (\S+)$', body, re.M)[1]
                if ports(body)[name] != interfaces[name]:
                    raise ValueError(f'Changed ports in {name}')
                if name in seen:
                    raise ValueError(f'Duplicate module {name}')
                seen.add(name)
                actual.add(name)
                dst.write(body+b'\nend\n')
            if actual != expected:
                raise ValueError(f'Mismatched module definitions in {path}: {actual ^ expected}')
    if b'\\soc_top' not in seen:
        raise ValueError('Missing soc_top')
    target.with_suffix('.tmp').replace(target)
    print('Merged', len(seen), 'implementations', flush=True)
    run(yosys, out/'link', '''read_rtlil ../gates.il
hierarchy -simcheck -top soc_top
tee -o ../gates.json stat -json
''')
    stats = json.loads((out/'gates.json').read_text())['design']
    others = [cell for cell in stats['num_cells_by_type']
              if cell.startswith('$') and not cell.startswith('$_') and cell != '$mem_v2']
    if others or stats['num_processes'] or stats['num_memories']:
        raise ValueError(f'Incomplete technology mapping: {others}')
    print(stats)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--out', type=Path, default=ROOT/'out/synth/system')
    ap.add_argument('--yosys', type=Path, default=ROOT/'tools/yosys-native/bin/yosys')
    ap.add_argument('--jobs', type=int, default=24)
    args = ap.parse_args()
    out = args.out.resolve()
    folder = out/'parts'
    yosys = args.yosys.resolve()
    run(yosys, out/'convert', '''read_rtlil ../soc.il
hierarchy -simcheck -top soc_top
write_rtlil -readable ../readable.il
''')
    groups = split(out/'readable.il', folder, args.jobs*2)

    def worker(i):
        path = folder/str(i)
        run(yosys, path, MAP)
        print(f'Mapped {path}', flush=True)

    with ThreadPoolExecutor(args.jobs) as pool:
        list(pool.map(worker, range(len(groups))))
    link(out, len(groups), yosys)


if __name__ == '__main__':
    main()
