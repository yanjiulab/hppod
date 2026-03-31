#include "project/complex/pipeline.hpp"

namespace project::complex {

int compute_weighted_sum(const std::vector<int>& values) {
  int result = 0;
  for (std::size_t i = 0; i < values.size(); ++i) {
    result += static_cast<int>(i + 1) * values[i];
  }
  return result;
}

}  // namespace project::complex
