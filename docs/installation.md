# Installation

## Install from Flathub

Flatpak is the recommended distribution method. First install Flatpak and add Flathub, then install Photobooth.

### Debian or Ubuntu PC

On Debian 10 or later, or Ubuntu 18.10 or later, open a terminal and run:

```bash
sudo apt update
sudo apt install flatpak
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install flathub io.github.saeugetier.photobooth
flatpak run io.github.saeugetier.photobooth
```

You can also launch Photobooth from your desktop's application menu.

### Raspberry Pi or Orange Pi 3B SBC

On Raspberry Pi, use the official 64-bit [Raspberry Pi OS](https://www.raspberrypi.com/software/). On Orange Pi 3B, use a 64-bit Debian- or Ubuntu-based image. Both provide the `aarch64` platform required by the Flathub build. On either system, run:

```bash
sudo apt update
sudo apt install flatpak
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install flathub io.github.saeugetier.photobooth
flatpak run io.github.saeugetier.photobooth
```

After installation, Photobooth is also available from the desktop application menu. For Raspberry Pi camera setup, see the next section. On other distributions, follow that distribution's Flatpak setup instructions before adding Flathub.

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