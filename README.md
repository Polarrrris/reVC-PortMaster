# reVC-vulkan

reVC (GTA: Vice City, from [nosro1/re3](https://github.com/nosro1/re3) branch `miami-sdl2`) built with the
librw Vulkan backend from [librw-vulkan](https://github.com/Polarrrris/librw-vulkan), packaged as a
PortMaster port. Tested on the R36S (Mali-G31, dArkOS).

No game data is included. You need your own disc of the American PS2 version, or the files of the classic PC version.

## Install

1. Download `gtavc.zip` from [Releases](../../releases) and unzip it into `roms/ports/`, or install it with PortMaster through the [PortMaster-Ports](https://github.com/Polarrrris/PortMaster-Ports) source.
2. Copy the image of your own American PS2 disc (SLUS-20552, v4.00) into `roms/ports/gtavc/`: an `.iso` (3.8 GB) or a `.chd` (about 1.7 GB), with any file name.
3. Start "Grand Theft Auto Vice City" from Ports. The first start makes the game's files from the image, which takes some minutes and needs 2.6 GB more. Then the game starts, and you can delete the image.

If the card has no room for both, run `ps2import DISC.iso NEW_FOLDER` of [reVC-Vulkan](https://github.com/Polarrrris/reVC-Vulkan#readme) on a Linux PC and copy the contents of the folder it makes into `gtavc/`.

**With the PC version:** instead of step 2, copy all files of the classic version (2003, not the Definitive Edition) into `gtavc/`.

The PS2 version needs the Vulkan build, see below.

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

## Two screens

On a handheld with two built-in panels, `reVC_vk` shows the map, the weapons and the player's state on the second one.
Touch it to choose a weapon, to open the big map (two fingers zoom) or the pause menu, and drag on the map to turn the
camera. The upper picture is then free of the map and the counters. It needs a system with a Vulkan driver whose SDL sees
both panels as displays; everywhere else nothing changes. It is new and was only tested on a PC with a simulated second
display so far (the touch part also on a handheld), reports are welcome.

Environment variables, for the launcher:

- `RW_VK_SECOND_SCREEN=0` turns it off.
- `SECOND_SCREEN_TOUCH=/dev/input/eventN` picks the touch screen, by default the first one.
- `SECOND_SCREEN_TOUCH_MAP`: `s` swaps the axes, `x` and `y` turn them round, for example `sx`.

The first launch builds the Vulkan pipeline and texture caches in `gtavc/vkcache`, so the first minutes
stutter more.

`port/` has the port's files in the PortMaster repository layout. The game binaries and `reVC-data` are only
in the release zip.

## Build from source

The complete source of `reVC_vk` is in [reVC-Vulkan](https://github.com/Polarrrris/reVC-Vulkan): the game,
the Vulkan backend, the interpolation and the fixes. This repository only holds the port's files. The second
screen is only in this port: `ci/second-screen.patch` for reVC-Vulkan and `ci/librw-second-screen.patch` for its `vendor/librw`,
which `ci/build.sh` applies.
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
