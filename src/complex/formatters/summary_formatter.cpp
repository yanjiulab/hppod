#include "project/complex/pipeline.hpp"

#include <sstream>

namespace project::complex {

std::string format_summary(const std::vector<int>& values, int weighted_sum) {
  std::ostringstream oss;
  oss << "values=[";
  for (std::size_t i = 0; i < values.size(); ++i) {
    if (i != 0) {
      oss << ",";
    }
    oss << values[i];
  }
  oss << "] weighted_sum=" << weighted_sum;
  return oss.str();
}

}  // namespace project::complex
