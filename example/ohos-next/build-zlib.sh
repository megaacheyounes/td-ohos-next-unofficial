#!/bin/bash

# Stop on error
set -e

# --- Configuration ---
ZLIB_VERSION="1.2.13"
ZLIB_TAR_GZ="zlib-$ZLIB_VERSION.tar.gz"
ZLIB_URL="https://www.zlib.net/$ZLIB_TAR_GZ"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$SCRIPT_DIR/build"
OUTPUT_DIR="$SCRIPT_DIR/zlib"

# --- Argument Parsing ---
ARCH="arm64-v8a" # Default architecture
if [ "$1" == "--arch" ]; then
    ARCH="$2"
fi

# --- Environment setup ---
if [ -z "$OHOS_NDK_ROOT" ]; then
    echo "Error: OHOS_NDK_ROOT is not set. Please run the main build.sh script."
    exit 1
fi
TOOLCHAIN="$OHOS_NDK_ROOT/toolchains/llvm/prebuilt/linux-x86_64"
export PATH="$TOOLCHAIN/bin:$PATH"

# --- Target selection ---
CHOST=""
case "$ARCH" in
    "arm64-v8a")
        CHOST="aarch64-linux-ohos"
        ;;
    "x86_64")
        CHOST="x86_64-linux-ohos"
        ;;
    *)
        echo "Error: Unsupported architecture '$ARCH'"
        exit 1
        ;;
esac

# --- Build ---
mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"

# Download zlib if not already present
if [ ! -f "$ZLIB_TAR_GZ" ]; then
    echo "Downloading zlib..."
    wget "$ZLIB_URL"
fi

# Extract
echo "Extracting zlib..."
rm -rf "zlib-$ZLIB_VERSION"
tar -xzf "$ZLIB_TAR_GZ"

cd "zlib-$ZLIB_VERSION"

# Configure
echo "Configuring zlib for $ARCH..."
export CC="clang"
export CFLAGS="--target=$CHOST$API_VERSION"
./configure --static --prefix="$OUTPUT_DIR/$ARCH"

# Build
echo "Building zlib..."
make -j4

# Install
echo "Installing zlib to $OUTPUT_DIR/$ARCH"
make install

echo "zlib build for $ARCH complete."
cd "$SCRIPT_DIR"
