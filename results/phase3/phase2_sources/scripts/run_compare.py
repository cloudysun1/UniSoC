#!/usr/bin/env python3
"""
Run unified bare-metal workloads on both XS-GEM5 CModel (gem5.opt) and
Verilator RTL (Vsoc_top), collect cycle/GPU/NoC/DRAM metrics, check PASS,
and save structured results + markdown comparison report.
"""

import argparse
import hashlib
import json
import os
import re
import shutil
import runpy
import subprocess
import sys
import time
from pathlib import Path
from gen_soc_config import load_config, validate_noc, combined_rcva

SOC_ROOT = Path("/data/sunhaotian/SoC")
GEM5_BIN = SOC_ROOT / "third_party/XS-GEM5/build/RISCV/gem5.opt"
GEM5_CFG = SOC_ROOT / "cmodel/configs/xs_vortex_soc.py"
RTL_BIN = SOC_ROOT / "rtl/sim/obj_dir/Vsoc_top"
SW_BUILD = SOC_ROOT / "sw/build"
RESULTS_DIR = SOC_ROOT / "results"
LOGS_DIR = RESULTS_DIR / "logs"

WORKLOADS = [
    {
        "name": "01_noc_mem_bench",
        "desc": "CPU-to-NoC MMIO & 96 MB 2MB-strided L3-miss DRAM latency/bandwidth benchmark",
        "cpu_bin": SW_BUILD / "01_noc_mem_bench.bin",
        "gpu_bin": None,
        "max_cycles": 1500000,
    },
    {
        "name": "02_vortex_vecadd",
        "desc": "Heterogeneous offload: XS CPU -> DRAM -> Vortex GPGPU VecAdd (N=1024) -> verify",
        "cpu_bin": SW_BUILD / "02_vortex_vecadd.bin",
        "gpu_bin": SW_BUILD / "vecadd_kernel.bin",
        "max_cycles": 2500000,
    },
    {
        "name": "03_hetero_concurrent",
        "desc": "Concurrent NoC/DRAM contention: Vortex SAXPY (logical node 1) + XS CPU stream (logical node 0)",
        "cpu_bin": SW_BUILD / "03_hetero_concurrent.bin",
        "gpu_bin": SW_BUILD / "saxpy_kernel.bin",
        "max_cycles": 4000000,
    },
]

METRIC_RE = re.compile(r"^\[METRIC\]\s+([A-Za-z0-9_]+)=([0-9]+)\s*$")


def parse_metrics(log_text: str) -> dict:
    metrics = {}
    for line in log_text.splitlines():
        m = METRIC_RE.match(line.strip())
        if m:
            metrics[m.group(1)] = int(m.group(2))
    return metrics


def parse_gem5_stats(stats_path: Path) -> dict:
    wanted = {
        "simTicks": "gem5_simTicks",
        "hostSeconds": "gem5_hostSeconds",
        "system.cpu.numCycles": "gem5_cpu_numCycles",
        "system.cpu.committedInsts": "gem5_cpu_committedInsts",
        "system.soc_noc.memReads": "gem5_noc_memReads",
        "system.soc_noc.memWrites": "gem5_noc_memWrites",
        "system.vortex_gpu.gpuActiveCycles": "gem5_vortex_gpuActiveCycles",
        "system.vortex_gpu.gpuLaunches": "gem5_vortex_gpuLaunches",
        "system.vortex_gpu.dmaReads": "gem5_vortex_dmaReads",
        "system.vortex_gpu.dmaWrites": "gem5_vortex_dmaWrites",
    }
    out = {}
    if not stats_path.exists():
        return out
    for line in stats_path.read_text().splitlines():
        parts = line.split()
        if len(parts) >= 2 and parts[0] in wanted:
            try:
                val = float(parts[1]) if "." in parts[1] else int(parts[1])
                out[wanted[parts[0]]] = val
            except ValueError:
                pass
    return out


