#!/usr/bin/env bash
set -euo pipefail

SOC_ROOT="/data/sunhaotian/SoC"
TOOLS_DIR="${SOC_ROOT}/tools"
MAMBA_BIN="${TOOLS_DIR}/bin/micromamba"
CONDA_ENV="${TOOLS_DIR}/conda-env"

mkdir -p "${TOOLS_DIR}/bin" "${TOOLS_DIR}/cache/coursier" "${TOOLS_DIR}/cache/mill" "${TOOLS_DIR}/cache/ccache" "${TOOLS_DIR}/cache/xdg" "${TOOLS_DIR}/vortex-tools"

echo "[1/4] Checking/downloading micromamba..."
if [ ! -x "${MAMBA_BIN}" ]; then
    TMP_TAR="${TOOLS_DIR}/micromamba.tar.bz2"
    curl -Ls "https://micro.mamba.pm/api/micromamba/linux-64/latest" -o "${TMP_TAR}"
    tar -xjf "${TMP_TAR}" -C "${TOOLS_DIR}/bin" --strip-components=1 bin/micromamba
    rm -f "${TMP_TAR}"
    chmod +x "${MAMBA_BIN}"
fi
"${MAMBA_BIN}" --version

echo "[2/4] Creating/updating unified conda-forge toolchain environment..."
export MAMBA_ROOT_PREFIX="${TOOLS_DIR}/micromamba_root"
mkdir -p "${MAMBA_ROOT_PREFIX}"

if [ ! -d "${CONDA_ENV}/bin" ]; then
    "${MAMBA_BIN}" create -y -p "${CONDA_ENV}" -c conda-forge --strict-channel-priority \
        python=3.10 \
        gcc=12 gxx=12 binutils \
        scons cmake ninja make autoconf automake bison flex m4 pkg-config dtc \
        "verilator>=5.020" \
        openjdk=17 \
        protobuf libprotobuf \
        libboost-devel \
        zlib zstd sqlite gperftools capstone pybind11 pyyaml ccache \
        git curl unzip jq
fi

echo "[3/4] Checking/downloading mill launcher..."
if [ ! -x "${TOOLS_DIR}/bin/mill" ]; then
    curl -L "https://github.com/com-lihaoyi/mill/releases/download/0.11.12/0.11.12" -o "${TOOLS_DIR}/bin/mill"
    chmod +x "${TOOLS_DIR}/bin/mill"
fi

echo "[4/4] Verifying unified toolchain..."
# Ensure generic gcc/g++/ar/ld names exist in CONDA_ENV/bin if conda uses prefixed names
for tool in gcc g++ ar ranlib nm objcopy objdump strip ld; do
    if [ ! -e "${CONDA_ENV}/bin/${tool}" ] && [ -e "${CONDA_ENV}/bin/x86_64-conda-linux-gnu-${tool}" ]; then
        ln -sf "x86_64-conda-linux-gnu-${tool}" "${CONDA_ENV}/bin/${tool}"
    fi
done

source "${SOC_ROOT}/scripts/env.sh"
which python3 gcc g++ scons cmake verilator java protoc mill
python3 --version
gcc --version | head -n 1
g++ --version | head -n 1
scons --version | head -n 2
verilator --version
java -version 2>&1 | head -n 2
protoc --version
echo "Toolchain setup complete!"
