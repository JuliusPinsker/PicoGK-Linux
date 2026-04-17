#!/bin/bash
set -e

WORKSPACE="${WORKSPACE:-/workspace}"

# ---- Locate PicoGKRuntime ----
# Works both standalone (PicoGKRuntime/) and as submodule (PicoGK-Linux/PicoGKRuntime/)
if [[ -d "${WORKSPACE}/PicoGKRuntime" ]]; then
    RUNTIME_DIR="${WORKSPACE}/PicoGKRuntime"
elif [[ -d "${WORKSPACE}/PicoGK-Linux/PicoGKRuntime" ]]; then
    RUNTIME_DIR="${WORKSPACE}/PicoGK-Linux/PicoGKRuntime"
else
    echo "ERROR: PicoGKRuntime not found in ${WORKSPACE}/ or ${WORKSPACE}/PicoGK-Linux/"
    echo "       Make sure submodules are initialized: git submodule update --init --recursive"
    exit 1
fi

BUILD_DIR="${RUNTIME_DIR}/build"
NATIVE_LIB="${BUILD_DIR}/lib/picogk.so"

# ---- 1. Build PicoGKRuntime native library if not present ----
if [[ ! -f "${NATIVE_LIB}" ]]; then
    echo "==> Building PicoGKRuntime native library..."
    echo "    Source: ${RUNTIME_DIR}"
    mkdir -p "${BUILD_DIR}"
    cd "${BUILD_DIR}"
    cmake -DCMAKE_BUILD_TYPE=Release ..
    cmake --build . -j"$(nproc)"
    echo "==> Native library built: ${NATIVE_LIB}"
else
    echo "==> Native library found: ${NATIVE_LIB}"
fi

# ---- 2. Build the .NET project ----
cd "${WORKSPACE}"
echo "==> Building .NET project..."
dotnet build

# ---- 3. Install native lib into output directory ----
OUTPUT_DIR="${WORKSPACE}/bin/Debug/net9.0"
if [[ -d "${WORKSPACE}/bin/Release/net9.0" ]]; then
    OUTPUT_DIR="${WORKSPACE}/bin/Release/net9.0"
fi
cp "${NATIVE_LIB}" "${OUTPUT_DIR}/libpicogk.1.7.so"
ln -sf libpicogk.1.7.so "${OUTPUT_DIR}/picogk.1.7.so"

# ---- 4. Run ----
echo "==> Running..."
exec dotnet run --no-build "$@"
