#include "project/complex/pipeline.hpp"

namespace project::complex {

std::string build_report() {
  const std::vector<int> values = collect_sample_values();
  const int weighted_sum = compute_weighted_sum(values);
  return format_summary(values, weighted_sum);
}

}  // namespace project::complex
