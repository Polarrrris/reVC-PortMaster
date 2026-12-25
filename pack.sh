#!/bin/bash
# pack.sh LAST.zip PS2IMPORT.cpp [PROGRAM]: gtavc.zip for a release, from the last release's gtavc.zip, with the files of port/ and
# the import tool of reVC-Vulkan (utils/ps2import/ps2import.cpp). PROGRAM: a new reVC_vk, stripped.
# PORTS (default: beside this repository) is a checkout of https://github.com/Polarrrris/PortMaster-Ports
set -e
here=$(cd "$(dirname "$0")" && pwd)
last=$(realpath "$1") import=$(realpath "$2") program=${3:+$(realpath "$3")}
stage=$(mktemp -d)
unzip -q "$last" -d "$stage"
cp "$here/port/Grand Theft Auto Vice City.sh" "$stage/"
cp -r "$here/port/gtavc/." "$stage/gtavc/"
cp "$here"/port/{port.json,gameinfo.xml,screenshot.jpg,cover.png} "$stage/gtavc/"
cp "$here/port/README.md" "$stage/gtavc/gtavc.md"
[ -z "$program" ] || cp "$program" "$stage/gtavc/reVC_vk"
"${PORTS:-$here/../PortMaster-Ports}/disc/add.sh" "$stage/gtavc" "$import"
rm -f "$here/gtavc.zip"
(cd "$stage" && zip -qr9 -X "$here/gtavc.zip" .)
rm -r "$stage"
ls -l "$here/gtavc.zip"
