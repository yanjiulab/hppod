#include <nlohmann/json.hpp>
#include <iostream>

int main() {
  nlohmann::json j = {
      {"name", "hppod"},
      {"kind", "demo_nlohmann"},
  };
  std::cout << j.dump() << std::endl;
  return 0;
}
