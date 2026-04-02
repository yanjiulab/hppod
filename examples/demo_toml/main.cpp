#include <iostream>
#include <toml.hpp>

int main() {
  const auto parsed = toml::parse("name = \"hppod\"\n");
  std::cout << toml::find<std::string>(parsed, "name") << std::endl;
  return 0;
}
