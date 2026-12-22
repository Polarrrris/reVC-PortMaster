#!/bin/bash
# Built from https://github.com/nosro1/re3 (branch miami-sdl2)
# reVC_vk: librw with a Vulkan renderer, https://github.com/Polarrrris/librw-vulkan

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

source $controlfolder/control.txt
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

GAMEDIR="/$directory/ports/gtavc"
cd "$GAMEDIR"

> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

if [ ! -d "$GAMEDIR/data" ]; then
  pm_message "Missing game files. Copy original game files to ports/gtavc."
  sleep 5
  pm_finish
  exit 1
fi

# reVC files overwrite some of the game's, so they are installed after the game files
if [ -d "$GAMEDIR/reVC-data" ]; then
  cp -rf "$GAMEDIR/reVC-data"/* "$GAMEDIR" && rm -rf "$GAMEDIR/reVC-data"
fi

chmod +x reVC reVC_gl reVC_vk
$ESUDO chmod 666 /dev/uinput
export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"

if glxinfo 2>/dev/null | grep -q "OpenGL version string"; then
  sed -i "/JoystickName/c\JoystickName = $(cat /sys/class/input/js0/device/name)" reVC.ini
  sed -i 's/^FrameLimiter=.*/FrameLimiter=1/' reVC.ini  # 30 fps
  $GPTOKEYB "reVC_gl" &
  pm_platform_helper "$GAMEDIR/reVC_gl"
  ./reVC_gl
  pm_finish
  exit
fi

export LD_LIBRARY_PATH="$GAMEDIR/libs:$LD_LIBRARY_PATH"

# Vulkan: 30 Hz game logic with interpolated frames, paced by vsync. Needs the frame limiter off.
VS=$(sed -n 's/^VSync=//p' reVC.ini)
sed -i -e 's/^FrameLimiter=.*/FrameLimiter=0/' -e 's/^VSync=.*/VSync=1/' reVC.ini

$GPTOKEYB "reVC_vk" &
pm_platform_helper "$GAMEDIR/reVC_vk"
START=$SECONDS
./reVC_vk
# no usable Vulkan driver: reVC_vk fails at startup, fall back to OpenGL ES
if [ $? -ne 0 ] && [ $((SECONDS - START)) -lt 10 ]; then
  pm_gptokeyb_finish
  sed -i -e "s/^FrameLimiter=.*/FrameLimiter=1/" -e "s/^VSync=.*/VSync=$VS/" reVC.ini
  $GPTOKEYB "reVC" &
  ./reVC
fi

pm_finish
