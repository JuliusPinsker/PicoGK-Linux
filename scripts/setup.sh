#!/bin/bash
# ===========================================================================
# PicoGK-Linux — Host Setup Script (no Docker required)
#
# Installs all dependencies and builds PicoGKRuntime on Ubuntu/Debian.
# Run from the PicoGK-Linux directory or any project that includes it.
#
# Usage:
#   ./PicoGK-Linux/scripts/setup.sh          # from a project using it as submodule
#   ./scripts/setup.sh                        # from within PicoGK-Linux itself
# ===========================================================================
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PICOGK_LINUX_DIR="$(dirname "${SCRIPT_DIR}")"
RUNTIME_DIR="${PICOGK_LINUX_DIR}/PicoGKRuntime"

echo "============================================="
echo " PicoGK-Linux Setup"
echo "============================================="
echo ""

# ---- 1. System packages ----
echo "==> Installing system packages..."
sudo apt-get update
sudo apt-get install -y \
    cmake \
    build-essential \
    pkg-config \
    git \
    wget \
    libboost-all-dev \
    libtbb-dev \
    libwayland-dev \
    libxkbcommon-dev \
    wayland-protocols \
    extra-cmake-modules \
    xorg-dev \
    mesa-common-dev \
    libgl1-mesa-dev

# ---- 2. Submodules ----
echo ""
echo "==> Initializing submodules..."
cd "${PICOGK_LINUX_DIR}"
git submodule update --init --recursive

# ---- 3. Build c-blosc if not found ----
if ! pkg-config --exists blosc 2>/dev/null && [[ ! -f /usr/local/lib/libblosc.a ]]; then
    echo ""
    echo "==> Building c-blosc from source..."
    BLOSC_TMP="$(mktemp -d)"
    git clone --depth 1 https://github.com/Blosc/c-blosc.git "${BLOSC_TMP}"
    mkdir -p "${BLOSC_TMP}/build" && cd "${BLOSC_TMP}/build"
    cmake -DCMAKE_INSTALL_PREFIX=/usr/local ..
    cmake --build . -j"$(nproc)"
    sudo cmake --build . --target install
    sudo ldconfig
    rm -rf "${BLOSC_TMP}"
else
    echo "==> c-blosc already installed."
fi

# ---- 4. Build PicoGKRuntime ----
echo ""
echo "==> Building PicoGKRuntime..."
mkdir -p "${RUNTIME_DIR}/build"
cd "${RUNTIME_DIR}/build"
cmake -DCMAKE_BUILD_TYPE=Release ..
cmake --build . -j"$(nproc)"

echo ""
echo "==> Native library built: ${RUNTIME_DIR}/build/lib/picogk.so"

# ---- 5. Install .NET SDK if missing ----
if ! command -v dotnet &>/dev/null; then
    echo ""
    echo "==> Installing .NET 9 SDK..."
    wget -q https://dot.net/v1/dotnet-install.sh -O /tmp/dotnet-install.sh
    chmod +x /tmp/dotnet-install.sh
    /tmp/dotnet-install.sh --channel 9.0 --install-dir "${HOME}/.dotnet"
    export PATH="${HOME}/.dotnet:${PATH}"
    echo ""
    echo "    Add to your shell profile:"
    echo "    export PATH=\"\${HOME}/.dotnet:\${PATH}\""
else
    echo "==> .NET SDK found: $(dotnet --version)"
fi

echo ""
echo "============================================="
echo " PicoGK-Linux setup complete!"
echo "============================================="
echo ""
echo " To use in your project, the .csproj needs:"
echo ""
echo '   <ItemGroup>'
echo '     <None Include="PicoGK-Linux/PicoGKRuntime/build/lib/picogk.so"'
echo '           CopyToOutputDirectory="PreserveNewest"'
echo '           Link="libpicogk.1.7.so" />'
echo '   </ItemGroup>'
echo '   <Target Name="CreatePicoGKSymlink" AfterTargets="Build"'
echo '           Condition="$$([MSBuild]::IsOSPlatform('\''Linux'\''))">'
echo '     <Exec Command="ln -sf libpicogk.1.7.so $$(OutputPath)picogk.1.7.so" />'
echo '   </Target>'
echo ""
echo " Then: dotnet run"
