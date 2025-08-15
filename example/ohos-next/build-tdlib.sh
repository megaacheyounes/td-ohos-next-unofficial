#!/bin/bash

# Stop on error
set -e

# --- Argument Parsing ---
ARCH="arm64-v8a" # Default architecture
if [ "$1" == "--arch" ]; then
    ARCH="$2"
fi

# --- Environment setup ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TDLIB_DIR=$(cd "$SCRIPT_DIR/../.." && pwd)
BUILD_DIR="$SCRIPT_DIR/build/tdlib-$ARCH"
INSTALL_DIR="$SCRIPT_DIR/tdlib/$ARCH"

if [ -z "$OHOS_NDK_ROOT" ]; then
    echo "Error: OHOS_NDK_ROOT is not set. Please run the main build.sh script."
    exit 1
fi

# --- CMake Configuration ---
OHOS_TOOLCHAIN_FILE="$OHOS_NDK_ROOT/build/cmake/ohos.toolchain.cmake"

if [ ! -f "$OHOS_TOOLCHAIN_FILE" ]; then
    echo "Error: HarmonyOS toolchain file not found at $OHOS_TOOLCHAIN_FILE"
    echo "Please check your NDK installation."
    exit 1
fi

mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"

echo "Configuring TDLib build for $ARCH..."

cmake "$TDLIB_DIR" \
    -DCMAKE_TOOLCHAIN_FILE="$OHOS_TOOLCHAIN_FILE" \
    -DOHOS_ARCH="$ARCH" \
    -DOHOS_PLATFORM="OHOS" \
    -DOHOS_STL="c++_static" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$INSTALL_DIR" \
    \
    -DOPENSSL_ROOT_DIR="$SCRIPT_DIR/openssl/$ARCH" \
    -DOPENSSL_LIBRARIES="$SCRIPT_DIR/openssl/$ARCH/lib" \
    -DOPENSSL_INCLUDE_DIRS="$SCRIPT_DIR/openssl/$ARCH/include" \
    \
    -DZLIB_ROOT="$SCRIPT_DIR/zlib/$ARCH" \
    -DZLIB_LIBRARIES="$SCRIPT_DIR/zlib/$ARCH/lib" \
    -DZLIB_INCLUDE_DIR="$SCRIPT_DIR/zlib/$ARCH/include" \
    \
    -DTD_ENABLE_JNI=OFF \
    -DTD_ENABLE_LTO=ON \
    -DTD_ENABLE_DOTNET=OFF \
    -DCMAKE_PROJECT_VERSION=1.8.0

# --- Build and Install ---
echo "Building and installing TDLib..."
make -j4
make install

echo "TDLib build for $ARCH complete."
cd "$SCRIPT_DIR"
