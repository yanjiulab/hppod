#pragma once

#include <string>

namespace demo_base {

inline std::string prefix() {
  return "hello-header-only";
}

inline std::string detect_standard() {
#if __cplusplus >= 202002L
  return "c++20";
#elif __cplusplus >= 201703L
  return "c++17";
#elif __cplusplus >= 201402L
  return "c++14";
#else
  return "c++11";
#endif
}

}  // namespace demo_base
