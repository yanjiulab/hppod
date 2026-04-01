# Staging layout under ${CMAKE_BINARY_DIR} when PROJECT_STAGE_DISTRIBUTION=ON:
#   bin/        - main executable(s)
#   examples/   - example executables
#   lib/        - STATIC/SHARED library outputs (if PROJECT_BUILD_LIBRARY and not INTERFACE)
#   include/    - copy of public headers from source tree (if PROJECT_BUILD_LIBRARY)
#   etc/        - copy of source tree etc/ (if present)
#   docs/       - copy of source tree docs/ (if present)
#
# Disable staging with -DPROJECT_STAGE_DISTRIBUTION=OFF (install rules below still apply).

option(PROJECT_STAGE_DISTRIBUTION "Copy etc/docs/include into build tree; place exes under bin/ and examples/" ON)

# NOTE: This file lives under cmake/; CMAKE_CURRENT_SOURCE_DIR would be cmake/.
# Use CMAKE_SOURCE_DIR for repository paths.
set(_hppod_root "${CMAKE_SOURCE_DIR}")

if(PROJECT_STAGE_DISTRIBUTION)
  set(_hppod_bin_dir "${CMAKE_BINARY_DIR}/bin")
  set(_hppod_examples_dir "${CMAKE_BINARY_DIR}/examples")
  set(_hppod_lib_dir "${CMAKE_BINARY_DIR}/lib")

  if(PROJECT_BUILD_LIBRARY AND TARGET ${PROJECT_LIBRARY_TARGET_NAME})
    if(NOT PROJECT_LIBRARY_TYPE STREQUAL "INTERFACE")
      set_target_properties(${PROJECT_LIBRARY_TARGET_NAME} PROPERTIES
        ARCHIVE_OUTPUT_DIRECTORY "${_hppod_lib_dir}"
        LIBRARY_OUTPUT_DIRECTORY "${_hppod_lib_dir}"
        RUNTIME_OUTPUT_DIRECTORY "${_hppod_bin_dir}"
      )
    endif()
  endif()

  if(PROJECT_BUILD_EXECUTABLE)
    set_target_properties(${PROJECT_EXECUTABLE_TARGET_NAME} PROPERTIES
      RUNTIME_OUTPUT_DIRECTORY "${_hppod_bin_dir}"
    )
  endif()

  if(PROJECT_BUILD_EXAMPLES AND PROJECT_AUTO_DISCOVER_EXAMPLES)
    file(GLOB _hppod_example_mains CONFIGURE_DEPENDS
      "${_hppod_root}/examples/*/main.cpp"
    )
    foreach(_example_main ${_hppod_example_mains})
      get_filename_component(_example_dir "${_example_main}" DIRECTORY)
      get_filename_component(_example_name "${_example_dir}" NAME)
      if(TARGET ${_example_name})
        set_target_properties(${_example_name} PROPERTIES
          RUNTIME_OUTPUT_DIRECTORY "${_hppod_examples_dir}"
        )
      endif()
    endforeach()
  endif()

  set(_hppod_stage_cmds "")
  if(PROJECT_BUILD_LIBRARY AND EXISTS "${_hppod_root}/include")
    list(APPEND _hppod_stage_cmds
      COMMAND ${CMAKE_COMMAND} -E copy_directory
        "${_hppod_root}/include"
        "${CMAKE_BINARY_DIR}/include"
    )
  endif()
  if(EXISTS "${_hppod_root}/etc")
    list(APPEND _hppod_stage_cmds
      COMMAND ${CMAKE_COMMAND} -E copy_directory
        "${_hppod_root}/etc"
        "${CMAKE_BINARY_DIR}/etc"
    )
  endif()
  if(EXISTS "${_hppod_root}/docs")
    list(APPEND _hppod_stage_cmds
      COMMAND ${CMAKE_COMMAND} -E copy_directory
        "${_hppod_root}/docs"
        "${CMAKE_BINARY_DIR}/docs"
    )
  endif()

  if(_hppod_stage_cmds)
    add_custom_target(hppod_stage_resources ALL ${_hppod_stage_cmds}
      COMMENT "hppod: stage include/, etc/, docs/ into build directory"
      VERBATIM
    )
    if(PROJECT_BUILD_EXECUTABLE AND TARGET ${PROJECT_EXECUTABLE_TARGET_NAME})
      add_dependencies(hppod_stage_resources ${PROJECT_EXECUTABLE_TARGET_NAME})
    endif()
    if(PROJECT_BUILD_LIBRARY AND TARGET ${PROJECT_LIBRARY_TARGET_NAME})
      add_dependencies(hppod_stage_resources ${PROJECT_LIBRARY_TARGET_NAME})
    endif()
  endif()
endif()

# -----------------------------------------------------------------------------
# cmake --install: cleaner layout than tarring raw build/ (no CMakeCache, no .o)
# Usage: cmake --install build --prefix /path/to/stage
# -----------------------------------------------------------------------------
include(GNUInstallDirs)

if(PROJECT_BUILD_EXECUTABLE AND TARGET ${PROJECT_EXECUTABLE_TARGET_NAME})
  install(TARGETS ${PROJECT_EXECUTABLE_TARGET_NAME}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
  )
endif()

if(PROJECT_BUILD_LIBRARY AND TARGET ${PROJECT_LIBRARY_TARGET_NAME})
  if(PROJECT_LIBRARY_TYPE STREQUAL "INTERFACE")
    if(EXISTS "${_hppod_root}/include")
      install(DIRECTORY "${_hppod_root}/include/"
        DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}
      )
    endif()
  else()
    install(TARGETS ${PROJECT_LIBRARY_TARGET_NAME}
      ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
      LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
      RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
    )
    if(EXISTS "${_hppod_root}/include")
      install(DIRECTORY "${_hppod_root}/include/"
        DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}
      )
    endif()
  endif()
endif()

if(PROJECT_BUILD_EXAMPLES AND PROJECT_AUTO_DISCOVER_EXAMPLES)
  file(GLOB _hppod_example_mains_install CONFIGURE_DEPENDS
    "${_hppod_root}/examples/*/main.cpp"
  )
  set(_hppod_example_targets "")
  foreach(_example_main ${_hppod_example_mains_install})
    get_filename_component(_example_dir "${_example_main}" DIRECTORY)
    get_filename_component(_example_name "${_example_dir}" NAME)
    if(TARGET ${_example_name})
      list(APPEND _hppod_example_targets ${_example_name})
    endif()
  endforeach()
  if(_hppod_example_targets)
    install(TARGETS ${_hppod_example_targets}
      RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}/examples
    )
  endif()
endif()

if(EXISTS "${_hppod_root}/etc")
  install(DIRECTORY "${_hppod_root}/etc/"
    DESTINATION ${CMAKE_INSTALL_SYSCONFDIR}
  )
endif()

if(EXISTS "${_hppod_root}/docs")
  install(DIRECTORY "${_hppod_root}/docs/"
    DESTINATION ${CMAKE_INSTALL_DOCDIR}
  )
endif()
