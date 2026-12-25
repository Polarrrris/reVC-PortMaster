#!/usr/bin/env bash
# build.sh SOURCES OUT: builds reVC_vk on aarch64 Debian 13 (the packages of packages.txt) and packs OUT/gtavc.zip. The other
# programs, their libraries and reVC-data are those of the official port, out of release v1.6.
# SOURCES holds the checkouts of reVC-Vulkan and PortMaster-Ports. Used by .github/workflows/build.yml.
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
sources=$(realpath "$1") out=$(realpath "$2")
export PORTS=$sources/PortMaster-Ports JOBS; JOBS=$(nproc)
# The compiler and flags of the releases: for the Cortex-A35 of the R36S, and no a * b + c in one step, which rounds
# differently from the PC game and changes how it plays
flags="-mcpu=cortex-a35 -ffp-contract=off"
CC="clang $flags" CXX="clang++ $flags" "$sources/reVC-Vulkan/build.sh" "$PWD/build" ON
program=$PWD/build/src/reVC import=$sources/reVC-Vulkan/utils/ps2import/ps2import.cpp
"$PORTS/tools/check-program.sh" "$program"
strip -o "$out/reVC_vk" "$program"
curl -fsSL -o last.zip https://github.com/Polarrrris/reVC-PortMaster/releases/download/v1.6/gtavc.zip
echo "b13f61c43b1f361c5fec4c82b99bbfef0bae4047c2b50f82700ef585078facb3  last.zip" | sha256sum -c -
CXX=g++ "$here/pack.sh" last.zip "$import" "$out/reVC_vk"
rm "$out/reVC_vk"; mv "$here/gtavc.zip" "$out/"
