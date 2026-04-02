# Unit tests (Catch2 v2 single-header). Enable with -DPROJECT_BUILD_TESTS=ON
if(NOT PROJECT_BUILD_TESTS)
  return()
endif()

include(CTest)
enable_testing()

add_executable(${PROJECT_NAME}_tests
  "${CMAKE_CURRENT_SOURCE_DIR}/tests/test_catch.cpp"
  "${CMAKE_CURRENT_SOURCE_DIR}/tests/test_math.cpp"
)
target_link_libraries(${PROJECT_NAME}_tests PRIVATE PROJECT_dep_catch2)
target_include_directories(${PROJECT_NAME}_tests PRIVATE
  "${CMAKE_SOURCE_DIR}/include"
  "${PROJECT_GENERATED_INCLUDE_DIR}"
)
add_test(NAME ${PROJECT_NAME}_tests COMMAND ${PROJECT_NAME}_tests)
