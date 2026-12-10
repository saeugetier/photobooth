#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
LIBS_DIR="$SCRIPT_DIR/libs"
BUILD_DIR="$LIBS_DIR/build"
SOURCES_DIR="$LIBS_DIR/sources"
GPIOD_VERSION="2.2.1"
LIBCAMERA_TAG="v0.6.0"
NCNN_DEFAULT_VERSION="20250503"
JOBS="${JOBS:-$(getconf _NPROCESSORS_ONLN 2>/dev/null || printf '1')}"
TEMP_DIR=""

usage() {
    cat <<'EOF'
Usage: bash prepare_libs.sh

Prepare the bundled dependencies under libs/:
  ONNX Runtime  (download matching release for x86_64 or aarch64)
  NCNN          (build tag from the existing libs/ncnn installation)
  libgpiod      (build version 2.2.1)
  libcamera     (build the existing v0.6.0 source checkout)

Set JOBS=N to control parallel build jobs. Required native build tools and
development dependencies must already be installed on the host.
EOF
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
    usage
    exit 0
fi

if [[ $# -gt 0 ]]; then
    usage >&2
    exit 2
fi

die() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

require_command() {
    command -v "$1" >/dev/null 2>&1 || die "Required command not found: $1"
}

cleanup() {
    if [[ -n "$TEMP_DIR" && -d "$TEMP_DIR" ]]; then
        rm -rf -- "$TEMP_DIR"
    fi
}
trap cleanup EXIT

for command in curl tar git cmake ninja meson make pkg-config; do
    require_command "$command"
done

mkdir -p "$BUILD_DIR" "$SOURCES_DIR"
TEMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/photobooth-libs.XXXXXX")"

detect_onnx_arch() {
    case "$(uname -m)" in
        x86_64)
            printf 'linux-x64\n'
            ;;
        aarch64|arm64)
            printf 'linux-aarch64\n'
            ;;
        *)
            die "ONNX Runtime 1.21.0 has no configured binary for $(uname -m)"
            ;;
    esac
}

prepare_onnx() {
    local target_dir="$LIBS_DIR/onnxruntime"
    local version_file="$target_dir/VERSION_NUMBER"
    local arch_file="$target_dir/.prepared-architecture"
    local version="1.21.0"
    local arch archive_name archive_url extract_dir

    if [[ -s "$version_file" ]]; then
        version="$(tr -d '[:space:]' < "$version_file")"
    fi
    arch="$(detect_onnx_arch)"

    if [[ -f "$arch_file" && "$(<"$arch_file")" == "$arch" && \
          -f "$target_dir/lib/libonnxruntime.so" ]]; then
        printf 'ONNX Runtime %s (%s) is already present.\n' "$version" "$arch"
        return
    fi

    archive_name="onnxruntime-${arch}-${version}.tgz"
    archive_url="https://github.com/microsoft/onnxruntime/releases/download/v${version}/${archive_name}"
    extract_dir="$TEMP_DIR/onnxruntime"
    mkdir -p "$extract_dir" "$target_dir/include" "$target_dir/lib"

    printf 'Downloading ONNX Runtime %s for %s...\n' "$version" "$arch"
    curl --fail --location --proto '=https' --proto-redir '=https' --retry 3 --output "$TEMP_DIR/$archive_name" "$archive_url"
    tar -xzf "$TEMP_DIR/$archive_name" -C "$extract_dir" --strip-components=1

    [[ -f "$extract_dir/include/onnxruntime_c_api.h" ]] || die "ONNX Runtime archive is missing its headers"
    [[ -f "$extract_dir/lib/libonnxruntime.so" ]] || die "ONNX Runtime archive is missing libonnxruntime.so"

    cp -a "$extract_dir/include/." "$target_dir/include/"
    cp -a "$extract_dir/lib/." "$target_dir/lib/"
    printf '%s\n' "$version" > "$version_file"
    printf '%s\n' "$arch" > "$arch_file"
}

clone_tag_if_missing() {
    local source_dir="$1"
    local repository="$2"
    local tag="$3"

    if [[ -d "$source_dir" ]]; then
        [[ -d "$source_dir/.git" || -f "$source_dir/.git" ]] || die "Source directory exists but is not a Git checkout: $source_dir"
        local checked_out_tag
        checked_out_tag="$(git -C "$source_dir" describe --tags --exact-match HEAD 2>/dev/null || true)"
        [[ "$checked_out_tag" == "$tag" ]] || die "$source_dir must be checked out at tag $tag (found '${checked_out_tag:-untagged commit}')"
        return
    fi

    printf 'Cloning %s at %s...\n' "$repository" "$tag"
    git clone --depth 1 --single-branch --branch "$tag" "$repository" "$source_dir"
}

