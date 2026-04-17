# =============================================================================
# PicoGK-Linux — Development Environment Image
#
# Provides everything needed to run PicoGK on Linux:
#   - PicoGKRuntime C++ build toolchain
#   - c-blosc (OpenVDB dependency)
#   - .NET 9 SDK
#   - OpenGL / X11 / Wayland runtime libraries for the GPU viewer
#
# Source code is mounted at runtime — nothing is copied into the image.
#
# Build:
#   docker build -t picogk-linux .
#
# Run (mount your PicoGK project into /workspace):
#   docker run --rm --gpus all \
#     -e DISPLAY=$DISPLAY -v /tmp/.X11-unix:/tmp/.X11-unix \
#     -v $(pwd):/workspace \
#     picogk-linux
#
# Or use docker-compose.yml from your project.
# =============================================================================

FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

# ---- Build tools + C++ dependencies for PicoGKRuntime ----
RUN apt-get update && apt-get install -y --no-install-recommends \
    cmake \
    build-essential \
    git \
    pkg-config \
    ca-certificates \
    wget \
    # OpenVDB dependencies
    libboost-all-dev \
    libtbb-dev \
    # GLFW / display dependencies (build + runtime)
    libwayland-dev \
    libxkbcommon-dev \
    wayland-protocols \
    extra-cmake-modules \
    xorg-dev \
    mesa-common-dev \
    libgl1-mesa-dev \
    # Runtime display libraries
    libgl1 \
    libegl1 \
    libx11-6 \
    libxrandr2 \
    libxinerama1 \
    libxcursor1 \
    libxi6 \
    libxkbcommon0 \
    libwayland-client0 \
    libwayland-cursor0 \
    libwayland-egl1 \
    libtbb12 \
    && rm -rf /var/lib/apt/lists/*

# ---- Build c-blosc (required by OpenVDB) ----
RUN git clone --depth 1 https://github.com/Blosc/c-blosc.git /tmp/blosc \
    && cd /tmp/blosc && mkdir build && cd build \
    && cmake -DCMAKE_INSTALL_PREFIX=/usr/local .. \
    && cmake --build . --target install -j$(nproc) \
    && rm -rf /tmp/blosc

# ---- Install .NET 9 SDK ----
RUN wget -q https://dot.net/v1/dotnet-install.sh -O /tmp/dotnet-install.sh \
    && chmod +x /tmp/dotnet-install.sh \
    && /tmp/dotnet-install.sh --channel 9.0 --install-dir /usr/share/dotnet \
    && ln -s /usr/share/dotnet/dotnet /usr/bin/dotnet \
    && rm /tmp/dotnet-install.sh

ENV DOTNET_ROOT=/usr/share/dotnet
ENV PATH="${DOTNET_ROOT}:${PATH}"
ENV DOTNET_CLI_TELEMETRY_OPTOUT=1

# PicoGK writes logs + STL exports to ~/Documents
RUN mkdir -p /root/Documents

WORKDIR /workspace

# ---- Entrypoint ----
COPY scripts/docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

ENTRYPOINT ["docker-entrypoint.sh"]
