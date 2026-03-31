# ==============================
# Toolchain Template: ARM (arm-linux-gnueabihf)
# Usage:
#   cmake -S . -B build-arm \
#     -DCMAKE_TOOLCHAIN_FILE=toolchains/arm-linux-gnueabihf.cmake \
#     -DARM_GNUEABIHF_GCC=/path/to/arm-linux-gnueabihf-gcc \
#     -DARM_GNUEABIHF_GXX=/path/to/arm-linux-gnueabihf-g++
# ==============================
set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR arm)

# User-provided compilers and optional sysroot.
set(ARM_GNUEABIHF_GCC "" CACHE FILEPATH "Path to arm-linux-gnueabihf-gcc")
set(ARM_GNUEABIHF_GXX "" CACHE FILEPATH "Path to arm-linux-gnueabihf-g++")
set(ARM_GNUEABIHF_SYSROOT "" CACHE PATH "Optional sysroot path")

# Pass toolchain variables into CMake try_compile checks.
set(CMAKE_TRY_COMPILE_PLATFORM_VARIABLES
  ARM_GNUEABIHF_GCC
  ARM_GNUEABIHF_GXX
  ARM_GNUEABIHF_SYSROOT
)

if(ARM_GNUEABIHF_GCC STREQUAL "" OR ARM_GNUEABIHF_GXX STREQUAL "")
  message(FATAL_ERROR "Please set ARM_GNUEABIHF_GCC and ARM_GNUEABIHF_GXX.")
endif()

# Configure compilers used by this toolchain.
set(CMAKE_C_COMPILER "${ARM_GNUEABIHF_GCC}")
set(CMAKE_CXX_COMPILER "${ARM_GNUEABIHF_GXX}")

# Optional sysroot setup for target headers/libraries discovery.
if(NOT ARM_GNUEABIHF_SYSROOT STREQUAL "")
  set(CMAKE_SYSROOT "${ARM_GNUEABIHF_SYSROOT}")
  set(CMAKE_FIND_ROOT_PATH "${ARM_GNUEABIHF_SYSROOT}")
endif()

# Host/target lookup behavior:
# - Programs from host (NEVER use root path)
# - Libraries/includes/packages from target sysroot only.
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)
