"""Phase 3 regression tests. No hardware builds required."""
import itertools
import json
import runpy
import unittest
from pathlib import Path
from tempfile import TemporaryDirectory

import arch_check
from arch_schema import digest
from arch_xs import DEFAULT_CPU
from arch_space import describe, overlay, presets
from gen_soc_config import candidate
from build_litedram import generate, parameters
from gen_soc_config import ROOT, generate_all, load_config, prepare, resolve, parse_simple_yaml

BASE = ROOT/'configs/soc_arch.yaml'


class TestArchitecture(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.out = Path(tmp.name)

    def test_default(self):
        cfg = resolve(BASE)
        self.assertEqual(parse_simple_yaml(BASE.read_text()), cfg)
        arch_check.generated(ROOT, cfg)
        if digest(cfg['cpu']) == DEFAULT_CPU:
            self.assertIn('SOC_DEFAULT_XS := 1', (ROOT/'configs/arch.mk').read_text())

    def test_noc_grid(self):
        ids = set()
        for route, vc, depth, bits in itertools.product(('xy_dor','yx_dor'),(2,4),(2,4,8),(256,396)):
            cfg = resolve(BASE, [f'noc.routing={route}', f'noc.virtual_channels={vc}',
                                 f'noc.router_fifo_depth={depth}', f'noc.router_payload_bits={bits}',
                                 'noc.combine_rcva=auto'])
            ids.add(digest(cfg))
            generate_all(cfg, self.out)
            p = runpy.run_path(str(self.out/'cmodel/configs/soc_arch_params.py'))
            self.assertEqual((p['NOC_Y_FIRST'], p['NOC_VCS'], p['NOC_FIFO_DEPTH'],
                              p['NOC_ROUTER_BITS'], p['NOC_COMBINE_RCVA']),
                             (route=='yx_dor', vc, depth, bits, vc==2))
        self.assertEqual(len(ids),24)

    def test_all_domains(self):
        cfg = resolve(BASE, ['cpu.rob_size=192','cpu.l2_size=1MB', 'vortex.num_cores=1',
                             'vortex.num_threads=8','memory.ddr4.cmd_depth=4',
                             'memory.ddr4.controller_div=4','noc.routing=yx_dor'])
        generate_all(cfg,self.out)
        generate(cfg['memory']['ddr4'], self.out/'rtl/memory')
        p = runpy.run_path(str(self.out/'cmodel/configs/soc_arch_params.py'))
        self.assertEqual(p['CPU_CONFIG'],cfg['cpu'])
        self.assertEqual(p['VORTEX_CONFIG'],cfg['vortex'])
        self.assertIn('RobSize = 192', (self.out/'out/xs/SocPointConfig.scala').read_text())
        self.assertIn('SOC_VX_THREADS          8U',(self.out/'sw/include/soc_mmap.h').read_text())
        self.assertIn('MEM_CONTROLLER_DIV 4',(self.out/'rtl/memory/ddr_params.svh').read_text())
        self.assertIn('cmd_depth = 4;', (self.out/'rtl/memory/controller.hh').read_text())
        self.assertEqual(json.loads((self.out/'rtl/memory/config.json').read_text()),
                         parameters(cfg['memory']['ddr4'])[2])
        arch_check.check_flags(self.out/'configs/arch.mk',cfg)

    def test_pdf_overlays(self):
        self.assertEqual(len(presets()),12)
        for name in presets():
            args = overlay(name,[])
            request, cfg, issues, ram = candidate(BASE,args)
            self.assertEqual(request['memory']['kind'],'lpddr5')
            self.assertTrue(any('SoC controller' in issue for issue in issues))
            with self.assertRaises(ValueError):
                resolve(BASE,args)
            if name.startswith('qwen3.'):
                self.assertIsNone(ram)
                self.assertTrue(any('word width' in issue for issue in issues))
                self.assertEqual(cfg['cpu']['l2_size'],'512kB')
            else:
                self.assertEqual(ram['peak_Bps'],12800000000)
                self.assertEqual(ram['capacity'],cfg['memory']['dram_size'])
            if name.startswith('remote_sensing.'):
                self.assertTrue(any('power-of-two set' in issue for issue in issues))
            if name.startswith(('dinov3.', 'olmoearth.')):
                native = resolve(BASE,overlay(name,['memory.kind=ddr4']))
                generate_all(native,self.out)
                arch_check.check_flags(self.out/'configs/arch.mk',native)
                self.assertIn('-DVX_CFG_L2_ENABLE', (self.out/'configs/arch.mk').read_text())

    def test_targets(self):
        args = ['cpu.num_cores=16','cpu.clock_hz=500000000','cpu.l2_size=512kB',
                'cpu.l3_size=2MB','vortex.register_file_bytes=16384',
                'noc.link_bandwidth_bps=128000000000','memory.peak_bandwidth_Bps=16000000000',
                'memory.dram_size=0x80000000']
        cfg = resolve(BASE,args)
        self.assertEqual(cfg['soc']['clock_period_ns'],2)
        self.assertEqual(cfg['noc']['router_payload_bits'],256)
        self.assertEqual(cfg['vortex']['num_warps'],8)
        self.assertEqual(describe(cfg)['peak_bandwidth_Bps'],16*10**9)
        self.assertEqual(cfg,resolve(BASE,['cpu.num_cores=16','cpu.l2_size=512kB',
            'cpu.l3_size=2MB','soc.clock_hz=500000000','soc.clock_period_ns=2',
            'memory.ddr4.controller_div=2','memory.dram_size=0x80000000',
            'noc.router_payload_bits=256','vortex.num_warps=8']))
        generate_all(cfg,self.out)
        ports = (self.out/'rtl/include/soc_harts.svh').read_text()
        self.assertIn('imsic_axi4s_15_awready',ports)
        self.assertIn('io_riscv_rst_vec_15',ports)
        from build_litedram import board_args
        generate(cfg['memory']['ddr4'], self.out/'rtl/memory', **board_args(cfg))
        self.assertIn("64'h100000000",(self.out/'rtl/memory/ddr_params.svh').read_text())
        for conflict in ['soc.clock_hz=1000000000','noc.router_payload_bits=128',
                         'vortex.num_warps=3','memory.ddr4.controller_div=4']:
            with self.assertRaises(ValueError):
                resolve(BASE,args+[conflict])
        with self.assertRaises(ValueError):
            resolve(BASE,args+["vortex.num_threads=4","vortex.num_warps=4"])
        self.assertEqual(describe(resolve(BASE,["vortex.register_file_bytes=32768"]))["register_file_bytes_per_core"],32768)

    def test_fabrics(self):
        for options in [['noc.topology=crossbar','noc.rows=1','noc.cols=1','noc.routing=direct'],
                        ['noc.topology=torus','noc.cols=3','noc.routing=xy_dateline','noc.virtual_channels=4'],
                        ['noc.virtual_channels=3','noc.router_payload_bits=4096']]:
            cfg = resolve(BASE,options)
            generate_all(cfg,self.out)
            params = runpy.run_path(str(self.out/'cmodel/configs/soc_arch_params.py'))
            self.assertEqual(params.get('NOC_TOPOLOGY','mesh'),cfg['noc']['topology'])
            self.assertEqual(params['NOC_VCS'],cfg['noc']['virtual_channels'])
        for bad in ('noc.topology=torus','noc.topology=crossbar','noc.routing=direct',
                    'memory.kind=lpddr5','memory.peak_bandwidth_Bps=0','vortex.register_file_bytes=1'):
            with self.assertRaises(ValueError):
                resolve(BASE,[bad])

    def test_invalid(self):
        for key in ('cpu.rob_size=161','cpu.rob_szie=128','cpu.decode_width=4','vortex.xlen=32',
                    'vortex.num_clusters=true','vortex.num_threads=3','vortex.l2_enable=1',
                    'noc.router_fifo_depth=0','noc.link_flits_per_cycle=2','noc.virtual_channels=5',
                    'memory.ddr4.controller_div=2','memory.ddr4.auto_precharge=1',
                    'memory.ddr4.read_depth=1','soc.clock_hz=500000000','mmio.uart_size=32'):
            with self.subTest(key=key), self.assertRaises(ValueError):
                resolve(BASE,[key])
        with self.assertRaises(ValueError):
            resolve(BASE,['noc.virtual_channels=4','noc.combine_rcva=true'])
        with self.assertRaises(ValueError):
            resolve(BASE,['cpu.rob_size=192','cpu.rob_size=160'])
        d = self.out/'duplicate.yaml'
        d.write_text('cpu: 1\ncpu: 2\n')
        with self.assertRaises(ValueError):
            load_config(d)

    def test_stale(self):
        cfg = resolve(BASE)
        prepare(cfg,self.out)
        override = 'vortex.num_cores=' + ('1' if cfg['vortex']['num_cores'] != 1 else '2')
        with self.assertRaises(ValueError):
            prepare(resolve(BASE,[override]), self.out)
        f = self.out/'configs/arch.mk'
        f.write_text(f.read_text().replace('NUM_CORES=', 'NUM_CORES=9'))
        with self.assertRaises(ValueError):
            arch_check.generated(self.out)
        with self.assertRaises(ValueError):
            arch_check.check_flags(f,cfg)

    def test_phase2_effective(self):
        ini = ROOT/'results/phase2/fast/03_hetero_concurrent_m5out/config.ini'
        cfg = load_config(ROOT/'results/phase2/soc_arch.yaml')
        if ini.exists() and cfg == resolve(BASE):
            arch_check.effective(ROOT,cfg,ini)
            cfg['cpu']['rob_size'] += 8
            with self.assertRaisesRegex(ValueError, 'numROBEntries'):
                arch_check.effective(ROOT,cfg,ini)
        else:
            self.skipTest('Regression requires the Phase 2 base point and capture')


if __name__ == '__main__':
    unittest.main(verbosity=2)
