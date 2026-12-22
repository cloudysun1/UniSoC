"""Elaborate a generated CPU configuration using the workspace's compiled XS classes."""
from arch_schema import size_bytes
import json
import os
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[1]


def scala(cpu):
    c = cpu
    count = c['num_cores']
    selected = 'ArgParser.getConfigByName("SocPointConfig")'
    if count > 1:
        selected = (f'ArgParser.parse(Array("--config", "SocPointConfig", "--num-cores", "{count}"))._1\n'
                    f'  require(p(XSTileKey).map(_.HartId) == (0 until {count}))')
    return f"""// Generated from the SoC configuration. Keep the DefaultConfig layer order.
package top

import org.chipsalliance.cde.config.Config
import xiangshan.XSTileKey
import system.SoCParamsKey

class SocPointConfig(n: Int) extends Config(
  OpenLLCConfig("{c['l3_size']}", ways = {c['l3_assoc']}, banks = 4)
    ++ ZhuJiangConfig("{c['l3_size']}", ways = {c['l3_assoc']})
    ++ L2CacheConfig("{c['l2_size']}", ways = {c['l2_assoc']}, inclusive = true, banks = 4, tp = false)
    ++ WithNKBL1D({int(c['l1d_size'][:-2])}, ways = {c['l1d_assoc']}, numMemChannels = 2)
    ++ new BaseConfig(n).alter((site, here, up) => {{
      case XSTileKey => up(XSTileKey).map(t => t.copy(
        DecodeWidth = {c['decode_width']}, RenameWidth = {c['rename_width']}, CommitWidth = {c['commit_width']},
        RobSize = {c['rob_size']}, VirtualLoadQueueSize = {c['lq_size']}, StoreQueuePhysicalSize = {c['sq_size']},
        frontendParameters = t.frontendParameters.copy(
          icacheParameters = t.frontendParameters.icacheParameters.copy(
            nSets = {int(c['l1i_size'][:-2])*1024//c['l1i_assoc']//64}, nWays = {c['l1i_assoc']}
          )
        )
      ))
    }})
)

object CheckSocPoint extends App {{
  val p = {selected}
  val t = p(XSTileKey).head
  val i = t.frontendParameters.icacheParameters
  val d = t.dcacheParametersOpt.get
  val l2 = t.L2CacheParamsOpt.get
  val l3 = p(SoCParamsKey).OpenLLCParamsOpt.get
  require(t.RobSize == {c['rob_size']} && t.VirtualLoadQueueSize == {c['lq_size']} && t.StoreQueuePhysicalSize == {c['sq_size']})
  require(t.DecodeWidth == {c['decode_width']} && t.RenameWidth == {c['rename_width']} && t.CommitWidth == {c['commit_width']})
  require(i.nSets * i.nWays * 64 == {int(c['l1i_size'][:-2])*1024} && i.nWays == {c['l1i_assoc']})
  require(d.nSets * d.nWays * 64 == {int(c['l1d_size'][:-2])*1024} && d.nWays == {c['l1d_assoc']})
  require(l2.sets * l2.ways * 64 * t.L2NBanks == {size_bytes(c['l2_size'])} && l2.ways == {c['l2_assoc']})
  require(l3.sets * l3.ways * 64 * l3.banks == {size_bytes(c['l3_size'])} && l3.ways == {c['l3_assoc']})
  println(s"XS ROB=${{t.RobSize}} LQ=${{t.VirtualLoadQueueSize}} SQ=${{t.StoreQueuePhysicalSize}} L2sets=${{l2.sets}} L3sets=${{l3.sets}}")
}}
"""

def build(directory, elaborate=False):
    directory = directory.resolve()
    classes = directory/'classes'
    classes.mkdir(exist_ok=True, parents=True)
    def paths(module):
        path = ROOT/'third_party/XiangShan/out'/(module+'.json')
        if not path.exists():
            raise SystemExit('Initialize XiangShan classpath with make xs_rtl first')
        return [p.split(':',3)[3] for p in json.loads(path.read_text())['value']]
    cp = paths('xiangshan/runClasspath') + paths('rocket-chip/scalaCompilerClasspath')
    java = ['java', '-Xmx64G', '-Xss32m', '-XX:ActiveProcessorCount=16',
            '-cp', os.pathsep.join([str(classes), *cp])]
    def run(*args):
        env = dict(os.environ, PATH=str(ROOT/'third_party/XiangShan/src/main/resources') + os.pathsep + os.environ['PATH'])
        subprocess.run([*java, *args], cwd=directory, check=True, env=env)
    run('scala.tools.nsc.Main','-usejavacp','-d',classes,'SocPointConfig.scala')
    run('top.CheckSocPoint')
    if elaborate:
        (directory/'build/rtl').mkdir(exist_ok=True, parents=True)
        run('top.TopMain','--target-dir','build/rtl','--config','SocPointConfig',
            '--issue','E.b','--num-cores',str(json.loads(
                (directory.parents[1]/'configs/resolved.json').read_text())['cpu']['num_cores']),'--target','systemverilog',
            '--firtool-opt','-O=release --disable-annotation-unknown --lowering-options=explicitBitcast,disallowLocalVariables,disallowPortDeclSharing,locationInfoStyle=none',
            '--split-verilog','--dump-fir','--firtool-binary-path',ROOT/'tools/firtool/bin/firtool',
            '--llc','OpenLLC','--fpga-platform','--reset-gen','--firtool-opt','--ignore-read-enable-mem',
            '--firtool-opt','--default-layer-specialization=disable')

# Fingerprint of the CPU preset previously elaborated with upstream DefaultConfig.
# Only this exact CPU can reuse third_party/XiangShan/build/rtl.
DEFAULT_CPU = 'afefc6d0d4b1677c80c4f660b8e2abaa61ea5be04356747ab81bb7ce3eb9851c'


def ensure(point):
    from arch_schema import digest
    from gen_soc_config import write_changed
    cpu = json.loads((point/'configs/resolved.json').read_text())['cpu']
    directory = point/'out/xs'
    if (directory/'SocPointConfig.scala').read_text() != scala(cpu):
        raise ValueError('Stale XS configuration')
    if digest(cpu) == DEFAULT_CPU:
        top = ROOT/'third_party/XiangShan/build/rtl/XSTop.sv'
        if not top.exists():
            raise SystemExit('Run make xs_rtl for the upstream DefaultConfig')
        return top.parent
    stamp = directory/'build/validated.scala'
    rtl = directory/'build/rtl'
    if not stamp.exists() or stamp.read_text() != scala(cpu) or not (rtl/'XSTop.sv').is_file():
        stamp.unlink(missing_ok=True)
        build(directory, elaborate=True)
        if not (rtl/'XSTop.sv').is_file():
            raise RuntimeError('Missing elaborated XSTop')
        write_changed(stamp, scala(cpu))
    return rtl


if __name__ == '__main__':
    import argparse
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--point', type=Path, default=ROOT)
    parser.add_argument('--check', action='store_true')
    args = parser.parse_args()
    if args.check:
        build(args.point/'out/xs')
    else:
        print('XiangShan RTL', ensure(args.point))