prepare_ncnn() {
    local version="$NCNN_DEFAULT_VERSION"
    local installed_library source_dir build_dir

    for installed_library in "$LIBS_DIR/ncnn/lib"/libncnn.so.1.0.*; do
        if [[ -e "$installed_library" ]]; then
            version="${installed_library##*.so.1.0.}"
            break
        fi
    done

    source_dir="$SOURCES_DIR/ncnn-$version"
    build_dir="$BUILD_DIR/ncnn-$version"
    clone_tag_if_missing "$source_dir" "https://github.com/Tencent/ncnn.git" "$version"

    printf 'Building NCNN %s...\n' "$version"
    cmake -S "$source_dir" -B "$build_dir" -G Ninja \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="$LIBS_DIR/ncnn" \
        -DCMAKE_INSTALL_LIBDIR=lib \
        -DNCNN_BUILD_TESTS=OFF \
        -DNCNN_BUILD_EXAMPLES=OFF \
        -DNCNN_BUILD_TOOLS=OFF \
        -DNCNN_BUILD_BENCHMARK=OFF \
        -DNCNN_SHARED_LIB=ON \
        -DNCNN_VULKAN=OFF
    cmake --build "$build_dir" --parallel "$JOBS"
    cmake --install "$build_dir"
}

prepare_libgpiod() {
    local source_dir="$LIBS_DIR/libgpiod-$GPIOD_VERSION"
    local build_dir="$BUILD_DIR/libgpiod-$GPIOD_VERSION"
    local install_dir="$LIBS_DIR/libgpiod-$GPIOD_VERSION-install"

    if [[ ! -d "$source_dir" ]]; then
        printf 'Cloning libgpiod v%s...\n' "$GPIOD_VERSION"
        git clone --depth 1 --single-branch --branch "v$GPIOD_VERSION" \
            https://git.kernel.org/pub/scm/libs/libgpiod/libgpiod.git "$source_dir"
    fi

    [[ -f "$source_dir/configure.ac" ]] || die "libgpiod source not found in $source_dir"
    grep -Fq "AC_INIT([libgpiod], [$GPIOD_VERSION]" "$source_dir/configure.ac" || \
        die "Expected libgpiod $GPIOD_VERSION source in $source_dir"

    if [[ ! -x "$source_dir/configure" ]]; then
        require_command autoreconf
        printf 'Generating the libgpiod configure script...\n'
        (cd "$source_dir" && NOCONFIGURE=1 ./autogen.sh)
    fi

    mkdir -p "$build_dir"
    printf 'Building libgpiod %s...\n' "$GPIOD_VERSION"
    (
        cd "$build_dir"
        "$source_dir/configure" \
            --prefix="$install_dir" \
            --libdir="$install_dir/lib" \
            --enable-tools=no \
            --enable-bindings-cxx=no \
            --enable-bindings-python=no
        make -j"$JOBS"
        make install
    )
}

prepare_libcamera() {
    local source_dir="$LIBS_DIR/libcamera"
    local build_dir="$BUILD_DIR/libcamera-${LIBCAMERA_TAG#v}"
    local install_dir="$LIBS_DIR/libcamera-install"
    local camera_options=(
        "--prefix=$install_dir"
        "--libdir=lib"
        "-Dpipelines=rpi/vc4,rpi/pisp,uvcvideo"
        "-Dipas=rpi/vc4,rpi/pisp"
        "-Dgstreamer=enabled"
        "-Dtest=false"
        "-Dcam=disabled"
        "-Dqcam=disabled"
        "-Ddocumentation=disabled"
        "-Dpycamera=disabled"
    )

    clone_tag_if_missing "$source_dir" "https://github.com/raspberrypi/libcamera.git" "$LIBCAMERA_TAG"
    if ! git -C "$source_dir" diff --quiet || [[ -n "$(git -C "$source_dir" ls-files --others --exclude-standard)" ]]; then
        printf 'Note: building the existing libcamera checkout with its local changes.\n'
    fi

    printf 'Building libcamera %s...\n' "$LIBCAMERA_TAG"
    if [[ -f "$build_dir/meson-private/coredata.dat" ]]; then
        meson setup --reconfigure "$build_dir" "${camera_options[@]}"
    else
        meson setup "$build_dir" "$source_dir" "${camera_options[@]}"
    fi
    meson compile -C "$build_dir" -j "$JOBS"
    meson install -C "$build_dir"
}

prepare_onnx
prepare_ncnn
prepare_libgpiod
prepare_libcamera

printf '\nAll requested libraries are prepared under %s.\n' "$LIBS_DIR"
printf 'Build outputs: onnxruntime/, ncnn/, libgpiod-%s-install/, libcamera-install/.\n' "$GPIOD_VERSION"

