#include <cli/cli.h>
#include <iostream>
#include <memory>

int main() {
  auto root = std::make_unique<cli::Menu>("root");
  root->Insert("hello", [](std::ostream& out) { out << "demo_cli: hello"; });
  std::cout << "demo_cli: command tree created" << std::endl;
  return 0;
}
