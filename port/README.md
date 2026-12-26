## Notes

Thanks to halpz and the [re3](https://github.com/halpz/re3) project, [Nosro1](https://github.com/nosro1/re3) for porting it, and Orson for the original PortMaster port.

The Vulkan renderer is [librw-vulkan](https://github.com/Polarrrris/librw-vulkan). On devices with a Vulkan driver the game uses it (`reVC_vk`), otherwise it falls back to OpenGL ES (`reVC`). With Vulkan the game logic runs at 30 Hz and the frames in between are interpolated, up to the screen's refresh rate; the OpenGL builds are locked to 30 fps. The first launch is slower while shaders and textures are cached in `ports/gtavc/vkcache`.

On a handheld with two built-in panels and a Vulkan driver, the second one shows the map and the weapons and turns the camera by touch.

## Installation

1. Copy the image of your own American PS2 disc (SLUS-20552, v4.00) into `roms/ports/gtavc/`: an `.iso` (3.8 GB) or a `.chd` (about 1.7 GB), with any file name.
2. Start "Grand Theft Auto Vice City" from Ports. The first start makes the game's files from the image, which takes some minutes and needs 2.6 GB more. Then the game starts, and you can delete the image.

If the card has no room for both, run `ps2import DISC.iso NEW_FOLDER` of [reVC-Vulkan](https://github.com/Polarrrris/reVC-Vulkan#readme) on a Linux PC and copy the contents of the folder it makes into `gtavc/`.

**With the PC version:** instead of step 1, copy all files of the classic version (2003, not the Definitive Edition) into `gtavc/`.

The PS2 version needs the Vulkan build.

If needed, readjust analog sticks sensitivity/deadzone by changing
[Left,Right]StickSens[X,Y] or [Left,Right]StickDeadzone values in reVC.ini.
