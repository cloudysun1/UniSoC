#!/usr/bin/env bash
# Run from project root. Build logs and simulations are resumable.
set -eo pipefail
source scripts/env.sh
cd "$SOC_ROOT"
d=benchmarks/confidence
o=out/confidence
mkdir -p "$o"
python3 "$d/design.py"
if [[ ! -f results/confidence/firmware.json || ! -f "$o/fw/q31/gpu.bin" ]]; then
    python3 "$d/firmware.py" >"$o/fw.log" 2>&1
fi
for rounds in 2 3 4; do
    if [[ ! -f results/confidence/look$((16*rounds))/estimate.json ]]; then
        nice -n 8 python3 -u "$d/build.py" --rounds "$rounds" --jobs "${BUILD_JOBS:-12}" --parallel "${BUILD_PARALLEL:-12}" --compilers "${COMPILE_PARALLEL:-6}" >>"$o/build.log" 2>&1 &
        builder=$!
        nice -n 8 python3 -u "$d/run.py" --rounds "$rounds" --jobs "${SIM_JOBS:-48}" --wait >>"$o/runs.log" 2>&1 &
        runner=$!
        if ! wait "$builder"; then
            kill "$runner" 2>/dev/null || true
            echo 'Build failed. Check per-point build.log, fix and resume.' >&2
            exit 1
        fi
        wait "$runner"
    fi
    python3 "$d/report.py" --rounds "$rounds"
    python3 "$d/publish.py" "$((16*rounds))"
    if python3 -c "import json,sys;sys.exit(not json.load(open('results/confidence/look$((16*rounds))/estimate.json'))['goal'])"; then
        break
    fi
done
