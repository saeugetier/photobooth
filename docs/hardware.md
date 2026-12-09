# Hardware and GPIO

## Cameras

| Backend | Camera types | Notes |
| --- | --- | --- |
| V4L2 | USB webcams and capture cards | Standard Linux video interface |
| libcamera | Raspberry Pi Camera Modules | Modules v1, v2, v3, and HQ are supported |
| GPhoto2 | DSLR and mirrorless cameras | Check the [libgphoto2 camera list](http://www.gphoto.org/proj/libgphoto2/support.php) |

Tested cameras include USB webcams, Raspberry Pi Camera Modules v2/v3, and Canon EOS 450D. Nikon cameras have not been tested.

## Printers and display

Standard inkjet and laser printers are supported through CUPS. The tested Canon Selphy CP910 connects over Wi-Fi using [go-selphy-cp](https://github.com/saeugetier/go-selphy-cp). A fake-printer backend is available for testing, and printing can be disabled in the application settings.

A touchscreen connected over HDMI is recommended. An I2C real-time clock is useful on Raspberry Pi systems for photo timestamps.

## Neural-network acceleration

Background removal can use ONNX, NCNN, or RKNN. On compatible RK3566 single-board computers, the RKNN runtime can accelerate inference with the board's Rockchip NPU. The RKNN option is available only in builds that include RKNN support and when the application detects a compatible platform.

Select the runtime in the application's neural-network settings. On RK3566, choose **RKNN Runtime** to use the NPU; model and runtime availability depend on the build and installed board support.

## GPIO lighting

GPIO control uses libgpiod and is disabled by default. Enable it from **Settings → GPIO**. The application uses one digital output for LED driver enable and a second line for software PWM brightness control.

| Board preset | GPIO chip | Enable line | Brightness line |
| --- | --- | ---: | ---: |
| Raspberry Pi 3/4/5 | `/dev/gpiochip0` | 23 (header pin 16) | 18 (header pin 12) |
| Orange Pi 3B (RK3566) | `/dev/gpiochip3` | 13 | 14 |

The Orange Pi line values are defaults only. Check the board pinout and the line names shown in the settings menu before wiring. Use a suitable LED driver; do not connect a high-power LED directly to a GPIO pin. For active-low brightness inputs, enable **Invert PWM**.

The **PWM Frequency** setting defaults to 1000 Hz. Higher frequencies can make dimming smoother but use more CPU; 500–2000 Hz is a typical range for LED drivers.

### Device permissions

The project provides udev rules and an installer under `udev/`. On a supported system, run:

```bash
cd udev/
sudo ./install-gpio-rules.sh
```

Log out and back in (or reboot) after installation so the group membership change takes effect. For Flatpak, the app manifest requests `--device=all`, but host udev permissions are still required.

The settings menu also supports a camera wake-up GPIO pulse for GPhoto2 cameras that sleep. Configure its line and pulse duration under **Settings → GPIO**.

## Housing

The enclosure and electronics are documented in the separate [photobooth_hardware repository](https://github.com/saeugetier/photobooth_hardware). The example housing uses 8 mm plywood panels cut with a laser; the panel layout was generated with [boxes.py](https://www.festi.info/boxes.py/).