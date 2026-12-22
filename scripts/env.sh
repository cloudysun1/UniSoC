#!/usr/bin/env bash
# Unified environment configuration for XiangShan + Vortex + 2x2 NoC SoC platform.

export SOC_ROOT="/data/sunhaotian/SoC"
export CONDA_ENV="${SOC_ROOT}/tools/conda-env"
export VORTEX_TOOLS="${SOC_ROOT}/tools/vortex-tools"

# Prepend self-contained user-space toolchains
PATH_PREFIX="${SOC_ROOT}/tools/bin"
if [ -d "${SOC_ROOT}/tools/jdk17/bin" ]; then
    PATH_PREFIX="${PATH_PREFIX}:${SOC_ROOT}/tools/jdk17/bin"
fi
if [ -d "${CONDA_ENV}/bin" ]; then
    PATH_PREFIX="${PATH_PREFIX}:${CONDA_ENV}/bin"
fi
if [ -d "${VORTEX_TOOLS}/riscv64-gnu-toolchain/bin" ]; then
    PATH_PREFIX="${PATH_PREFIX}:${VORTEX_TOOLS}/riscv64-gnu-toolchain/bin"
fi
if [ -d "${VORTEX_TOOLS}/llvm-vortex/bin" ]; then
    PATH_PREFIX="${PATH_PREFIX}:${VORTEX_TOOLS}/llvm-vortex/bin"
fi
if [ -d "${VORTEX_TOOLS}/verilator/bin" ]; then
    PATH_PREFIX="${PATH_PREFIX}:${VORTEX_TOOLS}/verilator/bin"
fi
if [ -d "${VORTEX_TOOLS}/sv2v" ]; then
    PATH_PREFIX="${PATH_PREFIX}:${VORTEX_TOOLS}/sv2v"
fi
if [ -d "${SOC_ROOT}/tools/firtool/bin" ]; then
    PATH_PREFIX="${PATH_PREFIX}:${SOC_ROOT}/tools/firtool/bin"
fi

export PATH="${PATH_PREFIX}:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
if [ -x "$SOC_ROOT/tools/yosys-native/bin/yosys" ]; then
    # Keep this environment's other binaries behind the SoC toolchain.
    export PATH="$PATH:$SOC_ROOT/tools/yosys-native/bin"
fi

if [ -d "${CONDA_ENV}" ]; then
    export CONDA_PREFIX="${CONDA_ENV}"
    export LD_LIBRARY_PATH="${CONDA_ENV}/lib${LD_LIBRARY_PATH:+:${LD_LIBRARY_PATH}}"
    export CPATH="${CONDA_ENV}/include${CPATH:+:${CPATH}}"
    export LIBRARY_PATH="${CONDA_ENV}/lib${LIBRARY_PATH:+:${LIBRARY_PATH}}"
    export PKG_CONFIG_PATH="${CONDA_ENV}/lib/pkgconfig:${CONDA_ENV}/share/pkgconfig"
    export JAVA_HOME="${SOC_ROOT}/tools/jdk17"
    if [ ! -d "${JAVA_HOME}" ]; then
        export JAVA_HOME="${CONDA_ENV}/lib/jvm"
    fi
    if [ ! -d "${JAVA_HOME}" ]; then
        export JAVA_HOME="${CONDA_ENV}"
    fi
fi

# Cache paths strictly inside /data/sunhaotian/SoC/tools/cache
export COURSIER_CACHE="${SOC_ROOT}/tools/cache/coursier"
export MILL_USER_DIR="${SOC_ROOT}/tools/cache/mill"
export CCACHE_DIR="${SOC_ROOT}/tools/cache/ccache"
export XDG_CACHE_HOME="${SOC_ROOT}/tools/cache/xdg"

if [ -x "${SOC_ROOT}/tools/firtool/bin/firtool" ]; then
    export CHISEL_FIRTOOL_PATH="${SOC_ROOT}/tools/firtool/bin"
fi

# Repo homes
export XS_HOME="${SOC_ROOT}/third_party/XiangShan"
export NOOP_HOME="${XS_HOME}"
export GEM5_HOME="${SOC_ROOT}/third_party/XS-GEM5"
export VORTEX_HOME="${SOC_ROOT}/third_party/vortex"
export VORTEX_BUILD="${VORTEX_HOME}/build_soc64"

# Pin LiteDRAM's generator dependencies to the workspace (no global pip install).
export PYTHONPATH="$SOC_ROOT/third_party/litedram:$SOC_ROOT/third_party/litex:$SOC_ROOT/third_party/migen:$SOC_ROOT/tools/memory-py${PYTHONPATH:+:$PYTHONPATH}"
