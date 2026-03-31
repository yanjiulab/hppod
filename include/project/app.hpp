#pragma once

#include "demo_base/base.hpp"
#if __cplusplus >= 201703L
#include "demo17/optional_utils.hpp"
#endif
#if __cplusplus >= 202002L
#include "demo20/span_utils.hpp"
#endif

#include <string>
#include <vector>

namespace project {

inline std::string build_message() {
  std::string msg = demo_base::prefix();
  msg += " std=" + demo_base::detect_standard();

#if __cplusplus >= 201703L
  msg += " " + demo17::feature_tag();
#endif

#if __cplusplus >= 202002L
  const std::vector<int> values{1, 2, 3, 4};
  msg += " span_sum=" + std::to_string(demo20::sum(values));
#endif

  return msg;
}

}  // namespace project
