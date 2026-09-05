cmake_minimum_required(VERSION 3.16)

# ==============================
# Project Metadata
# ==============================
project(cpp_header_only_template LANGUAGES C CXX)
set(PROJECT_VERSION "0.1.0" CACHE STRING "Project semantic version")

# ==============================
# C/C++ Standard Selection
# - Use PROJECT_C_STANDARD and PROJECT_CXX_STANDARD to switch c/c++ standards.
# ==============================
set(PROJECT_C_STANDARD "11" CACHE STRING "C standard to use: 99, 11, 17")
set_property(CACHE PROJECT_C_STANDARD PROPERTY STRINGS 99 11 17)
set(PROJECT_CXX_STANDARD "17" CACHE STRING "C++ standard to use: 11, 14, 17, 20")
set_property(CACHE PROJECT_CXX_STANDARD PROPERTY STRINGS 11 14 17 20)

if(NOT PROJECT_C_STANDARD MATCHES "^(99|11|17)$")
  message(FATAL_ERROR "PROJECT_C_STANDARD must be one of: 99, 11, 17")
endif()

if(NOT PROJECT_CXX_STANDARD MATCHES "^(11|14|17|20)$")
  message(FATAL_ERROR "PROJECT_CXX_STANDARD must be one of: 11, 14, 17, 20")
endif()

set(CMAKE_C_STANDARD "${PROJECT_C_STANDARD}")
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)
set(CMAKE_CXX_STANDARD "${PROJECT_CXX_STANDARD}")
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# ==============================
# Build Options (high-level toggles)
# ==============================
option(PROJECT_BUILD_EXECUTABLE "Build main executable target" ON)
option(PROJECT_BUILD_LIBRARY "Build library target" ON)
option(PROJECT_BUILD_EXAMPLES "Build example targets if present" OFF)
option(PROJECT_AUTO_GLOB_SOURCES "Auto collect src/**/*.cpp for executable/library" ON)
option(PROJECT_AUTO_DISCOVER_EXAMPLES "Auto discover examples/*/main.cpp" ON)
option(PROJECT_LIBRARY_EXCLUDE_MAIN "Exclude src/main.cpp from auto library sources" ON)
option(PROJECT_BUILD_TESTS "Build unit tests (Catch2) and register with CTest" OFF)

# ==============================
# Target Configuration
# - INTERFACE library: header-only
# - STATIC/SHARED library: requires .cpp sources
# ==============================
set(PROJECT_LIBRARY_TYPE "INTERFACE" CACHE STRING "Library type: INTERFACE, STATIC, SHARED")
set_property(CACHE PROJECT_LIBRARY_TYPE PROPERTY STRINGS INTERFACE STATIC SHARED)

set(PROJECT_EXECUTABLE_TARGET_NAME "${PROJECT_NAME}" CACHE STRING "Executable target name")
set(PROJECT_LIBRARY_TARGET_NAME "${PROJECT_NAME}_lib" CACHE STRING "Library target name")
set(PROJECT_LIBRARY_SOURCES "" CACHE STRING "Semicolon-separated source files for STATIC/SHARED library")
set(PROJECT_EXECUTABLE_SOURCES "src/main.cpp" CACHE STRING "Semicolon-separated source files for executable")

if(NOT PROJECT_BUILD_EXECUTABLE AND NOT PROJECT_BUILD_LIBRARY)
  message(FATAL_ERROR "At least one of PROJECT_BUILD_EXECUTABLE or PROJECT_BUILD_LIBRARY must be ON")
endif()

if(NOT PROJECT_LIBRARY_TYPE MATCHES "^(INTERFACE|STATIC|SHARED)$")
  message(FATAL_ERROR "PROJECT_LIBRARY_TYPE must be INTERFACE, STATIC, or SHARED")
endif()

# ==============================
# Dependency Layering
# See cmake/Dependencies.cmake for details.
# ==============================
include(cmake/Dependencies.cmake)

set(PROJECT_INCLUDE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/include")
set(PROJECT_GENERATED_INCLUDE_DIR "${CMAKE_CURRENT_BINARY_DIR}/generated")

find_package(Git QUIET)
set(PROJECT_GIT_COMMIT "unknown")
if(GIT_FOUND)
  execute_process(
    COMMAND "${GIT_EXECUTABLE}" rev-parse --short HEAD
    WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}"
    OUTPUT_VARIABLE PROJECT_GIT_COMMIT
    OUTPUT_STRIP_TRAILING_WHITESPACE
    ERROR_QUIET
  )
endif()
if(PROJECT_GIT_COMMIT STREQUAL "")
  set(PROJECT_GIT_COMMIT "unknown")
endif()
string(TIMESTAMP PROJECT_BUILD_TIME "%Y-%m-%d %H:%M:%S")
configure_file(
  "${CMAKE_CURRENT_SOURCE_DIR}/config.h.in"
  "${PROJECT_GENERATED_INCLUDE_DIR}/config.h"
  @ONLY
)

