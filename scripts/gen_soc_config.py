#!/usr/bin/env python3
"""Generate aligned SystemVerilog, C++, Python, and bare-metal C headers from configs/soc_arch.yaml."""

import argparse
import json
from arch_schema import digest, validate, vortex_flags
from arch_space import EXTRA, describe, translate
from arch_xs import DEFAULT_CPU, scala
from pathlib import Path

try:
    import yaml
except ImportError:
    yaml = None


def parse_simple_yaml(text: str) -> dict:
    """Minimal fallback parser for flat/nested key-value YAML if PyYAML is not yet installed."""
    root = {}
    stack = [(-1, root)]
    for raw in text.splitlines():
        line = raw.split("#", 1)[0].rstrip()
        if not line.strip():
            continue
        indent = len(line) - len(line.lstrip(" "))
        while stack and indent <= stack[-1][0]:
            stack.pop()
        curr = stack[-1][1]
        key, _, val = line.strip().partition(":")
        key = key.strip()
        val = val.strip()
        if key in curr:
            raise ValueError(f"Duplicate YAML key {key}")
        if val.startswith("{") and val.endswith("}"):
            d = {}
            for item in val[1:-1].split(","):
                k, _, v = item.partition(":")
                if k.strip() in d:
                    raise ValueError(f"Duplicate YAML key {k}")
                d[k.strip()] = parse_scalar(v.strip())
            curr[key] = d
        elif val == "":
            d = {}
            curr[key] = d
            stack.append((indent, d))
        else:
            curr[key] = parse_scalar(val)
    return root


def parse_scalar(v: str):
    if (v.startswith('"') and v.endswith('"')) or (v.startswith("'") and v.endswith("'")):
        return v[1:-1]
    if v.lower() in ("true", "false"):
        return v.lower() == "true"
    try:
        return int(v, 0)
    except ValueError:
        return v


def load_config(path: Path) -> dict:
    text = path.read_text()
    if yaml is not None:
        class UniqueLoader(yaml.SafeLoader):
            def construct_mapping(self, node, deep=False):
                result = super().construct_mapping(node, deep)
                if len(result) != len(node.value):
                    raise ValueError(f"Duplicate YAML key near {node.start_mark}")
                return result
        return yaml.load(text, Loader=UniqueLoader)
    return parse_simple_yaml(text)


def hex64(val: int) -> str:
    return f"0x{val:016X}"


def sv_hex64(val: int) -> str:
    return f"64'h{val:016X}"


def combined_rcva(noc):
    setting = noc['combine_rcva']
    if setting == 'auto':
        return noc['virtual_channels'] == 2
    if not isinstance(setting, bool) or (setting and noc['virtual_channels'] > 2):
        raise ValueError("Multiple VCs per VN require separate RC and VA for FIFO ordering")
    return setting


