# TDLib for HarmonyOS Next (N-API Example)

This example demonstrates how to compile the Telegram Database Library (TDLib) for HarmonyOS Next and integrate it into an ArkTS project using the Node-API (N-API).

The provided scripts automate the process of downloading and building TDLib and its dependencies (OpenSSL, zlib) for the `aarch64` architecture.

## Prerequisites

Before you begin, ensure you have the following installed and configured:

1.  **HarmonyOS Next SDK and NDK:**
    *   Download and install the HarmonyOS Next development environment from the official Huawei developer website.
    *   This example assumes you have the NDK, which includes the C/C++ compiler toolchain and CMake.

2.  **Environment Variable:**
    *   You **must** set the `OHOS_NDK_ROOT` environment variable to the path of your HarmonyOS NDK installation.
      ```bash
      export OHOS_NDK_ROOT=/path/to/your/harmonyos-next-ndk
      ```

3.  **Standard Build Tools:**
    *   `git`, `wget`, `bash`, and `make`.

## Build Instructions

The entire build process is automated with a single script.

1.  **Navigate to this directory:**
    ```bash
    cd /path/to/td/example/ohos-next
    ```

2.  **Run the main build script:**
    ```bash
    bash ./build.sh
    ```

    The script will perform the following steps:
    *   Clone the TDLib repository if it's not already present.
    *   Download and build OpenSSL for HarmonyOS Next.
    *   Download and build zlib for HarmonyOS Next.
    *   Cross-compile TDLib for the `arm64-v8a` architecture.

    Upon completion, you will find the compiled libraries in the `example/ohos-next/tdlib` directory.

### Build Script Options

You can customize the build with the following options:

*   `--ndk <path>`: Specify the path to the HarmonyOS NDK (overrides the `OHOS_NDK_ROOT` environment variable).
*   `--api <version>`: Set the OpenHarmony API version (default is `11`).
*   `--arch <abis>`: A space-separated list of architectures to build for (default is `arm64-v8a`).

## Integrating into an ArkTS Project

Once you have built TDLib, you need to build the N-API wrapper and include it in your ArkTS project.

### 1. Build the N-API Wrapper

This example provides a `CMakeLists.txt` file to build the N-API wrapper. The easiest way to build it is to use DevEco Studio:

1.  Open DevEco Studio and create or open your ArkTS project.
2.  Add a new C++ module to your project.
3.  Replace the generated `CMakeLists.txt` and C++ source file with `CMakeLists.txt` and `td_napi.cpp` from this directory.
4.  Copy the compiled `tdlib`, `openssl`, and `zlib` directories from this example into your new C++ module's source directory.
5.  Configure DevEco Studio to use your HarmonyOS NDK and build the C++ module. This will generate a `libtd_napi.so` file.

### 2. Add the Library to Your Project

1.  After building, find the `libtd_napi.so` file in your C++ module's build output.
2.  Copy `libtd_napi.so` into your ArkTS application's `libs/arm64-v8a` directory.

### 3. Usage in ArkTS

You can now import and use the native TDLib functions in your ArkTS code. The module is named `td_napi` as defined in `td_napi.cpp`.

Here is an example (`index.ets`):

```typescript
// Import the native N-API module.
// The name must match the output library name from your C++ module.
import td_napi from 'libtd_napi.so';

// A simple logger for demonstration purposes
function log(message: string): void {
  console.log(`[TDLib Example] ${message}`);
}

// Main function to run the TDLib client
function runTdlibExample() {
  log("Starting TDLib example...");

  // 1. Create a new TDLib client instance
  const client = td_napi.create();
  log(`TDLib client created with ID: ${client}`);

  if (client === 0) {
    log("Error: Failed to create TDLib client.");
    return;
  }

  // 2. Main event loop to receive updates from TDLib
  const receiveLoop = setInterval(() => {
    // Poll for responses, with a timeout of 1.0 seconds
    const response = td_napi.receive(client, 1.0);

    if (response) {
      const responseObject = JSON.parse(response);
      log(`Received response: ${JSON.stringify(responseObject, null, 2)}`);
    }
  }, 1500);
}

// Run the example
runTdlibExample();
```

## Assumptions and Limitations

*   **NDK Structure:** These scripts assume a specific directory structure for the HarmonyOS NDK. If your NDK is different, you may need to adjust the paths in the `build-*.sh` scripts and the `CMakeLists.txt` file. Specifically, check the following:
    *   `$OHOS_NDK_ROOT/toolchains/llvm/prebuilt/linux-x86_64`
    *   `$OHOS_NDK_ROOT/build/cmake/ohos.toolchain.cmake`
*   **API/ABI:** The default build is for `arm64-v8a`. Support for other architectures like `x86_64` (for the simulator) is included in the scripts but is experimental.
*   **API Keys:** The `index.ets` example uses placeholder `api_id` and `api_hash`. You must replace these with your own keys from my.telegram.org.
