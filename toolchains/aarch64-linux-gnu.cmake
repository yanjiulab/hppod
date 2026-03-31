# ==============================
# Toolchain Template: AArch64 (aarch64-linux-gnu)
# Usage:
#   cmake -S . -B build-aarch64 \
#     -DCMAKE_TOOLCHAIN_FILE=toolchains/aarch64-linux-gnu.cmake \
#     -DAARCH64_LINUX_GNU_GCC=/path/to/aarch64-linux-gnu-gcc \
#     -DAARCH64_LINUX_GNU_GXX=/path/to/aarch64-linux-gnu-g++
# ==============================
set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR aarch64)

# User-provided compilers and optional sysroot.
set(AARCH64_LINUX_GNU_GCC "" CACHE FILEPATH "Path to aarch64-linux-gnu-gcc")
set(AARCH64_LINUX_GNU_GXX "" CACHE FILEPATH "Path to aarch64-linux-gnu-g++")
set(AARCH64_LINUX_GNU_SYSROOT "" CACHE PATH "Optional sysroot path")

# Pass toolchain variables into CMake try_compile checks.
set(CMAKE_TRY_COMPILE_PLATFORM_VARIABLES
  AARCH64_LINUX_GNU_GCC
  AARCH64_LINUX_GNU_GXX
  AARCH64_LINUX_GNU_SYSROOT
)

if(AARCH64_LINUX_GNU_GCC STREQUAL "" OR AARCH64_LINUX_GNU_GXX STREQUAL "")
  message(FATAL_ERROR "Please set AARCH64_LINUX_GNU_GCC and AARCH64_LINUX_GNU_GXX.")
endif()

# Configure compilers used by this toolchain.
set(CMAKE_C_COMPILER "${AARCH64_LINUX_GNU_GCC}")
set(CMAKE_CXX_COMPILER "${AARCH64_LINUX_GNU_GXX}")

# Optional sysroot setup for target headers/libraries discovery.
if(NOT AARCH64_LINUX_GNU_SYSROOT STREQUAL "")
  set(CMAKE_SYSROOT "${AARCH64_LINUX_GNU_SYSROOT}")
  set(CMAKE_FIND_ROOT_PATH "${AARCH64_LINUX_GNU_SYSROOT}")
endif()

# Host/target lookup behavior:
# - Programs from host (NEVER use root path)
# - Libraries/includes/packages from target sysroot only.
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)
