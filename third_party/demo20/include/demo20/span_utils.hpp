#pragma once

#include <span>
#include <vector>

namespace demo20 {

inline int sum(const std::vector<int>& values) {
  std::span<const int> view(values.data(), values.size());
  int total = 0;
  for (int value : view) {
    total += value;
  }
  return total;
}

}  // namespace demo20
