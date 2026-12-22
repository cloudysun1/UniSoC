#!/usr/bin/env bash
# Run from the SoC root. Only the AXI-to-DFI hardware goes into synthesis.
set -euo pipefail
report_dir=${SYNTH_REPORT_DIR:-results/memory_calibration}
mkdir -p out/memory "$report_dir"
yosys=${YOSYS:-"$PWD/tools/yosys-native/bin/yosys"}
if [[ -z ${YOSYS:-} && ! -x $yosys ]]; then
    yosys="$PWD/tools/yosys-py/bin/yowasp-yosys"
fi
if [[ ${yosys##*/} == yowasp-yosys ]]; then
    export PYTHONPATH="$PWD/tools/yosys-py"
fi
case "${1:-generic}" in
generic)
    name=synthesis
    flow='hierarchy -check -top LiteDDR4; synth -top LiteDDR4; check -assert; stat'
    ;;
xcup)
    # Keep the same ABC LUT6 mapping flow for both tool builds.
    name=xcup
    flow='synth_xilinx -family xcup -top LiteDDR4 -noiopad -noclkbuf -run :map_luts;
          opt_expr -mux_undef -noclkinv; abc -lut 6 -script +strash;dretime;if,-K,6; clean;
          xilinx_srl -fixed -minlen 3;
          techmap -map +/xilinx/lut_map.v -map +/xilinx/cells_map.v -D LUT_WIDTH=6;
          xilinx_dffopt; opt_lut_ins -tech xilinx; clean;
          hierarchy -check; stat -tech xilinx; check -assert'
    ;;
*) exit 2 ;;
esac
log="out/memory/$name.log"
"$yosys" -Q -p "read_verilog rtl/memory/LiteDDR4.v; $flow" > "$log" 2>&1
{
    sha256sum rtl/memory/LiteDDR4.v
    "$yosys" -V
    echo "$flow"
    tail -42 "$log"
} > "$report_dir/$name.txt"
tail -15 "$log"
