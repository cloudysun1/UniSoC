#!/usr/bin/env bash
set -euo pipefail
source scripts/env.sh
unset SOC_TRAFFIC SOC_ORIGIN
for model in fast hybrid; do
    mode=fast
    if [[ "$model" == hybrid ]]; then mode=rtl; fi
    python3 scripts/phase2_probes.py "$model"
    python3 scripts/phase2_flush.py "$model"
    python3 scripts/phase2_gpu_check.py "$model"
    python3 scripts/phase2_run.py "$model" --mode "$mode"
    for variant in yx shallow; do
        python3 scripts/phase2_run.py "$variant/$model" --mode "$mode" --variant "$variant"
    done
done
python3 scripts/phase2_holdout.py fast
python3 scripts/phase2_holdout.py hybrid
python3 scripts/phase2_control.py
python3 scripts/run_compare.py --skip-rtl --memory fast --output results/phase2/no_trace
python3 scripts/phase2_training.py
