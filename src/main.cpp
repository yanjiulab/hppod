#include "project/app.hpp"
#include "project/complex/pipeline.hpp"

#include <iostream>

int main() {
  std::cout << project::build_message() << '\n';
  std::cout << project::complex::build_report() << '\n';
  return 0;
}