def run_gem5(wl: dict, max_cycles_override: int | None) -> dict:
    name = wl["name"]
    m5out = LOGS_DIR / f"{name}_m5out"
    if m5out.exists():
        shutil.rmtree(m5out)
    m5out.mkdir(parents=True, exist_ok=True)

    max_cycles = max_cycles_override or wl["max_cycles"]
    cmd = [
        str(GEM5_BIN),
        "-d", str(m5out),
        str(GEM5_CFG),
        "--cpu-bin", str(wl["cpu_bin"]),
        "--max-cycles", str(max_cycles),
    ]
    if wl["gpu_bin"] is not None:
        cmd.extend(["--gpu-bin", str(wl["gpu_bin"])])

    t0 = time.time()
    proc = subprocess.run(cmd, capture_output=True, text=True)
    wall = time.time() - t0

    log_path = LOGS_DIR / f"{name}_gem5.log"
    combined = proc.stdout + ("\n--- STDERR ---\n" + proc.stderr if proc.stderr else "")
    log_path.write_text(combined)

    passed = (proc.returncode == 0) and (f"[PASS] {name}" in proc.stdout)
    metrics = parse_metrics(proc.stdout)
    passed = passed and metrics.get("errors") == 0
    metrics.update(parse_gem5_stats(m5out / "stats.txt"))
    return {
        "simulator": "gem5_cmodel",
        "workload": name,
        "returncode": proc.returncode,
        "passed": passed,
        "wall_seconds": round(wall, 3),
        "metrics": metrics,
        "log": str(log_path),
    }


def run_rtl(wl: dict, max_cycles_override: int | None) -> dict:
    name = wl["name"]
    stats_json = LOGS_DIR / f"{name}_rtl_stats.json"
    uart_log = LOGS_DIR / f"{name}_rtl_uart.log"
    max_cycles = max_cycles_override or wl["max_cycles"]

    cmd = [
        str(RTL_BIN),
        "--cpu-bin", str(wl["cpu_bin"]),
        "--max-cycles", str(max_cycles),
        "--uart-log", str(uart_log),
        "--stats-json", str(stats_json),
    ]
    if wl["gpu_bin"] is not None:
        cmd.extend(["--gpu-bin", str(wl["gpu_bin"])])

    stats_json.unlink(missing_ok=True)
    t0 = time.time()
    proc = subprocess.run(cmd, capture_output=True, text=True)
    wall = time.time() - t0

    log_path = LOGS_DIR / f"{name}_rtl.log"
    combined = proc.stdout + ("\n--- STDERR ---\n" + proc.stderr if proc.stderr else "")
    log_path.write_text(combined)

    passed = (proc.returncode == 0) and (f"[PASS] {name}" in proc.stdout)
    metrics = parse_metrics(proc.stdout)
    if stats_json.exists():
        try:
            rtl_stats = json.loads(stats_json.read_text())
            for k, v in rtl_stats.items():
                metrics[f"rtl_{k}"] = v
        except Exception:
            pass
    passed = (passed and metrics.get("errors") == 0 and metrics.get("rtl_exited", False)
              and metrics.get("rtl_exit_code") == 0)
    return {
        "simulator": "verilator_rtl",
        "workload": name,
        "returncode": proc.returncode,
        "passed": passed,
        "wall_seconds": round(wall, 3),
        "metrics": metrics,
        "log": str(log_path),
    }


def pct_diff(cval, rval) -> str:
    if cval is None or rval is None:
        return "N/A"
    if rval == 0:
        return "0.00%" if cval == 0 else "N/A"
    return f"{((cval - rval) / rval) * 100.0:+.2f}%"


