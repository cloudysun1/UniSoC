#!/usr/bin/env python3
"""Elaborate the digital SoC and emit a generic Yosys netlist with inferred RAMs."""
import argparse
import json
from pathlib import Path
import re
import shlex
import subprocess

ROOT = Path(__file__).resolve().parents[1]


def make_controller(source, target):
    """Enable every synchronous block, including Migen's named RAM ports."""
    text = source.read_text()
    clock = 'always @(posedge sys_clk) begin'
    blocks = text.count(clock)
    if (text.count('module LiteDDR4(') != 1 or text.count('input sys_clk,') != 1
            or not blocks or text.count('sys_clk') != blocks + 1
            or len(re.findall(r'\b(?:posedge|negedge)\b', text)) != blocks
            or 'sys_ce' in text):
        raise ValueError(f'Unrecognized LiteDDR4 clock structure in {source}')
    text = text.replace('module LiteDDR4(', 'module LiteDDR4_ce(')
    text = text.replace('input sys_clk,', 'input sys_ce,\n\tinput sys_clk,')
    target.write_text(text.replace(clock, 'always @(posedge sys_clk) if (sys_ce) begin'))


def csr_sources(rtl, out):
    """Route the existing unlock expression through the child modport.

    Slang splits the shared slave modport at hierarchy boundaries. Otherwise
    the undriven child output conflicts with the real parent assignment.
    Keep this wiring change local to the hardware build.
    """
    data, unit = 'VX_csr_data.sv', 'VX_csr_unit.sv'
    child = (rtl/'core'/data).read_text()
    parent = (rtl/'core'/unit).read_text()
    driver = 'assign sched_csr_if.csr_unlock ='
    connection = ' .sched_csr_if'
    if ('csr_unlock' in child or child.count('VX_sched_csr_if.slave') != 1
            or parent.count(driver) != 1 or parent.count(connection) != 1
            or parent.count('    VX_csr_data #(') != 1
            or 'soc_unlock' in parent or child.count('endmodule') != 1):
        raise ValueError('Review Vortex scheduler CSR modport ownership')
    child = child.replace('VX_sched_csr_if.slave', 'input wire soc_unlock,\n    VX_sched_csr_if.slave')
    child = child.replace('endmodule', '    assign sched_csr_if.csr_unlock = soc_unlock;\nendmodule')
    parent = parent.replace('    VX_csr_data #(', '    wire soc_unlock;\n    VX_csr_data #(')
    parent = parent.replace(connection, ' .soc_unlock(soc_unlock),\n        .sched_csr_if')
    parent = parent.replace(driver, 'assign soc_unlock =')
    (out/data).write_text(child)
    (out/unit).write_text(parent)
    return out/data, out/unit


