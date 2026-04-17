# PicoGK-Linux

> Run [PicoGK](https://github.com/leap71/PicoGK) and [LEAP 71's Computational Engineering Models](https://leap71.com) on Linux with full GPU-accelerated viewer support.

<!-- Badges — update URLs after publishing to GitHub -->
![Ubuntu](https://img.shields.io/badge/Ubuntu-24.04-E95420?logo=ubuntu&logoColor=white)
![.NET](https://img.shields.io/badge/.NET-9.0-512BD4?logo=dotnet&logoColor=white)
![PicoGK](https://img.shields.io/badge/PicoGK-1.7-blue)
![License](https://img.shields.io/badge/License-Apache%202.0-green)

<!-- Add your demo screenshot here -->
<!-- ![PicoGK Vases on Linux](docs/demo-vases.png) -->

---

## What This Is

[PicoGK](https://github.com/leap71/PicoGK) is the compact geometry kernel by [LEAP 71](https://leap71.com) for Computational Engineering Models (CEMs). It officially supports Windows and macOS. **This repo adds full Linux support** — including the native C++ runtime, GPU viewer, Docker environment, and setup scripts.

Use it as a **git submodule** in any PicoGK-based project to get Linux support with zero friction.

## Quick Start

### Option A: Native (Ubuntu/Debian)

```bash
# Clone your PicoGK project with this submodule
git clone --recursive https://github.com/YOUR_USER/YOUR_PROJECT.git
cd YOUR_PROJECT

# Run the setup script — installs deps, builds native lib, installs .NET
./PicoGK-Linux/scripts/setup.sh

# Run your project
dotnet run
```

### Option B: Docker (any Linux with NVIDIA GPU)

```bash
# Build the environment image
cd PicoGK-Linux
docker build -t picogk-linux .

# Run with GPU + display forwarding
docker run --rm --gpus all \
  -e DISPLAY=$DISPLAY \
  -v /tmp/.X11-unix:/tmp/.X11-unix \
  -v $(cd .. && pwd):/workspace \
  picogk-linux
```

Or use `docker compose`:

```bash
cd PicoGK-Linux
docker compose up --build
```

## Adding to Your Project

```bash
# Add as a submodule
git submodule add https://github.com/YOUR_USER/PicoGK-Linux.git PicoGK-Linux
git submodule update --init --recursive
```

Then add to your `.csproj`:

```xml
<!-- Copy native PicoGK library to output -->
<ItemGroup Condition="$([MSBuild]::IsOSPlatform('Linux'))">
  <None Include="PicoGK-Linux/PicoGKRuntime/build/lib/picogk.so"
        CopyToOutputDirectory="PreserveNewest"
        Link="libpicogk.1.7.so" />
</ItemGroup>

<!-- Create the symlink .NET's DllImport expects -->
<Target Name="CreatePicoGKSymlink" AfterTargets="Build"
        Condition="$([MSBuild]::IsOSPlatform('Linux'))">
  <Exec Command="ln -sf libpicogk.1.7.so $(OutputPath)picogk.1.7.so" />
</Target>
```

## What Gets Built

| Component | Source | Output |
|-----------|--------|--------|
| **PicoGKRuntime** | C++ / CMake / OpenVDB / GLFW | `picogk.so` → `libpicogk.1.7.so` |
| **c-blosc** | Built from source (OpenVDB dep) | `/usr/local/lib/libblosc.a` |
| **.NET 9 SDK** | Microsoft install script | `dotnet` CLI |

## Requirements

- **GPU**: NVIDIA with proprietary drivers (for the OpenGL viewer)
- **OS**: Ubuntu 24.04+ (native) or any Linux with Docker + NVIDIA Container Toolkit
- **Display**: X11 or Wayland (for the viewer window)

## Repo Structure

```
PicoGK-Linux/
├── Dockerfile              # Environment image with all deps
├── docker-compose.yml      # GPU-enabled compose config
├── scripts/
│   ├── setup.sh            # Host-side setup (no Docker)
│   └── docker-entrypoint.sh
├── PicoGKRuntime/          # Submodule: C++ native library source
│   ├── GLFW/               # Nested submodule
│   └── openvdb/            # Nested submodule
└── docs/
    └── demo-vases.png      # Demo screenshot
```

## Known Issues

- **EGL warnings**: `libEGL warning: failed to get driver name for fd -1` — benign on WSL2/NVIDIA. Mesa software fallback fails but NVIDIA handles GL rendering.
- **WSL2 viewer**: The GLFW window may lack a proper close button on WSL2. Set `bEndAppWithTask = true` in `Library.Go()` if you want auto-close.

## Credits

- [LEAP 71](https://leap71.com) — PicoGK, ShapeKernel, LatticeLibrary
- [PicoGK](https://github.com/leap71/PicoGK) — The compact geometry kernel
- [PicoGKRuntime](https://github.com/leap71/PicoGKRuntime) — C++ native runtime

## License

<!-- Update with your chosen license -->
Apache 2.0 — see [LICENSE](LICENSE) for details.
