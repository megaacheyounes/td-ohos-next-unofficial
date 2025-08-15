#!/bin/bash

# Stop on error
set -e

# Get the directory of this script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
echo "Script directory: $SCRIPT_DIR"

# Default values
OHOS_NDK_ROOT=${OHOS_NDK_ROOT:-""} # Path to HarmonyOS NDK
API_VERSION=${API_VERSION:-"11"} # OpenHarmony API version
ARCHS=${ARCHS:-"arm64-v8a"} # ABIs, e.g., "arm64-v8a x86_64"

# --- Functions ---

function print_usage() {
    echo "Usage: $0 [options]"
    echo "Options:"
    echo "  --ndk <path>       Path to the HarmonyOS NDK (or set OHOS_NDK_ROOT env var)"
    echo "  --api <version>    OpenHarmony API version (default: 11)"
    echo "  --arch <abis>      Architectures to build for (default: 'arm64-v8a')"
    echo "  --help             Print this help message"
}

# --- Argument parsing ---

while [[ $# -gt 0 ]]; do
    case "$1" in
        --ndk)
            OHOS_NDK_ROOT="$2"
            shift 2
            ;;
        --api)
            API_VERSION="$2"
            shift 2
            ;;
        --arch)
            ARCHS="$2"
            shift 2
            ;;
        --help)
            print_usage
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            print_usage
            exit 1
            ;;
    esac
done

# --- Validations ---

if [ -z "$OHOS_NDK_ROOT" ]; then
    echo "Error: HarmonyOS NDK path not set."
    echo "Please set the OHOS_NDK_ROOT environment variable or use the --ndk option."
    exit 1
fi

if [ ! -d "$OHOS_NDK_ROOT" ]; then
    echo "Error: NDK directory not found at $OHOS_NDK_ROOT"
    exit 1
fi

# Check if TDLib source is present
if [ ! -f "$SCRIPT_DIR/../../CMakeLists.txt" ]; then
    echo "Cloning TDLib repository..."
    git clone https://github.com/tdlib/td.git "$SCRIPT_DIR/../../"
fi

# --- Build ---

echo "Building dependencies and TDLib for HarmonyOS Next..."
echo "NDK Path: $OHOS_NDK_ROOT"
echo "API Version: $API_VERSION"
echo "Architectures: $ARCHS"

export OHOS_NDK_ROOT
export API_VERSION
export SCRIPT_DIR

for arch in $ARCHS; do
    echo "--- Building for $arch ---"

    # Build dependencies
    bash "$SCRIPT_DIR/build-openssl.sh" --arch "$arch"
    bash "$SCRIPT_DIR/build-zlib.sh" --arch "$arch"

    # Build TDLib
    bash "$SCRIPT_DIR/build-tdlib.sh" --arch "$arch"
done

echo "--- Build complete ---"
echo "You can now find the compiled libraries in the '$SCRIPT_DIR/tdlib' directory."
echo "Next steps: Build the N-API wrapper using the provided CMakeLists.txt and an IDE like DevEco Studio."
