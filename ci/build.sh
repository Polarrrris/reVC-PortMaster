#!/usr/bin/env bash
# build.sh SOURCES OUT: builds reVC_vk on aarch64 Debian 13 (the packages of packages.txt) and packs OUT/gtavc.zip. The other
# programs, their libraries and reVC-data are those of the official port, out of release v1.6.
# SOURCES holds the checkouts of reVC-Vulkan and PortMaster-Ports. Used by .github/workflows/build.yml.
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
sources=$(realpath "$1") out=$(realpath "$2")
export PORTS=$sources/PortMaster-Ports JOBS; JOBS=$(nproc)
# The compiler of the releases, with the same flags: the PC game's, nothing for one processor
CC=clang CXX=clang++ "$sources/reVC-Vulkan/build.sh" "$PWD/build" ON
program=$PWD/build/src/reVC import=$sources/reVC-Vulkan/utils/ps2import/ps2import.cpp
# The second screen is only in this port: added to the tested sources, then built again
source=$sources/reVC-Vulkan
git -C "$source" apply "$here/ci/second-screen.patch"
git -C "$source/vendor/librw" apply "$here/ci/librw-second-screen.patch"
cmake "$PWD/build"
cmake --build "$PWD/build" --parallel "$JOBS" --target reVC
"$PORTS/tools/check-program.sh" "$program"
strip -o "$out/reVC_vk" "$program"
curl -fsSL -o last.zip https://github.com/Polarrrris/reVC-PortMaster/releases/download/v1.6/gtavc.zip
echo "b13f61c43b1f361c5fec4c82b99bbfef0bae4047c2b50f82700ef585078facb3  last.zip" | sha256sum -c -
CXX=g++ "$here/pack.sh" last.zip "$import" "$out/reVC_vk"
rm "$out/reVC_vk"; mv "$here/gtavc.zip" "$out/"