def generate_report(summary: dict):
    noc = load_config(SOC_ROOT / 'configs/soc_arch.yaml')['noc']
    validate_noc(noc)
    network = (f"{noc['cols']}×{noc['rows']} {noc['topology']} {noc['routing']}, {noc['virtual_channels']} VCs, "
               f"{noc['router_fifo_depth']} slots/VC, {noc['router_payload_bits']}-bit payload, "
               f"combineRCVA={combined_rcva(noc)}")
    engine = "Verilated LiteDRAM" if os.environ.get("SOC_MEMORY") == "rtl" else "Ramulator 2 with LiteDRAM scheduling"
    lines = [
        "# XiangShan + Vortex with PopNet and Constellation",
        "",
        "## 1. Architecture Summary",
        "",
        "| Component | CModel (`XS-GEM5`) | RTL (`Verilator Vsoc_top`) |",
        "|---|---|---|",
        "| Host CPU | XiangShan Kunminghu V3 `DefaultConfig` (`setKmhV3Params()`, 8-wide, ROB=160, LQ=120, SQ=64, L1I=64kB 4w, L1D=64kB 4w, L2=2MB 8w 4-slice, L3=32MB 16w 4-slice) | `XSTop` (`CONFIG=DefaultConfig`, `RELEASE=1`, same cache hierarchy & `OpenLLC` 32MB 16w) |",
        "| L3 Exit Bridge | `system.membus` (`width=32B`, `frontend=0`, `forward=7`, `response=8`, `snoop_rsp=1`) | `XSTop` internal `OpenNCB` CHI→AXI4 bridge (`outstandingDepth=64`) |",
        "| GPGPU Accelerator | `VortexSimXDevice` wrapping `libvortex_soc_simx.so` (XLEN=64, 1 cluster, 2 cores, 4 warps, 4 threads, WB=0) | `Vortex_axi` inside `soc_vortex_complex` (same RV64IMAFD parameters, 256-bit AXI4) |",
        f"| System Interconnect | Embedded PopNet, {network} | Constellation, {network} |",
        f"| Shared Memory | {engine}, 512 MiB shared window | LiteDRAM DDR4 x64 with simulation PHY, 512 MiB shared window |",
        "| Periph & Telemetry Hub | `SocPeriphDevice` (`0x4060_0000`) + `SocPopNet` Perf (`0x5000_0000`) at logical node 2 | `soc_periph_hub` (`0x4060_0000` & `0x5000_0000`) at logical node 2 |",
        "",
        "## 2. Execution Verification",
        "",
        "| Workload | CModel Status | CModel Wall (s) | RTL Status | RTL Wall (s) |",
        "|---|---|---|---|---|",
    ]
    for wl in WORKLOADS:
        name = wl["name"]
        c = summary[name]["cmodel"]
        r = summary[name]["rtl"]
        cs = "PASS" if c["passed"] else f"FAIL (rc={c['returncode']})"
        rs = "PASS" if r["passed"] else f"FAIL (rc={r['returncode']})"
        lines.append(f"| `{name}` | {cs} | {c['wall_seconds']} | {rs} | {r['wall_seconds']} |")

    lines += [
        "",
        "## 3. Quantitative Cycle, NoC & DRAM Comparison",
        "",
    ]

    metric_groups = {
        "01_noc_mem_bench": [
            ("total_soc_cycles", "Total SoC Wall Cycles"),
            ("mmio_64reads_cycles", "64x NoC MMIO Read Cycles"),
            ("seq_32k_wr_cycles", "32 KB Sequential Write Cycles"),
            ("seq_32k_rd_cycles", "32 KB Sequential Read Cycles"),
            ("dram_528_chase_cycles", "528-Step 96 MB L3-Miss DRAM Pointer-Chase Cycles"),
            ("total_noc_req_flits", "Total NoC VN_REQ Flits"),
            ("total_noc_rsp_flits", "Total NoC VN_RSP Flits"),
            ("total_noc_stall_cycles", "Blocked injection terminal-cycles"),
            ("total_dram_rd_reqs", "DRAM Read Requests (logical node 3)"),
            ("total_dram_wr_reqs", "DRAM Write Requests (logical node 3)"),
        ],
        "02_vortex_vecadd": [
            ("total_soc_cycles", "Total SoC Wall Cycles"),
            ("gpu_cycles", "Vortex GPU Execution Cycles"),
            ("offload_wall_cycles", "CPU Offload Wall Cycles"),
            ("gpu_noc_req_flits", "Offload Window VN_REQ Flits"),
            ("gpu_noc_rsp_flits", "Offload Window VN_RSP Flits"),
            ("gpu_noc_stall_cycles", "Offload Window blocked injection terminal-cycles"),
            ("gpu_dram_rd_reqs", "Offload Window DRAM Reads"),
            ("gpu_dram_wr_reqs", "Offload Window DRAM Writes"),
        ],
        "03_hetero_concurrent": [
            ("solo_gpu_cycles", "Phase 1: Solo Vortex GPU Cycles"),
            ("concurrent_gpu_cycles", "Phase 2: Concurrent Vortex GPU Cycles"),
            ("cpu_stream_cycles", "Phase 2: Concurrent CPU 4096-Line Stream Cycles"),
            ("concurrent_total_cycles", "Phase 2: Concurrent Total Cycles"),
            ("solo_noc_req_flits", "Solo request terminal flits"),
            ("solo_noc_rsp_flits", "Solo response terminal flits"),
            ("solo_dram_rd_reqs", "Solo DRAM reads"),
            ("solo_dram_wr_reqs", "Solo DRAM writes"),
            ("solo_noc_stall_cycles", "Phase 1: Solo blocked injection terminal-cycles"),
            ("conc_noc_stall_cycles", "Phase 2: Concurrent blocked injection terminal-cycles"),
            ("conc_noc_req_flits", "Phase 2: Concurrent VN_REQ Flits"),
            ("conc_noc_rsp_flits", "Phase 2: Concurrent VN_RSP Flits"),
            ("conc_dram_rd_reqs", "Phase 2: Concurrent DRAM Reads"),
            ("conc_dram_wr_reqs", "Phase 2: Concurrent DRAM Writes"),
            ("total_soc_cycles", "Total SoC Wall Cycles"),
        ],
    }

    for wl in WORKLOADS:
        name = wl["name"]
        c_m = summary[name]["cmodel"]["metrics"]
        r_m = summary[name]["rtl"]["metrics"]
        lines.append(f"### `{name}` — {wl['desc']}")
        lines.append("")
        lines.append("| Metric Key | Description | CModel (`gem5.opt`) | RTL (`Vsoc_top`) | Rel. Diff (CModel vs RTL) |")
        lines.append("|---|---|---|---|---|")
        for key, desc in metric_groups[name]:
            cv = c_m.get(key)
            rv = r_m.get(key)
            lines.append(f"| `{key}` | {desc} | {cv if cv is not None else 'N/A'} | {rv if rv is not None else 'N/A'} | {pct_diff(cv, rv)} |")
        lines.append("")

        # Highlight concurrency slowdown for workload 3
        if name == "03_hetero_concurrent":
            for label, mdict in [("CModel", c_m), ("RTL", r_m)]:
                sg = mdict.get("solo_gpu_cycles")
                cg = mdict.get("concurrent_gpu_cycles")
                if sg and cg:
                    slow = ((cg - sg) / sg) * 100.0
                    lines.append(f"- **{label} Contention Slowdown** from solo GPU = `{sg}` cycles vs Concurrent GPU = `{cg}` cycles (`{slow:+.2f}%`).")
            lines.append("")

    lines += [
        "## 4. Architectural Attribution of CModel vs. RTL Differences",
        "",
        "1. **NoC, NI & Shared Memory Alignment**",
        "   - Flits count accepted terminal transfers. Stalls count cycles with valid asserted and ready low, summed across injection terminals. The standalone paired tests isolate network timing. Full-system differences include the AXI packetization, DRAM arbitration and cache evictions.",
        "2. **XiangShan Kunminghu V3 `DefaultConfig` Host Core & `OpenNCB` Bridge**",
        "   - Both CModel and RTL run full-scale Kunminghu V3 `DefaultConfig` (1 core, `64kB` L1I/L1D, `2MB` L2, `32MB` L3/OpenLLC). `system.membus` (`forward=7`, `response=8`, `snoop_rsp=1`) approximates the `OpenNCB` bridge. The chase measures the full memory path, including cache hits and contention.",
        "3. **Vortex GPGPU Execution (`SimX` vs `Vortex_axi` RTL)**",
        "   - Both execute the same kernel. The SimX bridge splits 64-byte requests into two 256-bit transfers with per-byte write masks, matching the Vortex AXI width adapter.",
        "",
    ]

    report_path = RESULTS_DIR / "comparison_report.md"
    report_path.write_text("\n".join(lines))
    print(f"[REPORT] Wrote {report_path}")


