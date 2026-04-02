#pragma once

#include <string>
#include <vector>

namespace project::complex {

std::vector<int> collect_sample_values();
int compute_weighted_sum(const std::vector<int>& values);
std::string format_summary(const std::vector<int>& values, int weighted_sum);
std::string build_report();

}  // namespace project::complex
