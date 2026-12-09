# Installation

## Install from Flathub

Flatpak is the recommended distribution method and is available on most Linux distributions. Install and launch the application with:

```bash
flatpak install flathub io.github.saeugetier.photobooth
flatpak run io.github.saeugetier.photobooth
```

You can also launch Photobooth from your desktop's application menu.

## Raspberry Pi camera setup

For a Raspberry Pi Camera Module, check that the camera is enabled in `/boot/firmware/config.txt`. The overlay depends on the camera sensor:

```ini
# Camera Module 3
dtoverlay=imx708

# Camera Module 2
dtoverlay=imx219

# Camera Module 1
dtoverlay=ov5647
```

Reboot after changing the configuration, then install and launch Photobooth as described above. Camera availability depends on the Raspberry Pi OS and libcamera versions installed on the host.

Photobooth has been tested on x86_64 PCs, Raspberry Pi 3B/4/5, and Orange Pi 3B (RK3566). A Raspberry Pi 5 is recommended for neural-network background removal.

For a native build, see [Build from source](development.md).