# ==============================
# Helper: recursively collect C++ source files from src/
# ==============================
function(project_collect_cpp_sources out_var)
  file(GLOB_RECURSE _sources CONFIGURE_DEPENDS
    "${CMAKE_CURRENT_SOURCE_DIR}/src/*.cpp"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/*.cc"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/*.cxx"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/*.c"
  )
  set(${out_var} ${_sources} PARENT_SCOPE)
endfunction()

set(_resolved_executable_sources ${PROJECT_EXECUTABLE_SOURCES})
set(_resolved_library_sources ${PROJECT_LIBRARY_SOURCES})

# ==============================
# Source Resolution
# - Auto mode: collect src/**/*.cpp|cc|cxx
# - Manual mode: use explicit *_SOURCES values
# ==============================
if(PROJECT_AUTO_GLOB_SOURCES)
  project_collect_cpp_sources(_auto_src_sources)
  if(PROJECT_BUILD_EXECUTABLE AND PROJECT_EXECUTABLE_SOURCES STREQUAL "src/main.cpp")
    set(_resolved_executable_sources ${_auto_src_sources})
  endif()
  if(PROJECT_BUILD_LIBRARY AND PROJECT_LIBRARY_SOURCES STREQUAL "")
    set(_resolved_library_sources ${_auto_src_sources})
    if(PROJECT_LIBRARY_EXCLUDE_MAIN)
      list(FILTER _resolved_library_sources EXCLUDE REGEX ".*/src/main\\.(cpp|cc|cxx|c)$")
    endif()
  endif()
endif()

# Link target defaults to dependency bundle.
# If library target exists, executables/examples link to the library.
set(_project_link_target PROJECT_deps)

# ==============================
# Library Target
# ==============================
if(PROJECT_BUILD_LIBRARY)
  if(PROJECT_LIBRARY_TYPE STREQUAL "INTERFACE")
    add_library(${PROJECT_LIBRARY_TARGET_NAME} INTERFACE)
    target_include_directories(${PROJECT_LIBRARY_TARGET_NAME}
      INTERFACE
        ${PROJECT_INCLUDE_DIR}
        ${PROJECT_GENERATED_INCLUDE_DIR}
    )
    target_link_libraries(${PROJECT_LIBRARY_TARGET_NAME}
      INTERFACE
        PROJECT_deps
    )
  else()
    if(PROJECT_LIBRARY_SOURCES STREQUAL "")
      if(_resolved_library_sources STREQUAL "")
        message(FATAL_ERROR "PROJECT_LIBRARY_SOURCES is empty and no src/*.cpp or src/*.c found for STATIC/SHARED library")
      endif()
    endif()

    add_library(${PROJECT_LIBRARY_TARGET_NAME} ${PROJECT_LIBRARY_TYPE}
      ${_resolved_library_sources}
    )
    target_include_directories(${PROJECT_LIBRARY_TARGET_NAME}
      PUBLIC
        ${PROJECT_INCLUDE_DIR}
        ${PROJECT_GENERATED_INCLUDE_DIR}
    )
    target_link_libraries(${PROJECT_LIBRARY_TARGET_NAME}
      PUBLIC
        PROJECT_deps
    )
    set_target_properties(${PROJECT_LIBRARY_TARGET_NAME} PROPERTIES OUTPUT_NAME "${PROJECT_NAME}")
  endif()
  set(_project_link_target ${PROJECT_LIBRARY_TARGET_NAME})
endif()

# ==============================
# Main Executable Target
# ==============================
if(PROJECT_BUILD_EXECUTABLE)
  if(_resolved_executable_sources STREQUAL "")
    message(FATAL_ERROR "PROJECT_EXECUTABLE_SOURCES is empty and no src/*.cpp or src/*.c found")
  endif()
  add_executable(${PROJECT_EXECUTABLE_TARGET_NAME}
    ${_resolved_executable_sources}
  )
  target_include_directories(${PROJECT_EXECUTABLE_TARGET_NAME}
    PRIVATE
      ${PROJECT_INCLUDE_DIR}
      ${PROJECT_GENERATED_INCLUDE_DIR}
  )
  target_link_libraries(${PROJECT_EXECUTABLE_TARGET_NAME} PRIVATE ${_project_link_target})
  find_package(Threads REQUIRED)
  target_link_libraries(${PROJECT_EXECUTABLE_TARGET_NAME} PRIVATE Threads::Threads)
endif()

# ==============================
# Examples Auto-discovery
# - One executable per examples/<name>/main.cpp
# - Also compile sibling *.cpp files in that example directory
# ==============================
if(PROJECT_BUILD_EXAMPLES)
  if(NOT PROJECT_AUTO_DISCOVER_EXAMPLES)
    message(STATUS "PROJECT_AUTO_DISCOVER_EXAMPLES=OFF, skip examples auto-discovery.")
  else()
    file(GLOB _example_entrypoints CONFIGURE_DEPENDS
      "${CMAKE_CURRENT_SOURCE_DIR}/examples/*/main.cpp"
      "${CMAKE_CURRENT_SOURCE_DIR}/examples/*/main.c"
    )
    foreach(_example_main ${_example_entrypoints})
      get_filename_component(_example_dir "${_example_main}" DIRECTORY)
      get_filename_component(_example_name "${_example_dir}" NAME)
      file(GLOB _example_sources CONFIGURE_DEPENDS
        "${_example_dir}/*.cpp"
        "${_example_dir}/*.cc"
        "${_example_dir}/*.cxx"
        "${_example_dir}/*.c"
      )
      if(_example_sources STREQUAL "")
        set(_example_sources "${_example_main}")
      endif()
      add_executable(${_example_name} ${_example_sources})
      target_include_directories(${_example_name} PRIVATE ${PROJECT_INCLUDE_DIR})
      target_include_directories(${_example_name} PRIVATE ${PROJECT_GENERATED_INCLUDE_DIR})
      target_link_libraries(${_example_name} PRIVATE ${_project_link_target})
    endforeach()
  endif()
endif()

include(cmake/Tests.cmake)

include(cmake/Distribution.cmake)
