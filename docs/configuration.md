# Configuration

The application settings are stored in `qtbooth.conf`:

```text
# Native build
~/.config/saeugetier/qtbooth.conf

# Flatpak
~/.var/app/io.github.saeugetier.photobooth/config/saeugetier/qtbooth.conf
```

Configure the application through its internal **Settings** menu whenever possible; it saves the corresponding values to this file automatically. Use this reference when you need to inspect or manually correct the configuration. The file uses Qt's INI-style format, grouped under `[Application]` and `[Camera]`, and Boolean values are written as `true` or `false`. URL and path values can be serialized by Qt as `@Variant(...)`; change those through the application UI instead of editing the encoded value by hand.

Open the Settings menu from the **Main Menu** or from the side panel during photo capture. If the capture side panel is unavailable, it has been disabled in the application settings. Re-enable the Snapshot Settings panel from the Main Menu; the corresponding `disableSnapshotSettingsPane` value must be `false`.

The Settings menu can enable or disable PIN protection, but it does not currently provide a PIN-change control. To change the PIN, update the `password` value manually. Treat the configuration file as sensitive and do not share it.

## Photo management and system actions

The **Photos** tab in Settings lets you choose the photo directory (`foldername`), copy saved JPEG photos and collages to a mounted removable drive or another directory, and delete images. Existing files with the same names at the copy destination are replaced. **Delete all photos** requires a five-second hold and removes matching image files from the active photo directory and its `collage` subdirectory; use it carefully.

The **System** tab provides language and window-mode selection, template import from a removable drive, and controls to shut down, restart, or exit the application. Template files and their import location are described in [Collage templates](templates.md).

## `[Application]`

| Key | Meaning and accepted values |
| --- | --- |
| `cameraMirrored` | Mirrors the live camera preview. Boolean. |
| `cameraName` | Name of the selected camera as reported by its backend. An empty or unavailable name falls back to the first available camera. |
| `cameraOrientation` | Camera rotation in degrees: `0`, `90`, `180`, or `270`. |
| `disableEffectPopup` | Hides the effect-selection popup after a capture. Boolean; `false` keeps it available. |
| `disableSnapshotSettingsPane` | Hides the expandable snapshot-settings panel. Boolean. |
| `enableSettingsPassword` | Enables the PIN prompt for the settings menu. Boolean. |
| `foldername` | Directory used to store captured photos and generated collages. Usually a local file URL. |
| `gpioBoardPreset` | GPIO preset: `rpi`, `orangepi3b`, or `custom`. Presets fill the matching chip and line defaults. |
| `gpioCameraWakeupDelayMs` | Duration of the camera wake-up pulse in milliseconds. The UI accepts `0` to `5000` in steps of `10`. |
| `gpioCameraWakeupEnabled` | Enables the GPIO wake-up pulse before initializing a GPhoto2 camera. Boolean. |
| `gpioCameraWakeupLine` | GPIO line offset used for the camera wake-up pulse. It must exist on the selected chip. |
| `gpioChip` | GPIO character device, for example `/dev/gpiochip0`. |
| `gpioEnabled` | Master switch for GPIO lighting and camera wake-up. Boolean. |
| `gpioInvertPwm` | Inverts the brightness PWM duty cycle for active-low LED drivers. Boolean. |
| `gpioLedBrightnessLine` | GPIO line offset used for LED brightness PWM. |
| `gpioLedEnableLine` | GPIO line offset used to switch the LED driver on or off. |
| `gpioPwmFrequency` | Software PWM frequency in hertz. The UI accepts `100` to `10000` in steps of `100`. |
| `language` | Translation language code, such as `en` or `de`, when that translation is included in the application. |
| `multiplePrints` | Allows printing multiple copies. Boolean. |
| `neuralNetworkRuntime` | Background-removal runtime: `ONNX`, `NCNN`, or `NCNN_LOW_RES`; `RKNN` is available only in builds with RKNN support on compatible hardware. |
| `password` | PIN used for the settings menu when `enableSettingsPassword` is enabled. The default PIN for a new configuration is `0815`. Treat this file as sensitive and do not share it. |
| `printEnable` | Enables printing and printable collage layouts. Boolean. |
| `printFromGallery` | Allows printing saved photos and collages from the Gallery. Boolean. |
| `printerName` | Name of the printer selected from the printers available to the system. |
| `windowMode` | Qt window state: `2` for maximized window or `4` for fullscreen. |

`logoPath` and `logoSize` can appear in older configuration files, but are not read by the current application code and have no effect.

For board-specific GPIO chip and line assignments, see [Hardware and GPIO](hardware.md).

## `[Camera]`

| Key | Meaning and accepted values |
| --- | --- |
| `backgroundFilterEnabled` | Enables background replacement during capture. Boolean. |
| `backgroundImage` | Image URL used as the replacement background. |
| `chromaKeyColor` | Chroma-key color position from `0.0` (green) to `1.0` (blue). |
| `chromaKeyEnabled` | Selects chroma key when the background filter is enabled; `false` selects neural-network segmentation. Boolean. |
| `countdown` | Shutter countdown in seconds. The settings control accepts `3` to `15`. |
| `flashBrightness` | Flash-light brightness from `0.0` to `1.0`. |
| `flashEnabled` | Enables the flash output. Boolean. |
| `viewFinderBrightness` | Preview-light brightness from `0.0` to `1.0`. |

Prefer changing camera, printer, GPIO, and capture options through the application settings menu. Paths, camera names, and GPIO line offsets depend on the machine.

## Collage assets

Collage assets are stored in:

```text
~/.local/share/saeugetier/qtbooth/
```

This directory contains `Collages.xml`, backgrounds, borders, and other template images. Templates can be imported from USB storage: files ending in `xml`, `jpg`, `png`, or `svg` inside a USB `layout` directory are copied into the local template directory.

See [Collage templates](templates.md) for the XML structure and an example.