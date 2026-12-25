#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
source scripts/env.sh
out=$PWD/out/synth/check
mkdir -p "$out"
export PYTHONPATH="$PWD/scripts:$PYTHONPATH"
python3 - "$out" <<'PY'
import json
from pathlib import Path
import sys
from build_litedram import generate, board_args
from synth_soc import make_controller, ROOT
out = Path(sys.argv[1])
cfg = json.loads((ROOT/'configs/resolved.json').read_text())
for name in ('baseline', 'limited'):
    folder = out/name
    folder.mkdir(exist_ok=True)
    if name == 'baseline':
        source = ROOT/'rtl/memory'
    else:
        source = folder
        settings = dict(cfg['memory']['ddr4'], controller_div=4, max_outstanding=4)
        generate(settings, source, **board_args(cfg))
    make_controller(source/'LiteDDR4.v', folder/'LiteDDR4_ce.v')
PY
for name in baseline limited; do
  dir="$out/$name"
  src="$dir"
  if [[ $name == baseline ]]; then src="$PWD/rtl/memory"; fi
  echo "Testing $name"
  verilator --binary --timing -j 12 --assert -Wno-WIDTH -Wno-PINMISSING -Wno-COMBDLY \
    -I"$src" -Irtl/memory -Irtl/wrappers --top-module bridge_tb --Mdir "$dir/obj" \
    rtl/include/soc_arch_pkg.sv "$src/LiteDDR4.v" "$dir/LiteDDR4_ce.v" \
    rtl/memory/ddr4_sim.sv benchmarks/synthesis/bridge_tb.sv "$PWD/benchmarks/synthesis/phy.cpp"
  "$dir/obj/Vbridge_tb"
done
