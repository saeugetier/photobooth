# Build from source

The application uses Qt Quick and is built with qmake. The primary distribution is Flatpak; native builds require the matching development libraries for the enabled camera and printer backends.

## Requirements

- Qt 6.8 or newer, including qmake and the QML, Quick, Multimedia, XML, SVG, and PrintSupport modules
- A C++17 compiler and `make`
- pkg-config, OpenCV, libcamera, and libgpiod development files
- libgphoto2 development files

The repository includes ONNX Runtime and NCNN libraries under `libs/`. Camera backends depend on the corresponding host libraries being available at build time.

## Prepare bundled libraries

Run the preparation script from the repository root:

```bash
bash prepare_libs.sh
```

The script downloads the prebuilt ONNX Runtime version recorded in `libs/onnxruntime/VERSION_NUMBER` for the host architecture, builds NCNN from the tag matching the existing `libs/ncnn` library, and builds libgpiod 2.2.1 and libcamera v0.6.0. Sources, build directories, and installation outputs remain under `libs/`. Install the required host build tools and development dependencies first; the script does not use `sudo` or install system packages.

## Install development models

Background-removal models are distributed separately in the [photobooth-model-zoo Releases](https://github.com/saeugetier/photobooth-model-zoo/releases). Download the release export asset, such as `yolo-models-v0.3.2.tar.gz`; do not use the GitHub "Source code" archive. The export contains the model files at its top level. Extract them into the repository's `models/` directory:

```bash
cd ~/source/photobooth
mkdir -p models
tar -xzf ~/Downloads/yolo-models-v0.3.2.tar.gz -C models
```

The export includes `coco.names`, ONNX models, NCNN model directories, and RKNN models. Keep their names and subdirectory structure unchanged; the application expects names such as `yolo11n-seg_onnx.onnx`, `yolo11n-seg_ncnn_model/`, and `yolo11n-seg_rknn_model/`.

Set `XDG_DATA_HOME` to the repository root before launching the development build:

```bash
cd ~/source/photobooth
export XDG_DATA_HOME="$PWD"
./build/qtbooth
```

Qt then searches `$XDG_DATA_HOME/models` as its generic data location, as well as `$XDG_DATA_HOME/saeugetier/qtbooth/models` as the application-specific data location. The model loader checks both locations. If launching from Qt Creator, add the same `XDG_DATA_HOME` value to the run configuration's environment.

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