def validate_noc(noc):
    for key in ("cols", "rows", "router_fifo_depth", "router_payload_bits", "virtual_channels"):
        if type(noc[key]) is not int:
            raise ValueError(f"{key} must be an integer")
    combined_rcva(noc)
    if noc['router_payload_bits'] not in (64,128,256,396,512,1024,2048,4096):
        raise ValueError("Unsupported router payload width")
    cols, rows = noc["cols"], noc["rows"]
    if noc["topology"] == "crossbar":
        if (cols,rows) != (1,1) or noc["routing"] != "direct" or noc["virtual_channels"] != 2:
            raise ValueError("Crossbar needs 1x1 direct routing with the two terminal VNs")
    elif noc["topology"] == "torus":
        if sorted([cols, rows]) not in ([2,3],[2,4]) or noc["routing"] != "xy_dateline" or noc["virtual_channels"] != 4:
            raise ValueError("Unidirectional torus needs 2x3/2x4 or transpose, xy_dateline and 4 VCs")
    elif noc["topology"] == "line":
        if rows != 1 or cols not in range(4,9):
            raise ValueError("A line needs 4 to 8 columns and one row")
    elif noc["topology"] == "mesh":
        if cols not in range(2,5) or rows not in range(2,5) or min(cols, rows) != 2:
            raise ValueError("Supported meshes are 2xN and Nx2, N=2..4")
    else:
        raise ValueError("Use mesh, torus, crossbar or line")
    fixed = dict(virtual_networks=2,
                 flit_data_bits=256, flit_data_bytes=32, router_pipe_latency=2,
                 terminal_payload_bits=396, link_flits_per_cycle=1)
    for k, value in fixed.items():
        if noc[k] != value:
            raise ValueError(f"Constellation/PopNet SoC currently requires {k}={value}")
    for i, name in enumerate(("xs_cpu", "vortex_gpu", "periph_hub", "dram_ctrl")):
        n = noc["nodes"][name]
        if (n["id"], n["x"], n["y"]) != (i, i % 2, i // 2):
            raise ValueError(f"Unsupported terminal placement for {name}")
    if noc["topology"] in ("mesh","line") and noc["routing"] not in ("xy_dor", "yx_dor"):
        raise ValueError("Use xy_dor or yx_dor")
    if noc["virtual_channels"] not in (2, 3, 4, 6, 8) or noc["router_fifo_depth"] < 1:
        raise ValueError("Use 2/3/4/6/8 VCs and positive per-VC depth")


def write_changed(path: Path, content: str):
    path.parent.mkdir(parents=True, exist_ok=True)
    if not path.is_file() or path.read_text() != content:
        path.write_text(content)


def hart_ports(count):
    ports = []
    for i in range(count):
        if i:
            ports.extend([f"nmi_{i}_0('0)", f"nmi_{i}_1('0)",
                          f"io_riscv_wfi_{i}()", f"io_riscv_critical_error_{i}()",
                          f"io_riscv_rst_vec_{i}(CPU_RST_VEC[47:0])"])
            trace = f'io_traceCoreInterface_{i}_'
            ports.extend(trace+f"fromEncoder_{key}('0)" for key in ('enable','stall'))
            ports.extend(trace+f'toEncoder_{key}()' for key in
                         'cause tval priv mstatus valid iaddr itype iretire ilastsize'.split())
        # Top.scala uses a vector of IMSIC interfaces only for multi-hart systems.
        for fields, tie in [
            ('awready wready bvalid bid bresp arready rvalid rid rdata rresp rlast', ''),
            ('awvalid awid awaddr awlen awsize awburst awlock awcache awprot awqos '
             'wvalid wdata wstrb wlast bready arvalid arid araddr arlen arsize arburst '
             'arlock arcache arprot arqos rready', "'0")]:
            ports.extend(f'imsic_axi4s_{i}_{key}({tie})' for key in fields.split())
    return ',\n'.join('    .'+p for p in ports)+'\n'


def generate_all(cfg: dict, root: Path) -> None:
    validate(cfg)
    validate_noc(cfg["noc"])
    noc = cfg["noc"]
    nodes = noc["nodes"]
    mem = cfg["memory"]
    reg = mem["regions"]
    mmio = cfg["mmio"]
    cpu = cfg["cpu"]
    vx = cfg["vortex"]

    # 1. rtl/include/soc_arch_pkg.sv
    sv_path = root / "rtl/include/soc_arch_pkg.sv"
    sv_content = f"""// AUTO-GENERATED by scripts/gen_soc_config.py from configs/soc_arch.yaml. DO NOT EDIT MANUALLY.
package soc_arch_pkg;
  localparam longint unsigned SOC_CLOCK_HZ         = {cfg['soc']['clock_hz']};
  localparam int unsigned     NOC_ROWS             = {noc['rows']};
  localparam int unsigned     NOC_COLS             = {noc['cols']};
  localparam int unsigned     NOC_FLIT_DATA_BITS   = {noc['flit_data_bits']};
  localparam int unsigned     NOC_FLIT_DATA_BYTES  = {noc['flit_data_bytes']};
  localparam int unsigned     NOC_FIFO_DEPTH       = {noc['router_fifo_depth']};
  localparam int unsigned     NOC_PIPE_LATENCY     = {noc['router_pipe_latency']};

  // Node coordinates (X = col, Y = row)
  localparam logic [1:0] NODE_XS_CPU_X     = 2'd{nodes['xs_cpu']['x']};
  localparam logic [1:0] NODE_XS_CPU_Y     = 2'd{nodes['xs_cpu']['y']};
  localparam logic [1:0] NODE_VORTEX_X     = 2'd{nodes['vortex_gpu']['x']};
  localparam logic [1:0] NODE_VORTEX_Y     = 2'd{nodes['vortex_gpu']['y']};
  localparam logic [1:0] NODE_PERIPH_X     = 2'd{nodes['periph_hub']['x']};
  localparam logic [1:0] NODE_PERIPH_Y     = 2'd{nodes['periph_hub']['y']};
  localparam logic [1:0] NODE_DRAM_X       = 2'd{nodes['dram_ctrl']['x']};
  localparam logic [1:0] NODE_DRAM_Y       = 2'd{nodes['dram_ctrl']['y']};

  // Physical address map
  localparam logic [63:0] DRAM_BASE        = {sv_hex64(mem['dram_base'])};
  localparam logic [63:0] DRAM_SIZE        = {sv_hex64(mem['dram_size'])};
  localparam logic [63:0] DRAM_END         = {sv_hex64(mem['dram_base'] + mem['dram_size'])};
  localparam int unsigned DRAM_LATENCY     = {mem['dram_latency_cycles']};

  localparam logic [63:0] UART_BASE        = {sv_hex64(mmio['uart_base'])};
  localparam logic [63:0] UART_SIZE        = {sv_hex64(mmio['uart_size'])};
  localparam logic [63:0] UART_END         = {sv_hex64(mmio['uart_base'] + mmio['uart_size'])};
  localparam logic [11:0] SIM_EXIT_OFF     = 12'h{mmio['sim_exit_off']:03X};
  localparam logic [11:0] SOC_CYCLE_OFF    = 12'h{mmio['soc_cycle_off']:03X};

  localparam logic [63:0] NOC_PERF_BASE    = {sv_hex64(mmio['noc_perf_base'])};
  localparam logic [63:0] NOC_PERF_SIZE    = {sv_hex64(mmio['noc_perf_size'])};
  localparam logic [63:0] NOC_PERF_END     = {sv_hex64(mmio['noc_perf_base'] + mmio['noc_perf_size'])};

  localparam logic [63:0] VORTEX_MMIO_BASE = {sv_hex64(mmio['vortex_base'])};
  localparam logic [63:0] VORTEX_MMIO_SIZE = {sv_hex64(mmio['vortex_size'])};
  localparam logic [63:0] VORTEX_MMIO_END  = {sv_hex64(mmio['vortex_base'] + mmio['vortex_size'])};

  localparam logic [63:0] CPU_RST_VEC      = {sv_hex64(cpu['rst_vec'])};
  localparam int unsigned VX_AXI_DATA_W    = {vx['axi_data_width']};
  localparam int unsigned VX_AXI_ADDR_W    = {vx['axi_addr_width']};
endpackage
"""
    if cpu["num_cores"] > 1:
        sv_content = "`define SOC_MULTI_HART\n" + sv_content
    write_changed(sv_path, sv_content)

    # 2. cmodel/include/soc_arch_config.hh
    hh_path = root / "cmodel/include/soc_arch_config.hh"
    hh_content = f"""// AUTO-GENERATED by scripts/gen_soc_config.py from configs/soc_arch.yaml. DO NOT EDIT MANUALLY.
#ifndef SOC_ARCH_CONFIG_HH
#define SOC_ARCH_CONFIG_HH

#include <cstdint>

namespace soc_arch {{

constexpr uint64_t SOC_CLOCK_HZ        = {cfg['soc']['clock_hz']}ULL;
constexpr uint32_t NOC_ROWS            = {noc['rows']};
constexpr uint32_t NOC_COLS            = {noc['cols']};
constexpr uint32_t NOC_FLIT_DATA_BYTES = {noc['flit_data_bytes']};
constexpr uint32_t NOC_FIFO_DEPTH      = {noc['router_fifo_depth']};
constexpr uint32_t NOC_PIPE_LATENCY    = {noc['router_pipe_latency']};

constexpr uint32_t NODE_XS_CPU_X       = {nodes['xs_cpu']['x']};
constexpr uint32_t NODE_XS_CPU_Y       = {nodes['xs_cpu']['y']};
constexpr uint32_t NODE_VORTEX_X       = {nodes['vortex_gpu']['x']};
constexpr uint32_t NODE_VORTEX_Y       = {nodes['vortex_gpu']['y']};
constexpr uint32_t NODE_PERIPH_X       = {nodes['periph_hub']['x']};
constexpr uint32_t NODE_PERIPH_Y       = {nodes['periph_hub']['y']};
constexpr uint32_t NODE_DRAM_X         = {nodes['dram_ctrl']['x']};
constexpr uint32_t NODE_DRAM_Y         = {nodes['dram_ctrl']['y']};

constexpr uint64_t DRAM_BASE           = {hex64(mem['dram_base'])}ULL;
constexpr uint64_t DRAM_SIZE           = {hex64(mem['dram_size'])}ULL;
constexpr uint32_t DRAM_LATENCY_CYCLES = {mem['dram_latency_cycles']};

constexpr uint64_t UART_BASE           = {hex64(mmio['uart_base'])}ULL;
constexpr uint64_t UART_SIZE           = {hex64(mmio['uart_size'])}ULL;
constexpr uint64_t SIM_EXIT_OFF        = {hex64(mmio['sim_exit_off'])}ULL;
constexpr uint64_t SOC_CYCLE_OFF       = {hex64(mmio['soc_cycle_off'])}ULL;

constexpr uint64_t NOC_PERF_BASE       = {hex64(mmio['noc_perf_base'])}ULL;
constexpr uint64_t NOC_PERF_SIZE       = {hex64(mmio['noc_perf_size'])}ULL;

constexpr uint64_t VORTEX_MMIO_BASE    = {hex64(mmio['vortex_base'])}ULL;
constexpr uint64_t VORTEX_MMIO_SIZE    = {hex64(mmio['vortex_size'])}ULL;

constexpr uint32_t VX_NUM_CLUSTERS     = {vx['num_clusters']};
constexpr uint32_t VX_NUM_CORES        = {vx['num_cores']};
constexpr uint32_t VX_NUM_WARPS        = {vx['num_warps']};
constexpr uint32_t VX_NUM_THREADS      = {vx['num_threads']};
constexpr uint32_t VX_MEM_BLOCK_SIZE   = {vx['mem_block_size']};

}} // namespace soc_arch

#endif // SOC_ARCH_CONFIG_HH
"""
    write_changed(hh_path, hh_content)

    # 3. cmodel/configs/soc_arch_params.py
    py_path = root / "cmodel/configs/soc_arch_params.py"
    py_content = f"""# AUTO-GENERATED by scripts/gen_soc_config.py from configs/soc_arch.yaml. DO NOT EDIT MANUALLY.
SOC_CLOCK_HZ = {cfg['soc']['clock_hz']}
SOC_CLOCK_PERIOD_NS = {cfg['soc']['clock_period_ns']}

NOC_ROUTER_BITS = {noc['router_payload_bits']}
NOC_COMBINE_RCVA = {combined_rcva(noc)}
NOC_VCS = {noc['virtual_channels']}
NOC_Y_FIRST = {noc['routing'] == 'yx_dor'}
NOC_ROWS = {noc['rows']}
NOC_COLS = {noc['cols']}
NOC_FLIT_DATA_BYTES = {noc['flit_data_bytes']}
NOC_FIFO_DEPTH = {noc['router_fifo_depth']}
NOC_PIPE_LATENCY = {noc['router_pipe_latency']}

DRAM_BASE = {hex64(mem['dram_base'])}
DRAM_SIZE = {hex64(mem['dram_size'])}
DRAM_LATENCY_CYCLES = {mem['dram_latency_cycles']}
DRAM_BANDWIDTH_GBPS = {mem['dram_bandwidth_gbps']}

UART_BASE = {hex64(mmio['uart_base'])}
UART_SIZE = {hex64(mmio['uart_size'])}
NOC_PERF_BASE = {hex64(mmio['noc_perf_base'])}
NOC_PERF_SIZE = {hex64(mmio['noc_perf_size'])}
VORTEX_MMIO_BASE = {hex64(mmio['vortex_base'])}
VORTEX_MMIO_SIZE = {hex64(mmio['vortex_size'])}

CPU_CONFIG = {repr(cpu)}
VORTEX_CONFIG = {repr(vx)}
MEMORY_REGIONS = {repr(reg)}
"""
    if noc['topology'] in ('torus','crossbar'):
        py_content += f"NOC_TOPOLOGY = {noc['topology']!r}\n"
    write_changed(py_path, py_content)

    # 4. sw/include/soc_mmap.h
    sw_path = root / "sw/include/soc_mmap.h"
    sw_content = f"""// AUTO-GENERATED by scripts/gen_soc_config.py from configs/soc_arch.yaml. DO NOT EDIT MANUALLY.
#ifndef SOC_MMAP_H
#define SOC_MMAP_H

#define SOC_VX_THREADS          {vx['num_threads']}U
#define SOC_CLOCK_HZ            {cfg['soc']['clock_hz']}ULL

#define SOC_DRAM_BASE           {hex64(mem['dram_base'])}ULL
#define SOC_DRAM_SIZE           {hex64(mem['dram_size'])}ULL
#define SOC_CPU_FW_BASE         {hex64(reg['cpu_fw_base'])}ULL
#define SOC_CPU_STACK_TOP       {hex64(reg['cpu_stack_top'])}ULL
#define SOC_GPU_KERNEL_BASE     {hex64(reg['gpu_kernel_base'])}ULL
#define SOC_SHARED_ARG_BASE     {hex64(reg['shared_arg_base'])}ULL
#define SOC_SHARED_BUF_BASE     {hex64(reg['shared_buf_base'])}ULL
#define SOC_FLUSH_SCRATCH_BASE  {hex64(reg['flush_scratch_base'])}ULL
#define SOC_FLUSH_SCRATCH_SIZE  {hex64(reg['flush_scratch_size'])}ULL

#define SOC_UART_BASE           {hex64(mmio['uart_base'])}ULL
#define SOC_UART_RX_OFF         0x000ULL
#define SOC_UART_TX_OFF         0x004ULL
#define SOC_UART_STAT_OFF       0x008ULL
#define SOC_SIM_EXIT_OFF        {hex64(mmio['sim_exit_off'])}ULL
#define SOC_CYCLE_COUNT_OFF     {hex64(mmio['soc_cycle_off'])}ULL

#define SOC_NOC_PERF_BASE       {hex64(mmio['noc_perf_base'])}ULL
#define SOC_NOC_ROUTER_STRIDE   0x020ULL
#define SOC_NOC_VN_REQ_OFF      0x000ULL
#define SOC_NOC_VN_RSP_OFF      0x008ULL
#define SOC_NOC_STALL_OFF       0x010ULL
#define SOC_NOC_INJECT_OFF      0x018ULL
#define SOC_NOC_MEM_RD_OFF      0x100ULL
#define SOC_NOC_MEM_WR_OFF      0x108ULL

#define SOC_VORTEX_BASE         {hex64(mmio['vortex_base'])}ULL
#define VX_MMIO_CTRL            0x0000ULL
#define VX_MMIO_STATUS          0x0008ULL
#define VX_MMIO_GPU_CYCLES      0x0010ULL
#define VX_MMIO_IRQ_EN          0x0018ULL
#define VX_MMIO_DCR_BASE        0x1000ULL

#define VX_CTRL_START           (1ULL << 0)
#define VX_CTRL_RESET           (1ULL << 1)
#define VX_STATUS_BUSY          (1ULL << 0)
#define VX_STATUS_DONE          (1ULL << 1)
#define VX_STATUS_LAUNCHED      (1ULL << 2)

#define VX_DCR_BASE_CACHE_FLUSH   0x{vx['dcr_cache_flush']:03X}U
#define VX_DCR_KMU_STARTUP_ADDR0  0x{vx['dcr_startup_addr0']:03X}U
#define VX_DCR_KMU_STARTUP_ADDR1  0x{vx['dcr_startup_addr1']:03X}U
#define VX_DCR_KMU_KERNEL_ENTRY0  0x{vx['dcr_kernel_entry0']:03X}U
#define VX_DCR_KMU_KERNEL_ENTRY1  0x{vx['dcr_kernel_entry1']:03X}U
#define VX_DCR_KMU_STARTUP_ARG0   0x{vx['dcr_startup_arg0']:03X}U
#define VX_DCR_KMU_STARTUP_ARG1   0x{vx['dcr_startup_arg1']:03X}U
#define VX_DCR_KMU_BLOCK_DIM_X    0x{vx['dcr_block_dim_x']:03X}U
#define VX_DCR_KMU_BLOCK_DIM_Y    0x{vx['dcr_block_dim_y']:03X}U
#define VX_DCR_KMU_BLOCK_DIM_Z    0x{vx['dcr_block_dim_z']:03X}U
#define VX_DCR_KMU_GRID_DIM_X     0x{vx['dcr_grid_dim_x']:03X}U
#define VX_DCR_KMU_GRID_DIM_Y     0x{vx['dcr_grid_dim_y']:03X}U
#define VX_DCR_KMU_GRID_DIM_Z     0x{vx['dcr_grid_dim_z']:03X}U
#define VX_DCR_KMU_LMEM_SIZE      0x{vx['dcr_lmem_size']:03X}U
#define VX_DCR_KMU_BLOCK_SIZE     0x{vx['dcr_block_size']:03X}U
#define VX_DCR_KMU_WARP_STEP_X    0x{vx['dcr_warp_step_x']:03X}U
#define VX_DCR_KMU_WARP_STEP_Y    0x{vx['dcr_warp_step_y']:03X}U
#define VX_DCR_KMU_WARP_STEP_Z    0x{vx['dcr_warp_step_z']:03X}U
#define VX_DCR_KMU_CLUSTER_DIM_X  0x{vx['dcr_cluster_dim_x']:03X}U
#define VX_DCR_KMU_CLUSTER_DIM_Y  0x{vx['dcr_cluster_dim_y']:03X}U
#define VX_DCR_KMU_CLUSTER_DIM_Z  0x{vx['dcr_cluster_dim_z']:03X}U

#endif // SOC_MMAP_H
"""
    if cpu['num_cores'] > 1:
        sw_content = f"#define SOC_CPU_CORES {cpu['num_cores']}\n" + sw_content
        write_changed(root/'rtl/include/soc_harts.svh', hart_ports(cpu['num_cores']))
    write_changed(sw_path, sw_content)
    write_changed(root/'out/xs/SocPointConfig.scala', scala(cpu))
    write_changed(root/'configs/arch.mk', f"""# Generated, consumed by both Verilator and SimX
override SOC_VX_FLAGS := {vortex_flags(vx)}
override SOC_CPU_ID := {digest(cpu)}
override SOC_DEFAULT_XS := {int(digest(cpu)==DEFAULT_CPU)}
""")
    write_changed(root/'configs/resolved.json', json.dumps(cfg, indent=2) + '\n')
    write_changed(root/'configs/arch.json', json.dumps(dict(
        id=digest(cfg), component_ids={k:digest(v) for k,v in cfg.items()},
        combine_rcva=combined_rcva(noc), vortex_flags=vortex_flags(vx),
        cpu_config='SocPointConfig', ddr4=mem['ddr4']), indent=2)+'\n')


ROOT = Path(__file__).resolve().parents[1]


def candidate(path, overrides=()):
    cfg = load_config(path)
    seen = set()
    for entry in overrides:
        name, sep, val = entry.partition('=')
        obj = cfg
        *parents, field = name.split('.')
        for k in parents:
            if not isinstance(obj,dict) or k not in obj:
                raise ValueError(f"Unknown parameter {name}")
            obj = obj[k]
        if (not sep or not isinstance(obj,dict) or
                (field not in obj and name not in EXTRA)
                or isinstance(obj.get(field),dict) or name in seen):
            raise ValueError(f"Invalid or duplicate override {entry}")
        seen.add(name)
        obj[field] = parse_scalar(val)
    return (cfg, *translate(cfg, seen, validate_noc))


def resolve(path, overrides=()):
    _, cfg, issues, _ = candidate(path,overrides)
    if issues:
        raise ValueError(' | '.join(issues))
    return cfg


def prepare(cfg, root):
    old = root/'configs/arch.json'
    if root != ROOT and old.is_file() and json.loads(old.read_text())['id'] != digest(cfg):
        raise ValueError('Design point changed. Choose a new output directory.')
    if (root/'plan.json').exists():
        raise ValueError('A plan directory cannot host build artifacts')
    generate_all(cfg, root)
    write_changed(root/'configs/design.json',json.dumps(describe(cfg),indent=2)+'\n')
    print('Generated', digest(cfg), root, flush=True)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('config', nargs='?', type=Path, default=ROOT/'configs/soc_arch.yaml')
    ap.add_argument('--out', type=Path, default=ROOT)
    ap.add_argument('--set', action='append', default=[], metavar='KEY=VALUE')
    args = ap.parse_args()
    cfg = resolve(args.config, args.set)
    root = args.out.resolve()
    if root == ROOT and (args.set or args.config.resolve() != ROOT/'configs/soc_arch.yaml'):
        ap.error('Use --out for a separate design point')
    prepare(cfg, root)


if __name__ == "__main__":
    main()
