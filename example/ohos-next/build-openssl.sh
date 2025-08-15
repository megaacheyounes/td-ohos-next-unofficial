#!/bin/bash

# Stop on error
set -e

# --- Configuration ---
OPENSSL_VERSION="1.1.1w"
OPENSSL_TAR_GZ="openssl-$OPENSSL_VERSION.tar.gz"
OPENSSL_URL="https://www.openssl.org/source/$OPENSSL_TAR_GZ"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$SCRIPT_DIR/build"
OUTPUT_DIR="$SCRIPT_DIR/openssl"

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
TARGET_HOST=""
case "$ARCH" in
    "arm64-v8a")
        TARGET_HOST="linux-aarch64"
        ;;
    "x86_64")
        TARGET_HOST="linux-x86_64"
        ;;
    *)
        echo "Error: Unsupported architecture '$ARCH'"
        exit 1
        ;;
esac

# --- Build ---
mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"

# Download OpenSSL if not already present
if [ ! -f "$OPENSSL_TAR_GZ" ]; then
    echo "Downloading OpenSSL..."
    wget "$OPENSSL_URL"
fi

# Extract
echo "Extracting OpenSSL..."
rm -rf "openssl-$OPENSSL_VERSION"
tar -xzf "$OPENSSL_TAR_GZ"

cd "openssl-$OPENSSL_VERSION"

# Configure
echo "Configuring OpenSSL for $ARCH..."
./Configure "$TARGET_HOST" \
    -D__ANDROID_API__="$API_VERSION" \
    no-asm \
    no-shared \
    no-tests

# Build
echo "Building OpenSSL..."
make -j4

# Install
echo "Installing OpenSSL to $OUTPUT_DIR/$ARCH"
make install_sw
rm -rf "$OUTPUT_DIR/$ARCH"
mv "apps" "$OUTPUT_DIR/$ARCH"
mv "include" "$OUTPUT_DIR/$ARCH"
mv "lib" "$OUTPUT_DIR/$ARCH"
mv "share" "$OUTPUT_DIR/$ARCH"
mv "ssl" "$OUTPUT_DIR/$ARCH"

echo "OpenSSL build for $ARCH complete."
cd "$SCRIPT_DIR"
