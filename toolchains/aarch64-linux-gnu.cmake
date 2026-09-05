# =============================================================================
# CMake Toolchain File for Cross-Compiling to AArch64 Linux
# =============================================================================
# This file configures CMake to cross-compile for an AArch64 Linux target
# using the Linaro GCC toolchain. It sets the system name, processor,
# compiler paths, sysroot, and search behaviors to ensure all libraries and
# headers are taken from the target sysroot, not from the host system.
# =============================================================================

# -----------------------------------------------------------------------------
# Target System Definition
# -----------------------------------------------------------------------------
# Tell CMake we are building for Linux (not Windows, macOS, etc.).
set(CMAKE_SYSTEM_NAME Linux)

# Specify the target CPU architecture.
set(CMAKE_SYSTEM_PROCESSOR aarch64)

# -----------------------------------------------------------------------------
# Toolchain Path Configuration
# -----------------------------------------------------------------------------
# Base directory where the Linaro cross-compilation toolchain is installed.
# Modify this path according to your actual installation location.
set(TOOLCHAIN_PATH /opt/cross-compile/toolchains/gcc-linaro-11.3.1-2022.06-x86_64_aarch64-linux-gnu)

# Prefix used by all cross-compilation tools (e.g., gcc, g++, ar, etc.).
set(TOOLCHAIN_PREFIX aarch64-linux-gnu)

# -----------------------------------------------------------------------------
# Make Toolchain Binaries Available in PATH
# -----------------------------------------------------------------------------
# Add the toolchain's bin directory to the PATH environment variable.
# This ensures that auxiliary tools like 'ar', 'ranlib', 'strip', and others
# can be found by CMake during configuration and build steps.
set(ENV{PATH} "${TOOLCHAIN_PATH}/bin:$ENV{PATH}")

# -----------------------------------------------------------------------------
# Compiler Specification
# -----------------------------------------------------------------------------
# Explicitly set the C and C++ compilers to the cross-compilation versions.
# This prevents CMake from using the host system's compilers.
set(CMAKE_C_COMPILER ${TOOLCHAIN_PATH}/bin/${TOOLCHAIN_PREFIX}-gcc)
set(CMAKE_CXX_COMPILER ${TOOLCHAIN_PATH}/bin/${TOOLCHAIN_PREFIX}-g++)

# -----------------------------------------------------------------------------
# Sysroot Configuration
# -----------------------------------------------------------------------------
# Set the sysroot (system root) for the target platform. This tells the
# compiler and linker to look for headers and libraries inside this directory
# instead of the host's /usr/include and /usr/lib.
# The sysroot path may vary depending on the toolchain distribution; adjust if needed.
set(CMAKE_SYSROOT ${TOOLCHAIN_PATH}/aarch64-linux-gnu/libc)

# -----------------------------------------------------------------------------
# CMake Search Root Path
# -----------------------------------------------------------------------------
# Define the root path for CMake's find_* commands (find_library, find_path,
# find_package, etc.). This is typically the same as the sysroot so that all
# searched dependencies are taken from the target environment.
set(CMAKE_FIND_ROOT_PATH ${CMAKE_SYSROOT})

# -----------------------------------------------------------------------------
# Search Mode for Programs (Executables)
# -----------------------------------------------------------------------------
# Programs (like compilers, code generators, or build tools) must run on the
# host machine during the build, so we search for them only in the host system,
# never inside the target sysroot. This prevents accidentally finding target
# architecture binaries that cannot be executed on the host.
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)

# -----------------------------------------------------------------------------
# Search Modes for Libraries, Headers, and Packages
# -----------------------------------------------------------------------------
# Libraries, headers, and CMake package configuration files must come from the
# target sysroot, not from the host. Setting these to ONLY ensures that CMake
# only searches inside CMAKE_FIND_ROOT_PATH (the sysroot) and completely ignores
# host system paths. This avoids mixing host (x86_64) and target (aarch64) files.
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)

# -----------------------------------------------------------------------------
# Cross-Compilation Test Handling
# -----------------------------------------------------------------------------
# During configuration, CMake performs small test compilations to check
# compiler features. By default, it tries to run the generated executables,
# which is impossible when cross-compiling. Setting this variable tells CMake
# to only compile the test programs as static libraries, not link and run them,
# thus avoiding errors on the host system.
set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)