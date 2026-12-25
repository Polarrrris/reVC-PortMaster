# reVC-vulkan

reVC (GTA: Vice City, from [nosro1/re3](https://github.com/nosro1/re3) branch `miami-sdl2`) built with the
librw Vulkan backend from [librw-vulkan](https://github.com/Polarrrris/librw-vulkan), packaged as a
PortMaster port. Tested on the R36S (Mali-G31, dArkOS).

No game data is included. You need the files of the classic PC version (2003, not the Definitive Edition, 2021).
Or your disc of the US PS2 version: [reVC-Vulkan](https://github.com/Polarrrris/reVC-Vulkan#readme)'s `ps2import` makes a game folder
from its image on a Linux PC. Copy that folder's contents instead of the PC files. It needs the Vulkan build.

## Install

1. Download `gtavc.zip` from [Releases](../../releases) and unzip it into `roms/ports/`.
2. Copy all files from the original game into `roms/ports/gtavc/`.
3. Start "Grand Theft Auto Vice City" from Ports.

The package is the official PortMaster port
([PortMaster-MV-New `ports/gtavc`](https://github.com/PortsMaster-MV/PortMaster-MV-New/tree/main/ports/gtavc))
with these changes:

- `gtavc/reVC_vk` is the Vulkan build. The official `reVC` (OpenGL ES) and `reVC_gl` (desktop GL) stay.
- The launcher runs `reVC_vk` with vsync. The game logic stays at 30 Hz and the frames in between are
  interpolated, up to the screen's refresh rate (60 Hz on the R36S). Cutscenes, menus and replays are not
  interpolated. **Options > Graphics Setup** has the frame rate (30 turns the interpolation off), PS2 Graphics and
  PS2 Alpha Test, which keeps the soft edges of plants from hiding what is behind them. If `reVC_vk` can't start (no Vulkan driver, or glibc older than 2.38), it falls back to `reVC`.
  Devices with desktop GL use `reVC_gl`, as before. Both OpenGL builds are locked to 30 fps.
- Your settings (`gtavc/reVC.ini`) are kept when you update. The first launch makes them from `reVC.ini.default`.
- `gtavc/licenses/` holds the licenses of the libraries built into `reVC_vk`.

The first launch builds the Vulkan pipeline and texture caches in `gtavc/vkcache`, so the first minutes
stutter more.

`port/` has the port's files in the PortMaster repository layout. The game binaries and `reVC-data` are only
in the release zip.

## Build from source

The complete source of `reVC_vk` is in [reVC-Vulkan](https://github.com/Polarrrris/reVC-Vulkan): the game,
the Vulkan backend, the interpolation and the fixes. This repository only holds the port's files.
Follow the guide there for a PC build. For aarch64, cross-compile it with a toolchain file and a Debian 13
sysroot (SDL2, Vulkan, OpenAL, mpg123):

```sh
git clone https://github.com/Polarrrris/reVC-Vulkan.git
git -C reVC-Vulkan submodule update --init --depth=1 vendor/librw
cmake -S reVC-Vulkan -B build-a64 -DCMAKE_TOOLCHAIN_FILE=/path/to/aarch64.cmake -DCMAKE_BUILD_TYPE=RelWithDebInfo \
  -DCMAKE_C_FLAGS="-fno-strict-aliasing -fwrapv" \
  -DCMAKE_CXX_FLAGS="-fno-strict-aliasing -fwrapv -fno-delete-null-pointer-checks" \
  -DLIBRW_PLATFORM=GL3 -DLIBRW_GL3_GFXLIB=SDL2 -DLIBRW_GL3_VULKAN=ON \
  -DLIBRW_TOOLS=OFF -DLIBRW_INSTALL=OFF -DREVC_INSTALL=OFF -DREVC_FIXED30=ON
cmake --build build-a64 -j --target reVC
```

The `-f` flags are needed with newer compilers, or the game scripts break.
