# CMake project for the TDLib N-API wrapper

cmake_minimum_required(VERSION 3.13)

project(td_napi CXX)

set(CMAKE_CXX_STANDARD 14)

# --- Find TDLib ---
# Assumes the main build.sh has run and placed tdlib in ./tdlib
set(TDLIB_DIR ${CMAKE_CURRENT_SOURCE_DIR}/tdlib/${OHOS_ARCH})
find_library(TDLIB_LIBRARY tdjson_static HINTS ${TDLIB_DIR}/lib)
find_library(TDCLIENT_LIBRARY tdclient HINTS ${TDLIB_DIR}/lib)
find_library(TDCORE_LIBRARY tdcore HINTS ${TDLIB_DIR}/lib)
find_library(TDNET_LIBRARY tdnet HINTS ${TDLIB_DIR}/lib)
find_library(TDUTILITY_LIBRARY tdutils HINTS ${TDLIB_DIR}/lib)

if(NOT TDLIB_LIBRARY)
    message(FATAL_ERROR "TDLib library (tdjson_static) not found in ${TDLIB_DIR}/lib")
endif()

# --- Find Dependencies (OpenSSL, ZLIB) ---
set(OPENSSL_DIR ${CMAKE_CURRENT_SOURCE_DIR}/openssl/${OHOS_ARCH})
find_library(OPENSSL_CRYPTO_LIBRARY crypto HINTS ${OPENSSL_DIR}/lib)
find_library(OPENSSL_SSL_LIBRARY ssl HINTS ${OPENSSL_DIR}/lib)

set(ZLIB_DIR ${CMAKE_CURRENT_SOURCE_DIR}/zlib/${OHOS_ARCH})
find_library(ZLIB_LIBRARY z HINTS ${ZLIB_DIR}/lib)

if(NOT OPENSSL_CRYPTO_LIBRARY OR NOT ZLIB_LIBRARY)
    message(FATAL_ERROR "Could not find OpenSSL or ZLIB libraries.")
endif()

# --- Find N-API ---
# Path to N-API headers and library
# This path might need to be adjusted based on the actual NDK structure.
set(OHOS_SYSROOT ${OHOS_NDK_ROOT}/toolchains/llvm/prebuilt/linux-x86_64/sysroot)
find_path(NAPI_INCLUDE_DIR napi/native_api.h
    HINTS ${OHOS_SYSROOT}/usr/include/ark/
)
find_library(NAPI_LIBRARY libace_napi.z.so
    HINTS ${OHOS_SYSROOT}/usr/lib/${OHOS_ARCH}/
)

if(NOT NAPI_INCLUDE_DIR OR NOT NAPI_LIBRARY)
    message(FATAL_ERROR "Could not find N-API headers or library.")
endif()

# --- Source Files ---
add_library(td_napi SHARED td_napi.cpp)

# --- Include Directories ---
target_include_directories(td_napi PUBLIC
    ${NAPI_INCLUDE_DIR}
    ${TDLIB_DIR}/include
    ${OPENSSL_DIR}/include
    ${ZLIB_DIR}/include
)

# --- Linking ---
target_link_libraries(td_napi PUBLIC
    ${TDLIB_LIBRARY}
    ${TDCLIENT_LIBRARY}
    ${TDCORE_LIBRARY}
    ${TDNET_LIBRARY}
    ${TDUTILITY_LIBRARY}
    ${OPENSSL_CRYPTO_LIBRARY}
    ${OPENSSL_SSL_LIBRARY}
    ${ZLIB_LIBRARY}
    ${NAPI_LIBRARY}
)

# --- Install (Optional) ---
install(TARGETS td_napi
    DESTINATION lib/${OHOS_ARCH}
)
