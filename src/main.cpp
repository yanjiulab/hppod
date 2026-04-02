#include "project/app.hpp"
#include "project/complex/pipeline.hpp"
#include "config.h"

#include <iostream>

int main() {
  std::cout << "project: " << HPPOD_PROJECT_NAME << '\n';
  std::cout << "version: " << HPPOD_PROJECT_VERSION << '\n';
  std::cout << "build_time: " << HPPOD_PROJECT_BUILD_TIME << '\n';
  std::cout << "git_commit: " << HPPOD_PROJECT_GIT_COMMIT << '\n';
  std::cout << project::build_message() << '\n';
  std::cout << project::complex::build_report() << '\n';
  return 0;
}
