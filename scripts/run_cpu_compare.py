#!/usr/bin/env python3
"""
Run isolated CPU-only Kunminghu V3 (DefaultConfig) bare-metal benchmarks on both
XS-GEM5 CModel (gem5.opt) and Verilator RTL (Vcpu_only_top), collect metrics,
check PASS, and save structured results + markdown comparison report.
"""

import argparse
import json
import re
import shutil
import subprocess
import sys
import time
from pathlib import Path

SOC_ROOT = Path("/data/sunhaotian/SoC")
GEM5_BIN = SOC_ROOT / "third_party/XS-GEM5/build/RISCV/gem5.opt"
GEM5_CFG = SOC_ROOT / "cmodel/configs/xs_kmhv3_cpu_only.py"
RTL_BIN = SOC_ROOT / "rtl/sim_cpu/obj_dir/Vcpu_only_top"
SW_BUILD = SOC_ROOT / "sw/build"
RESULTS_DIR = SOC_ROOT / "results"
LOGS_DIR = RESULTS_DIR / "logs"

WORKLOADS = [
    {
        "name": "cpu_01_alu_branch",
        "desc": "Core integer ILP, dependent ALU/MUL latency, and DecoupledBPU branch control",
        "elf": SW_BUILD / "cpu_01_alu_branch.elf",
        "bin": SW_BUILD / "cpu_01_alu_branch.bin",
        "max_cycles": 2000000,
    },
    {
        "name": "cpu_02_fp_compute",
        "desc": "Double-precision FPU pipeline & L1D bandwidth (24x24 DGEMM)",
        "elf": SW_BUILD / "cpu_02_fp_compute.elf",
        "bin": SW_BUILD / "cpu_02_fp_compute.bin",
        "max_cycles": 2000000,
    },
    {
        "name": "cpu_03_cache_hierarchy",
        "desc": "Pseudo-random pointer-chase ladder (L1D hit -> L2 hit -> L3 hit -> DRAM miss)",
        "elf": SW_BUILD / "cpu_03_cache_hierarchy.elf",
        "bin": SW_BUILD / "cpu_03_cache_hierarchy.bin",
        "max_cycles": 2000000,
    },
    {
        "name": "cpu_04_stream_prefetch",
        "desc": "256KB x 3 streaming cold-init, copy, and triad (MSHR=16 + KmhV3 prefetchers)",
        "elf": SW_BUILD / "cpu_04_stream_prefetch.elf",
        "bin": SW_BUILD / "cpu_04_stream_prefetch.bin",
        "max_cycles": 3000000,
    },
    {
        "name": "cpu_05_qsort_bsearch",
        "desc": "Integer control + memory benchmark (4096-elem Quicksort + 2048 binary searches)",
        "elf": SW_BUILD / "cpu_05_qsort_bsearch.elf",
        "bin": SW_BUILD / "cpu_05_qsort_bsearch.bin",
        "max_cycles": 3000000,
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
        "system.cpu.ipc": "gem5_cpu_ipc",
        "system.cpu.dcache.overallHits::total": "gem5_dcache_hits",
        "system.cpu.dcache.overallMisses::total": "gem5_dcache_misses",
        "system.l3.overallHits::total": "gem5_l3_hits",
        "system.l3.overallMisses::total": "gem5_l3_misses",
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
        "--cpu-elf", str(wl["elf"]),
        "--max-cycles", str(max_cycles),
    ]

    t0 = time.time()
    proc = subprocess.run(cmd, capture_output=True, text=True)
    wall = time.time() - t0

    log_path = LOGS_DIR / f"{name}_gem5.log"
    combined = proc.stdout + ("\n--- STDERR ---\n" + proc.stderr if proc.stderr else "")
    log_path.write_text(combined)

    passed = (proc.returncode == 0) and (f"[PASS] {name}" in proc.stdout)
    metrics = parse_metrics(proc.stdout)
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
        "--cpu-bin", str(wl["bin"]),
        "--max-cycles", str(max_cycles),
        "--uart-log", str(uart_log),
        "--stats-json", str(stats_json),
    ]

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
    lines = [
        "# XiangShan Kunminghu V3 (`DefaultConfig`) CPU-Only: CModel vs. Verilator RTL Report",
        "",
        "## 1. Kunminghu V3 DefaultConfig reference parameters",
        "",
        "| Parameter | XS-GEM5 CModel (`kmhv3.py`) | Verilator RTL (`XSTop DefaultConfig`) |",
        "|---|---|---|",
        "| ISA / Width | RV64IMAFDCV, 8-wide Decode / Rename / Commit | RV64IMAFDCV, 8-wide Decode / Rename / Commit |",
        "| ROB / RAB | Compressed ROB=160 (8/grp), RAB=352 | Compressed ROB=160 (8/grp), RAB=352 |",
        "| PRF / LSQ | IntPRF=224, FpPRF=256, LQ=120, SQ=64, Sbuffer=16 | IntPRF=224, FpPRF=256, LQ=120, SQ=64, Sbuffer=16 |",
        "| BPU / Frontend | `DecoupledBPUWithBTB` (`FTQ=64`, UBTB/ABTB/mTAGE/MBTB/TAGE/ITTAGE/MGSC/RAS) | `DecoupledBPUWithBTB` (`FTQ=64`, UBTB/ABTB/mTAGE/MBTB/TAGE/ITTAGE/MGSC/RAS) |",
        "| L1I / L1D | `L1I=64kB` 4-way (4 demand + 10 prefetch slots), `L1D=64kB` 4-way (`mshrs=16`, `XSCompositePrefetcher`) | `L1I=64kB` 4-way (4 demand + 10 prefetch slots), `L1D=64kB` 4-way (`nMissEntries=16`, VIPT) |",
        "| L2 Cache | `2MB` 8-way, 4 slices (`512kB`/slice), `XSDRRIPRP`, `L2CompositeWithWorkerPrefetcher` | `CoupledL2` `2MB` 8-way, 4 banks (`512kB`/bank), DRRIP, `tp=false` |",
        "| L3 Cache | `32MB` 16-way TreePLRU, 4 slices, `mshrs=64` | `OpenLLC` `32MB` 16-way, 4 banks, `OpenNCB` `outstandingDepth=64` |",
        "| L3 Exit Bridge | `membus`: `width=32B`, `forward=7`, `response=8` | `XSTop` internal `OpenNCB` (CHI-to-AXI4 bridge) |",
        "| External DRAM | `SimpleMemory` 512MB, 20ns (20 cycles @ 1GHz), 32GB/s | `soc_axi_ram` 512MB, 20-cycle latency, 256-bit/cyc, `MAX_OUT=64` |",
        "",
        "## 2. Execution Summary",
        "",
        "| Workload | CModel Status | CModel Wall (s) | RTL Status | RTL Wall (s) |",
        "|---|---|---:|---|---:|",
    ]
    for wl in WORKLOADS:
        name = wl["name"]
        c = summary[name].get("cmodel")
        r = summary[name].get("rtl")
        cs = ("PASS" if c["passed"] else f"FAIL (rc={c['returncode']})") if c else "SKIP"
        cw = c["wall_seconds"] if c else "N/A"
        rs = ("PASS" if r["passed"] else f"FAIL (rc={r['returncode']})") if r else "SKIP"
        rw = r["wall_seconds"] if r else "N/A"
        lines.append(f"| `{name}` | {cs} | {cw} | {rs} | {rw} |")

    lines += ["", "## 3. Per-Workload Cycle Comparison", ""]

    metric_groups = {
        "cpu_01_alu_branch": [
            ("alu_ilp_cycles", "4-Wide Independent Int ALU/MUL Loop (16,384 iters)"),
            ("alu_dep_cycles", "Dependent xorshift64* ALU/MUL Chain (16,384 iters)"),
            ("branch_ctrl_cycles", "Data-Dependent Branch Control Loop (2,048 x 32 steps)"),
            ("total_soc_cycles", "Total SoC Wall Cycles"),
        ],
        "cpu_02_fp_compute": [
            ("fpu_dgemm_cycles", "24x24 Double-Precision DGEMM Cycles"),
            ("total_soc_cycles", "Total SoC Wall Cycles"),
        ],
        "cpu_03_cache_hierarchy": [
            ("l1d_hit_cycles", "L1D Hit Pointer-Chase (4,096 steps, 16KB)"),
            ("l2_hit_cycles", "L2 Hit Pointer-Chase (2,048 steps, 64x4KB)"),
            ("l3_hit_cycles", "L3 Hit Pointer-Chase (1,056 steps, 48x256KB)"),
            ("dram_miss_cycles", "DRAM Miss Pointer-Chase (528 steps, 48x2MB)"),
            ("total_soc_cycles", "Total SoC Wall Cycles"),
        ],
        "cpu_04_stream_prefetch": [
            ("stream_cold_init_cycles", "Cold Init A & B (512KB)"),
            ("stream_copy_256k_cycles", "Stream Copy C=A (256KB x 2)"),
            ("stream_triad_256k_cycles", "Stream Triad C=A+3*B (256KB x 3)"),
            ("total_soc_cycles", "Total SoC Wall Cycles"),
        ],
        "cpu_05_qsort_bsearch": [
            ("qsort_4k_cycles", "4,096-Element Quicksort Cycles"),
            ("bsearch_2k_cycles", "2,048-Query Binary Search Cycles"),
            ("total_soc_cycles", "Total SoC Wall Cycles"),
        ],
    }

    for wl in WORKLOADS:
        name = wl["name"]
        c_m = summary[name].get("cmodel", {}).get("metrics", {})
        r_m = summary[name].get("rtl", {}).get("metrics", {})
        lines.append(f"### `{name}` — {wl['desc']}")
        lines.append("")
        lines.append("| Metric Key | Description | CModel (`gem5.opt`) | RTL (`Vcpu_only_top`) | Rel. Diff (CModel vs RTL) |")
        lines.append("|---|---|---:|---:|---:|")
        for key, desc in metric_groups[name]:
            cv = c_m.get(key)
            rv = r_m.get(key)
            lines.append(f"| `{key}` | {desc} | {cv if cv is not None else 'N/A'} | {rv if rv is not None else 'N/A'} | {pct_diff(cv, rv)} |")
        lines.append("")

    report_path = RESULTS_DIR / "cpu_only_report.md"
    report_path.write_text("\n".join(lines))
    print(f"[REPORT] Wrote {report_path}")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--workloads", nargs="*", default=None)
    parser.add_argument("--skip-gem5", action="store_true")
    parser.add_argument("--skip-rtl", action="store_true")
    parser.add_argument("--max-cycles", type=int, default=None)
    args = parser.parse_args()

    LOGS_DIR.mkdir(parents=True, exist_ok=True)
    selected = WORKLOADS
    if args.workloads:
        selected = [w for w in WORKLOADS if w["name"] in args.workloads]

    summary_path = RESULTS_DIR / "cpu_only_summary.json"
    summary = {}
    if summary_path.exists():
        try:
            summary = json.loads(summary_path.read_text())
        except Exception:
            summary = {}

    all_ok = True
    for wl in selected:
        name = wl["name"]
        summary.setdefault(name, {})
        if not args.skip_gem5:
            print(f"=== Running {name} on XS-GEM5 CModel (KmhV3 CPU-Only) ===")
            res_c = run_gem5(wl, args.max_cycles)
            summary[name]["cmodel"] = res_c
            print(f"  -> passed={res_c['passed']} rc={res_c['returncode']} wall={res_c['wall_seconds']}s metrics={res_c['metrics']}")
            if not res_c["passed"]:
                all_ok = False
        if not args.skip_rtl:
            print(f"=== Running {name} on Verilator RTL (Vcpu_only_top) ===")
            res_r = run_rtl(wl, args.max_cycles)
            summary[name]["rtl"] = res_r
            print(f"  -> passed={res_r['passed']} rc={res_r['returncode']} wall={res_r['wall_seconds']}s metrics={res_r['metrics']}")
            if not res_r["passed"]:
                all_ok = False

    summary_path.write_text(json.dumps(summary, indent=2))
    print(f"[SUMMARY] Wrote {summary_path}")

    have_all_pairs = all(
        w["name"] in summary and "cmodel" in summary[w["name"]] and "rtl" in summary[w["name"]]
        for w in WORKLOADS
    )
    if have_all_pairs:
        generate_report(summary)

    sys.exit(0 if all_ok else 1)


if __name__ == "__main__":
    main()
