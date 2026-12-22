#!/usr/bin/env bash
# Restore the source dependencies and UniSoC changes at the recorded revisions.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"
git submodule update --init --recursive

gem5="$root/third_party/XS-GEM5"
patch="$root/cmodel/gem5_ext/xs_gem5_unisoc.patch"
if git -C "$gem5" apply --reverse --check "$patch"; then
    echo "UniSoC XS-GEM5 patch is already applied."
else
    git -C "$gem5" apply --check "$patch"
    git -C "$gem5" apply "$patch"
fi

link_device() {
    local dest="$1" source="$2" relative="$3"
    if [[ -L "$dest" && "$(realpath "$dest")" == "$(realpath "$source")" ]]; then
        return
    fi
    if [[ -e "$dest" || -L "$dest" ]]; then
        echo "Existing conflicting path: $dest" >&2
        return 1
    fi
    ln -s "$relative" "$dest"
}
link_device "$gem5/src/dev/vortex_simx" "$root/cmodel/gem5_ext/vortex_simx" \
    "../../../../cmodel/gem5_ext/vortex_simx"
link_device "$gem5/src/mem/soc_noc" "$root/cmodel/gem5_ext/soc_noc" \
    "../../../../cmodel/gem5_ext/soc_noc"

if [[ ! -d "$root/third_party/popnet_chiplet" ]]; then
    echo "Supply your licensed, calibrated PopNet checkout at third_party/popnet_chiplet before building the CModel."
fi
