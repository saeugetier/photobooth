# Build from source

The application uses Qt Quick and is built with qmake. The primary distribution is Flatpak; native builds require the matching development libraries for the enabled camera and printer backends.

## Requirements

- Qt 6.5 or newer, including qmake and the QML, Quick, Multimedia, XML, SVG, and PrintSupport modules
- A C++17 compiler and `make`
- pkg-config, OpenCV, libcamera, and libgpiod development files
- libgphoto2 development files

The repository includes ONNX Runtime and NCNN libraries under `libs/`. Camera backends depend on the corresponding host libraries being available at build time.

## Build

From the repository root:

```bash
mkdir -p build
cd build
qmake6 ../qtbooth.pro
make -j"$(nproc)"
```

If your distribution names the Qt 6 qmake executable `qmake`, use that command instead. The project file links to the repository's bundled inference libraries.

For reproducible packaging with the project's declared dependencies, use the Flatpak manifest at `io.github.saeugetier.photobooth.json` and the Flatpak Builder workflow documented by Flathub.

## Build the documentation

Install the documentation dependencies and serve the site locally:

```bash
python3 -m pip install -r requirements-docs.txt
zensical serve
```

To validate and generate the static site:

```bash
zensical build
```

## Publish on GitHub Pages

The `Publish Pages` workflow builds the Jekyll site from `docs/` and adds the Zensical output below `/manual/`. The Jekyll homepage remains at the site root.

In the repository settings, set **Pages → Build and deployment → Source** to **GitHub Actions**. The workflow publishes automatically when a commit reaches `develop`.