# First steps

1. Choose a collage layout from the main menu.
2. Start a capture session. A live preview appears; use the shutter control to begin the countdown.
3. Review each captured photo. Keep it or discard it, and optionally apply an effect.
4. Continue capturing until the collage is complete, then print it if desired.
5. Open the Gallery from the main screen to view or print saved photos and collages again.

During capture, open the Snapshot Settings side panel to control the flash, preview light, and countdown. Background replacement can be enabled there using AI segmentation or green-screen chroma key; for chroma key, adjust the key color and select a replacement background. If the side panel is missing, re-enable Snapshot Settings from the Main Menu settings.

Available neural-network runtimes include ONNX (CPU), NCNN (optimized for ARM devices), and RKNN (Rockchip NPU acceleration on compatible RK3566 boards). RKNN is shown when the application build and platform support it.

After capture, selectable effects include Black & White, Greyscale, Posterize, Fish Eye, Pop Art, Sepia, Vignette, and color seeker effects. A collage template can set an effect preset or disable effect selection for an image.

The Gallery has separate **Photos** and **Collages** views, with the newest items shown first. Select an item to inspect it; the print control is available when printing and printing from the Gallery are enabled.

The settings menu is opened from the main screen and is also accessible from the capture side panel. When password protection is enabled, the default PIN is `0815`; change it in the application configuration for your installation.

Settings are also available from the side panel during photo capture. If that panel is missing, it has been disabled in the Main Menu settings; re-enable Snapshot Settings there. The `disableSnapshotSettingsPane` configuration value must be `false` for the panel to appear.

For a video walkthrough, see the [Photobooth demonstration](https://youtu.be/yZxKuiFJEoE).