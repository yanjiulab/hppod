#include "project/complex/pipeline.hpp"
#include "collectors.hpp"

#include <iostream>

namespace project::complex {

std::vector<int> collect_sample_values() {
  return {3, 5, 8, 13, 21};
}

collectors::SampleCollector::SampleCollector() {
  std::cout << "SampleCollector constructor" << std::endl;
}

collectors::SampleCollector::~SampleCollector() {
  std::cout << "SampleCollector destructor" << std::endl;
}

}  // namespace project::complex