def save_baseline(summary, extra=(), paired=True):
    """Record the firmware, simulators and fabric used by a complete paired run."""
    if paired:
        generate_report(summary)
    shutil.copyfile(SOC_ROOT / "configs/soc_arch.yaml", RESULTS_DIR / "soc_arch.yaml")
    artifacts = [
        "configs/soc_arch.yaml", "rtl/constellation/SocFabric.scala",
        "rtl/constellation/Constellation.sv", "rtl/constellation/Constellation.json",
        "rtl/noc/soc_constellation.sv", "rtl/top/soc_top.sv", "sw/include/soc_runtime.h",
        "cmodel/popnet/adapter.cc", "cmodel/popnet/libpopnet_soc.so",
        "cmodel/popnet/embedded.patch", "cmodel/gem5_ext/soc_noc/soc_popnet.cc",
        "cmodel/gem5_ext/soc_noc/soc_popnet.hh", "cmodel/gem5_ext/soc_noc/popnet_api.hh",
        "cmodel/gem5_ext/soc_noc/SocPopNet.py", "cmodel/gem5_ext/cbo_flush.patch",
        "cmodel/configs/xs_vortex_soc.py", "cmodel/gem5_ext/vortex_simx/vortex_simx_device.hh",
        "third_party/XS-GEM5/src/mem/cache/xs_l2/L2CacheSlice.hh",
        "third_party/XS-GEM5/src/mem/cache/xs_l2/L2CacheWrapper.hh",
        "third_party/XS-GEM5/src/mem/coherent_xbar.cc", "third_party/XS-GEM5/src/mem/coherent_xbar.hh",
        "cmodel/gem5_ext/vortex_simx/libvortex_soc_simx.so",
        "cmodel/gem5_ext/vortex_simx/vortex_simx_device.cc",
        "cmodel/configs/soc_arch_params.py", "cmodel/configs/xs_cpu.py",
        "cmodel/gem5_ext/vortex_simx/soc_simx_bridge.cpp",
        "cmodel/gem5_ext/vortex_simx/soc_simx_bridge.h",
        "cmodel/gem5_ext/soc_noc/traffic.hh",
        "third_party/XS-GEM5/src/mem/cache/base.cc",
        "third_party/XS-GEM5/src/mem/cache/prefetch/xs_stream.cc",
        "third_party/XS-GEM5/src/arch/riscv/isa/decoder.isa",
        RTL_BIN, GEM5_BIN,
    ]
    for wl in WORKLOADS:
        artifacts.append(wl["cpu_bin"])
        if wl["gpu_bin"]:
            artifacts.append(wl["gpu_bin"])
    lines = []
    artifacts.extend([
        'rtl/memory/LiteDDR4.v', 'rtl/memory/config.json', 'rtl/memory/ddr4_sim.sv',
        'rtl/memory/ddr_params.svh', 'rtl/memory/soc_ddr4_sim.sv','rtl/memory/controller.hh',
        'scripts/build_litedram.py', 'cmodel/gem5_ext/soc_noc/ddr_api.hh',
        'cmodel/memory/fast.cc', 'cmodel/memory/rtl.cc', 'cmodel/memory/Makefile',
        'third_party/vortex/third_party/ramulator/libramulator.so',
    ])
    if paired:
        artifacts.append("out/memory/base/libddr_"+os.environ["SOC_MEMORY"]+".so")
    artifacts.extend(extra)
    for artifact in artifacts:
        path = SOC_ROOT / artifact
        digest = hashlib.sha256()
        with path.open("rb") as stream:
            for chunk in iter(lambda: stream.read(1 << 20), b""):
                digest.update(chunk)
        lines.append(f"{digest.hexdigest()}  {path.relative_to(SOC_ROOT)}\n")
    (RESULTS_DIR / "sha256.txt").write_text("".join(lines))