def validate_inputs(arch):
    from arch_check import generated, require
    from arch_xs import DEFAULT_CPU, scala
    from arch_schema import digest
    from build_litedram import board_args, parameters
    from gen_soc_config import resolve

    expected = resolve(ROOT/'configs/soc_arch.yaml') if arch == ROOT else None
    cfg = generated(arch, expected)
    meta = parameters(cfg['memory']['ddr4'], **board_args(cfg))[2]
    require(json.loads((arch/'rtl/memory/config.json').read_text()) == meta,
            'Stale DDR4 configuration, regenerate the point')
    require(json.loads((arch/'rtl/constellation/Constellation.json').read_text()) == cfg['noc'],
            'Stale Constellation configuration, regenerate the point')
    if digest(cfg['cpu']) != DEFAULT_CPU:
        require((arch/'out/xs/build/validated.scala').read_text() == scala(cfg['cpu']),
                'Stale XiangShan RTL, regenerate the point')


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--out', type=Path)
    ap.add_argument('--arch-dir', type=Path, default=ROOT)
    ap.add_argument('--yosys', default=str(ROOT/'tools/yosys-native/bin/yosys'))
    ap.add_argument('--prepare', action='store_true')
    args = ap.parse_args()
    arch = args.arch_dir.resolve()
    out = args.out.resolve() if args.out else arch/'out/synth/system'
    validate_inputs(arch)
    if any(c.isspace() or c in ';#' for c in str(arch)+str(out)):
        ap.error('Use architecture and output paths without whitespace or Yosys separators')
    out.mkdir(parents=True, exist_ok=True)
    mk = (arch/'configs/arch.mk').read_text()
    config = dict(re.findall(r'^override (\w+) := (.*)$', mk, re.M))
    xs = (ROOT/'third_party/XiangShan/build/rtl' if config['SOC_DEFAULT_XS'] == '1'
          else arch/'out/xs/build/rtl')
    vx = ROOT/'third_party/vortex'
    r = vx/'hw/rtl'
    ce = out/'LiteDDR4_ce.v'
    make_controller(arch/'rtl/memory/LiteDDR4.v', ce)
    flags = ['-DSYNTHESIS', '-DVX_CFG_FPU_TYPE_STD', '-DVX_CFG_TCU_TYPE_TFR',
             *shlex.split(config['SOC_VX_FLAGS']), '-I'+str(arch/'rtl/include'),
             '-I'+str(arch/'rtl/memory'), '-Irtl/memory', '-I'+str(vx/'build_soc64/hw'),
             '-y', str(xs)]
    for lib in '. libs interfaces core mem cache amo vm dxa fpu tcu kmu'.split():
        if (r/lib).is_dir():
            flags += ['-y', str(r/lib), '-I'+str(r/lib)]
    files = [arch/'rtl/include/soc_arch_pkg.sv', 'rtl/noc/soc_noc_pkg.sv',
             r/'VX_gpu_pkg.sv', r/'fpu/VX_fpu_pkg.sv', r/'vm/VX_tlb_pkg.sv',
             r/'VX_trace_pkg.sv', *csr_sources(r, out), 'rtl/noc/soc_noc_fifo.sv',
             arch/'rtl/constellation/Constellation.sv', 'rtl/noc/soc_axi_ni_mst.sv',
             'rtl/noc/soc_axi_ni_slv.sv', 'rtl/noc/soc_constellation.sv',
             'rtl/wrappers/soc_periph_hub.sv', ce, 'rtl/memory/soc_ddr4_sim.sv',
             'rtl/wrappers/soc_vortex_complex.sv', 'rtl/wrappers/soc_xs_complex.sv',
             'rtl/top/soc_top.sv']
    inputs = ' '.join(map(str, [*flags, *files]))
    (out/'soc.f').write_text(inputs+'\n')
    script = out/'soc.ys'
    script.write_text(f'''read_slang --top soc_top --best-effort-hierarchy --single-unit --libraries-inherit-macros --ignore-assertions --unroll-limit 150000 -Y .sv -Y .v {inputs}
hierarchy -simcheck -top soc_top
opt_clean
memory_collect
write_rtlil {out}/soc.il
check -assert
tee -o {out}/stat.json stat -json
''')
    if not args.prepare:
        print(f'Synthesizing soc_top. See {out}/soc.log', flush=True)
        with (out/'soc.log').open('w') as log:
            subprocess.run([args.yosys, '-Q', '-s', script], stdout=log,
                           stderr=subprocess.STDOUT, cwd=ROOT, check=True)
        stats = json.loads((out/'stat.json').read_text())
        names = {name.lstrip('\\').split('$')[0] for name in stats['modules']}
        missing = {'XSTop', 'VX_fpu_std', 'Constellation_NoC', 'soc_periph_hub',
                   'LiteDDR4_ce'} - names
        if missing or stats['design']['num_processes']:
            raise ValueError(f'Incomplete synthesis, missing {missing}')
        print(f'Exporting {out}/soc.v', flush=True)
        with (out/'export.log').open('w') as log:
            subprocess.run([args.yosys, '-Q', '-p',
                            f'read_rtlil {out}/soc.il; hierarchy -simcheck -top soc_top; '
                            f'write_verilog -noattr -nodec {out}/soc.v'],
                           cwd=ROOT, stdout=log, stderr=subprocess.STDOUT, check=True)
        print('Verified soc_top', stats['design']['num_cells'], 'word-level cells')


if __name__ == '__main__':
    main()
