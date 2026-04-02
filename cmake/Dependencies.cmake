# ==============================
# Helper: register one header-only dependency target
# ==============================
function(project_add_header_only_dependency dep_name include_dir)
  if(NOT TARGET "${dep_name}")
    add_library("${dep_name}" INTERFACE)
    target_include_directories("${dep_name}"
      INTERFACE
        "${include_dir}"
    )
  endif()
endfunction()

# Aggregated dependency target consumed by app/library targets.
add_library(PROJECT_deps INTERFACE)

# ==============================
# Helper: register dependency with minimum required C++ standard
# - If current C++ standard is high enough, dependency is linked.
# ==============================
function(project_register_dependency dep_name include_dir min_cxx)
  if(NOT min_cxx MATCHES "^(11|14|17|20)$")
    message(FATAL_ERROR "Invalid min_cxx=${min_cxx} for ${dep_name}. Use 11/14/17/20.")
  endif()

  project_add_header_only_dependency("${dep_name}" "${include_dir}")

  if(CMAKE_CXX_STANDARD GREATER_EQUAL "${min_cxx}")
    target_link_libraries(PROJECT_deps INTERFACE "${dep_name}")
  endif()
endfunction()

# Basic guard for supported C++ standards in this template.
if(CMAKE_CXX_STANDARD LESS 11)
  message(FATAL_ERROR "Unsupported CMAKE_CXX_STANDARD=${CMAKE_CXX_STANDARD}")
endif()

# ==============================
# Dependency Layering (min-cxx model)
# - Higher standards can reuse lower-standard dependencies.
# ==============================
project_register_dependency(
  PROJECT_dep_asio
  "${CMAKE_CURRENT_LIST_DIR}/../third_party/asio/include"
  11
)
project_register_dependency(
  PROJECT_dep_cinatra
  "${CMAKE_CURRENT_LIST_DIR}/../third_party/cinatra/include"
  20
)
project_register_dependency(
  PROJECT_dep_async_simple
  "${CMAKE_CURRENT_LIST_DIR}/../third_party/async_simple/include"
  20
)

project_register_dependency(
  PROJECT_dep_cli
  "${CMAKE_CURRENT_LIST_DIR}/../third_party/cli/include"
  14
)
project_register_dependency(
  PROJECT_dep_concurrentqueue
  "${CMAKE_CURRENT_LIST_DIR}/../third_party/concurrentqueue/include"
  11
)
project_register_dependency(
  PROJECT_dep_httplib
  "${CMAKE_CURRENT_LIST_DIR}/../third_party/httplib/include"
  11
)
project_register_dependency(
  PROJECT_dep_nlohmann
  "${CMAKE_CURRENT_LIST_DIR}/../third_party/nlohmann/include"
  11
)
project_register_dependency(
  PROJECT_dep_sigslot
  "${CMAKE_CURRENT_LIST_DIR}/../third_party/sigslot/include"
  14
)
project_register_dependency(
  PROJECT_dep_spdlog
  "${CMAKE_CURRENT_LIST_DIR}/../third_party/spdlog/include"
  11
)
project_register_dependency(
  PROJECT_dep_tabulate
  "${CMAKE_CURRENT_LIST_DIR}/../third_party/tabulate/include"
  11
)
project_register_dependency(
  PROJECT_dep_toml
  "${CMAKE_CURRENT_LIST_DIR}/../third_party/toml/include"
  11
)
project_register_dependency(
  PROJECT_dep_mini
  "${CMAKE_CURRENT_LIST_DIR}/../third_party/mini/include"
  11
)
project_register_dependency(
  PROJECT_dep_config_cpp
  "${CMAKE_CURRENT_LIST_DIR}/../third_party/config-cpp/include"
  14
)
project_register_dependency(
  PROJECT_dep_cxxopts
  "${CMAKE_CURRENT_LIST_DIR}/../third_party/cxxopts/include"
  11
)
# Tests only: Catch2 single-header (do not link into PROJECT_deps).
project_add_header_only_dependency(
  PROJECT_dep_catch2
  "${CMAKE_CURRENT_LIST_DIR}/../third_party/catch2/include"
)
# Example of dependency-specific compile definition.
target_compile_definitions(PROJECT_dep_asio INTERFACE ASIO_STANDALONE)