def check_network(cmodel, rtl):
    noc = load_config(SOC_ROOT / "configs/soc_arch.yaml")["noc"]
    validate_noc(noc)
    if cmodel:
        cfg = runpy.run_path(str(GEM5_CFG.with_name("soc_arch_params.py")))
        expected = dict(NOC_COLS=noc["cols"], NOC_ROWS=noc["rows"],
                        NOC_VCS=noc["virtual_channels"], NOC_Y_FIRST=noc["routing"]=="yx_dor",
                        NOC_ROUTER_BITS=noc["router_payload_bits"], NOC_COMBINE_RCVA=combined_rcva(noc),
                        NOC_FIFO_DEPTH=noc["router_fifo_depth"])
        if any(cfg.get(k)!=v for k,v in expected.items()):
            raise SystemExit("Stale PopNet configuration. Run make config.")
    if rtl:
        sv = SOC_ROOT / "rtl/constellation/Constellation.sv"
        manifest = sv.with_suffix(".json")
        if (not manifest.exists() or json.loads(manifest.read_text()) != noc or
                not RTL_BIN.exists() or not sv.exists() or RTL_BIN.stat().st_mtime < sv.stat().st_mtime):
            raise SystemExit("Missing or stale Constellation RTL. Run make rtl.")
    return noc


