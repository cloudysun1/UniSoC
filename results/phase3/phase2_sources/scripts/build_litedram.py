"""Generate a standalone synthesizable LiteDRAM AXI to DFI controller."""
import argparse
import hashlib
import json
from pathlib import Path

from migen import Module, Signal, Cat, Mux, Replicate
from migen.genlib.fifo import SyncFIFO
from migen.fhdl import verilog
from litedram.core.controller import LiteDRAMController, ControllerSettings
from litedram.core.crossbar import LiteDRAMCrossbar
from litedram.frontend.axi import LiteDRAMAXIPort, LiteDRAMAXI2Native
from litedram.common import LiteDRAMNativePort
from litedram.modules import MT40A512M8
from litedram.phy.model import get_sdram_phy_settings
from litedram.core.multiplexer import get_read_to_write_cycles
from gen_soc_config import load_config, write_changed

ROOT = Path(__file__).resolve().parents[1]


def configuration():
    cfg = load_config(ROOT/'configs/soc_arch.yaml')
    mem = cfg['memory']
    if (cfg['soc']['clock_hz'], mem['dram_base'], mem['dram_size']) != (10**9, 0x80000000, 1<<29):
        raise ValueError("DDR4 bridge requires 1 GHz, 512 MiB at 0x80000000")
    return mem['ddr4']


def parameters(cfg):
    depths = ('cmd_depth', 'read_depth', 'write_depth', 'read_time', 'write_time', 'max_outstanding')
    keys = set(depths) | {'bank_alignment', 'controller_div', 'auto_precharge'}
    if set(cfg) != keys:
        raise ValueError(f"Unknown or missing DDR4 parameters: {set(cfg) ^ keys}")
    div = cfg['controller_div']
    if type(div) is not int or div not in (4, 5) or type(cfg['auto_precharge']) is not bool:
        raise ValueError("Use clock divider 4/5 and a boolean precharge policy")
    for name in depths:
        if type(cfg[name]) != int or not 2 <= cfg[name] <= 256:
            raise ValueError(name)
    if type(cfg['bank_alignment']) is not int or cfg['bank_alignment'] not in (8192, 16384, 32768, 65536):
        raise ValueError("Unsupported bank alignment")
    hz = 10**9 // div
    module = MT40A512M8(hz, '1:4')
    phy = get_sdram_phy_settings('DDR4', 64, hz)
    t = module.timing_settings
    # A single x64 rank. Round the long same-group CAS gap up to whole
    # controller cycles, even when operating below the chip speed grade.
    t.tCCD = max(t.tCCD, 2)
    meta = dict(cfg, freq=hz, cl=phy.cl, cwl=phy.cwl, rdlat=phy.read_latency,
                wrlat=phy.write_latency, rtw=get_read_to_write_cycles(phy),
                **{k:v for k,v in vars(t).items() if k.startswith('t')})
    return module, phy, meta


def generate(cfg, out):
    module, phy, meta = parameters(cfg)
    settings = ControllerSettings(cmd_buffer_depth=cfg['cmd_depth'],
        read_time=cfg['read_time'], write_time=cfg['write_time'],
        bank_byte_alignment=cfg['bank_alignment'], with_auto_precharge=cfg['auto_precharge'])
    m = Module()
    m.submodules.ctrl = ctrl = LiteDRAMController(phy, module.geom_settings,
        module.timing_settings, meta['freq'], settings)
    m.submodules.crossbar = bus = LiteDRAMCrossbar(ctrl.interface)
    p = bus.get_port()
    # Each AXI beat uses one BL8 transfer on x64. Track the selected
    # half-line until the native data handshake, including zero strobes.
    n = LiteDRAMNativePort('both', p.address_width+1, 256)
    axi = LiteDRAMAXIPort(data_width=256, address_width=64, id_width=20)
    m.submodules.frontend = LiteDRAMAXI2Native(axi,n, cfg['write_depth'],
        cfg['read_depth'], base_address=0x80000000)
    m.submodules.wsel = w = SyncFIFO(1,cfg['write_depth']+1)
    m.submodules.rsel = r = SyncFIFO(1,cfg['read_depth']+1)
    issue = n.cmd.valid & n.cmd.ready
    m.comb += [
        p.cmd.valid.eq(n.cmd.valid), n.cmd.ready.eq(p.cmd.ready),
        p.cmd.we.eq(n.cmd.we), p.cmd.addr.eq(n.cmd.addr[1:]), p.cmd.last.eq(n.cmd.last),
        w.din.eq(n.cmd.addr[0]), w.we.eq(issue & n.cmd.we), w.re.eq(p.wdata.ready),
        r.din.eq(n.cmd.addr[0]), r.we.eq(issue & ~n.cmd.we), r.re.eq(p.rdata.valid),
        p.wdata.valid.eq(n.wdata.valid), n.wdata.ready.eq(p.wdata.ready),
        p.wdata.data.eq(Replicate(n.wdata.data,2)),
        p.wdata.we.eq(Mux(w.dout,Cat(Replicate(0,32),n.wdata.we),n.wdata.we)),
        n.rdata.valid.eq(p.rdata.valid), p.rdata.ready.eq(n.rdata.ready),
        n.rdata.data.eq(Mux(r.dout,p.rdata.data[256:],p.rdata.data[:256]))]
    ios = set()
    def expose(name, sig):
        sig.name_override = name
        ios.add(sig)
    for name, fields in dict(ar='valid ready addr burst size len id',aw='valid ready addr burst size len id',
            w='valid ready data strb last',b='valid ready resp id',r='valid ready data resp last id').items():
        for field in fields.split():
            expose(name+field, getattr(getattr(axi,name),field))
    for key in 'address bank cas_n ras_n we_n cs_n cke odt reset_n wrdata wrdata_en wrdata_mask rddata_en rddata'.split():
        group = Cat(*(getattr(p,key) for p in ctrl.dfi.phases))
        wire = Signal(len(group))
        m.comb += group.eq(wire) if key=='rddata' else wire.eq(group)
        expose('dfi_'+key,wire)
    out.mkdir(exist_ok=True,parents=True)
    v = verilog.convert(m,ios=ios,name='LiteDDR4')
    write_changed(out/'LiteDDR4.v',v.main_source)
    write_changed(out/'config.json', json.dumps(meta,indent=2,sort_keys=True)+'\n')
    signature = hashlib.sha256((out/'config.json').read_bytes()).hexdigest()
    write_changed(out/'controller.hh', '#pragma once\nnamespace cfg {\n'+
        ''.join(f'constexpr unsigned {k} = {int(v)};\n' for k,v in meta.items())
        + f'constexpr const char *digest = "{signature}";\n}}\n')
    keys = ('controller_div','rdlat','wrlat','max_outstanding','bank_alignment')
    write_changed(out/'ddr_params.svh',''.join(f"`define MEM_{k.upper()} {meta[k]}\n" for k in keys))
    return meta


if __name__=='__main__':
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--out',type=Path,default=ROOT/'rtl/memory')
    args=ap.parse_args()
    print(generate(configuration(),args.out))
