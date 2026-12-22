#!/usr/bin/env python3
"""Check the calibrated DefaultConfig against frozen, unmodified RTL measurements."""

import argparse
import configparser
import json
import re
from pathlib import Path
from statistics import mean

import run_compare as soc
import run_cpu_compare as cpu


BASE = Path(__file__).resolve().parents[1] / "results" / "cpu_calibration"
PROBE = dict(name="cpu_calibration", elf=cpu.SW_BUILD / "cpu_calibration.elf",
             max_cycles=65000)


def check_config(path):
    cfg = configparser.ConfigParser(interpolation=None, strict=False)
    cfg.optionxform = str
    with path.open() as fp:
        cfg.read_file(fp)
    expected = {
        "cpu": dict(decodeWidth=8, renameWidth=8, commitWidth=8,
                    numROBEntries=160, numRABEntries=352, LQEntries=120,
                    SQEntries=64, enable_riscv_vector="true"),
        "cpu.icache": dict(size=65536, assoc=4, mshrs=14, demand_fetch_mshrs=4,
                           inst_prefetch_mshrs=10),
        "cpu.icache.prefetcher": dict(type="FDIPPrefetcher"),
        "cpu.icache.replacement_policy": dict(type="TreePLRURP", num_leaves=4),
        "cpu.dcache": dict(size=65536, assoc=4, mshrs=16, writeback_clean="true"),
        "l3": dict(size=33554432, assoc=16, num_slices=4, data_latency=2,
                   response_latency=2),
        "l3.replacement_policy": dict(type="TreePLRURP", num_leaves=16),
        "tol2bus_list": dict(response_latency=3),
        "soc_periph": dict(cpu_reset_cycles=8192, write_extra_cycles=22,
                           pio_latency=7000),
        "rtc": dict(frequency=100000),  # Period in 1 ps ticks for a 10 MHz RTC.
    }
    for i in range(4):
        bank = f"l2_wrappers.slices{i}.inner_cache"
        expected[bank] = dict(size=524288, assoc=8, mshrs=16)
        expected[bank + ".replacement_policy"] = dict(type="XSDRRIPRP", num_sets=1024)
    for section, fields in expected.items():
        for key, value in fields.items():
            got = cfg["system." + section][key]
            if (float(got) if isinstance(value, int) else got) != value:
                raise ValueError(f"{path}: {section}.{key} = {got}, expected {value}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--rerun", action="store_true",
                        help="Run all CModels into a separate output directory first")
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    out = args.output or (BASE / "rerun" if args.rerun else BASE)
    cpu.LOGS_DIR = soc.LOGS_DIR = out / "logs"
    reference = json.loads((BASE / "reference.json").read_text())
    lines = ["# DefaultConfig 周期校准结果", "",
             "相对误差按 (CModel − RTL) / RTL 计算。RTL 为固定参考值。"
             "启动及向量探针为新增用例。", "",
             "| 负载 | 指标 | RTL | 校准前 | 校准后 | 原误差 | 新误差 |",
             "|---|---|---:|---:|---:|---:|---:|"]
    stages, totals = [], []
    for runner, workloads in [(cpu, cpu.WORKLOADS + [PROBE]), (soc, soc.WORKLOADS)]:
        for workload in workloads:
            name = workload["name"]
            if args.rerun and not runner.run_gem5(workload, None)["passed"]:
                raise RuntimeError(f"{name} failed, see {runner.LOGS_DIR}")
            log = (runner.LOGS_DIR / f"{name}_gem5.log").read_text()
            got = runner.parse_metrics(log)
            if (f"[PASS] {name}" not in log or got.get("errors") != 0 or
                    "cause='SoC SIM_EXIT' code=0" not in log):
                raise RuntimeError(f"Missing successful completion for {name}")
            m5out = runner.LOGS_DIR / f"{name}_m5out"
            check_config(m5out / "config.ini")
            ticks = re.search(r"\[GEM5_EXIT\].* ticks=(\d+)", log)
            stats = runner.parse_gem5_stats(m5out / "stats.txt")
            if not ticks or stats.get("gem5_simTicks") != int(ticks[1]):
                raise RuntimeError(f"Incomplete or inconsistent stats for {name}")
            if workload == PROBE and (got["vl"] != 4 or got["boot_to_first_read_cycles"] < 8192):
                raise RuntimeError("Check RVV and cold reset timing")
            ref = reference[name]
            for key, rtl in ref["rtl"].items():
                if not key.endswith("_cycles") or "stall" in key:
                    continue
                before = ref.get("before", {}).get(key)
                after = got[key]
                old = (before / rtl - 1) * 100 if before is not None else None
                new = (after / rtl - 1) * 100
                prev = f"{old:+.2f}%" if old is not None else "—"
                lines.append(f"| {name} | {key} | {rtl} | {before or '—'} | {after} | {prev} | {new:+.2f}% |")
                if runner == cpu and workload != PROBE:
                    group = totals if key == "total_soc_cycles" else stages
                    group.append((abs(old), abs(new)))
    lines.append("")
    for label, group in [("CPU 分阶段", stages), ("CPU 总周期", totals)]:
        old, new = map(mean, zip(*group))
        lines.append(f"- {label}的平均绝对百分比误差（{len(group)} 项等权）为 {old:.2f}% → {new:.2f}%。")
    (out / "cycles.md").write_text("\n".join(lines) + "\n")
    print(*lines[-2:], sep="\n")


if __name__ == "__main__":
    main()
