#include "project/app.hpp"

#include <iostream>

int main() {
  std::cout << "[example] " << project::build_message() << '\n';
  return 0;
}