def check_memory(modes, rtl):
    from build_litedram import configuration, parameters
    src = SOC_ROOT / "rtl/memory"
    if modes==["legacy"] and not rtl:
        return
    if json.loads((src/"config.json").read_text()) != parameters(configuration())[2]:
        raise SystemExit("Stale DDR4 configuration. Run make memory and rebuild RTL if needed.")
    common = [src/"LiteDDR4.v", src/"ddr_params.svh", src/"ddr4_sim.sv"]
    checks = {}
    if rtl:
        checks[RTL_BIN] = common + [src/"soc_ddr4_sim.sv", SOC_ROOT/"rtl/top/soc_top.sv"]
    for mode in modes:
        lib = SOC_ROOT / f"out/memory/base/libddr_{mode}.so"
        checks[lib] = [src/"controller.hh", SOC_ROOT/f"cmodel/memory/{mode}.cc",
                       SOC_ROOT/"cmodel/gem5_ext/soc_noc/ddr_api.hh"]
        if mode=="rtl":
            checks[lib].extend(common)
    for binary, inputs in checks.items():
        if not binary.exists() or any(x.stat().st_mtime > binary.stat().st_mtime for x in inputs):
            raise SystemExit(f"Missing or stale {binary}. Rebuild with make memory or make rtl.")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--output", type=Path, default=SOC_ROOT / "out/paired")
    parser.add_argument("--memory", choices=["fast","rtl","legacy"], default=os.getenv("SOC_MEMORY","fast"))
    parser.add_argument("--workloads", nargs="*", default=None, help="Subset of workload names")
    parser.add_argument("--skip-gem5", action="store_true")
    parser.add_argument("--skip-rtl", action="store_true")
    parser.add_argument("--max-cycles", type=int, default=None)
    args = parser.parse_args()

    global LOGS_DIR, RESULTS_DIR
    RESULTS_DIR = args.output.resolve()
    LOGS_DIR = RESULTS_DIR / "logs"
    LOGS_DIR.mkdir(parents=True, exist_ok=True)
    selected = WORKLOADS
    if args.workloads:
        selected = [w for w in WORKLOADS if w["name"] in args.workloads]

    if args.skip_rtl and args.skip_gem5:
        parser.error("Select at least one simulator")
    if args.workloads and len(set(args.workloads)) != len(selected):
        parser.error("Unknown workload")
    if args.memory=="legacy" and not args.skip_rtl:
        parser.error("Legacy mode requires --skip-rtl. Current RTL uses DDR4.")
    os.environ["SOC_MEMORY"]=args.memory
    check_network(not args.skip_gem5, not args.skip_rtl)
    check_memory([] if args.skip_gem5 else [args.memory], not args.skip_rtl)
    summary = {}
    all_ok = True
    for wl in selected:
        name = wl["name"]
        summary[name] = {}
        if not args.skip_gem5:
            print(f"=== Running {name} on XS-GEM5 CModel ===")
            res_c = run_gem5(wl, args.max_cycles)
            summary[name]["cmodel"] = res_c
            print(f"  -> passed={res_c['passed']} rc={res_c['returncode']} wall={res_c['wall_seconds']}s metrics={res_c['metrics']}")
            if not res_c["passed"]:
                all_ok = False
        if not args.skip_rtl:
            print(f"=== Running {name} on Verilator RTL ===")
            res_r = run_rtl(wl, args.max_cycles)
            summary[name]["rtl"] = res_r
            print(f"  -> passed={res_r['passed']} rc={res_r['returncode']} wall={res_r['wall_seconds']}s metrics={res_r['metrics']}")
            if not res_r["passed"]:
                all_ok = False

    full = not args.skip_gem5 and not args.skip_rtl and len(selected)==len(WORKLOADS)
    summary_path = RESULTS_DIR / ("comparison_summary.json" if full else "partial_summary.json")
    summary_path.write_text(json.dumps(summary, indent=2))
    print(f"[SUMMARY] Wrote {summary_path}")

    if full:
        save_baseline(summary)

    sys.exit(0 if all_ok else 1)


if __name__ == "__main__":
    main()
