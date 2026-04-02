#include <filesystem>
#include <iostream>
#include <map>
#include <optional>
#include <string_view>
#include <tuple>
#include <variant>
#include <vector>

std::optional<int> parse_int(const std::string& s) {
  try {
    return std::stoi(s);
  } catch (...) {
    return std::nullopt;
  }
}

int main() {
  // Structured bindings.
  std::map<std::string, int> score{{"alice", 95}, {"bob", 88}};
  for (const auto& [name, val] : score) {
    std::cout << name << ": " << val << '\n';
  }

  // if-init + optional.
  if (auto v = parse_int("123"); v.has_value()) {
    std::cout << "parsed = " << *v << '\n';
  }

  // std::variant + std::visit.
  std::variant<int, std::string> data = std::string("hppod");
  std::visit([](const auto& x) { std::cout << "variant = " << x << '\n'; }, data);
  data = 2026;
  std::visit([](const auto& x) { std::cout << "variant = " << x << '\n'; }, data);

  // fold expression.
  auto sum = [](auto... xs) { return (xs + ... + 0); };
  std::cout << "sum = " << sum(1, 2, 3, 4, 5) << '\n';

  // string_view.
  std::string_view sv = "demo_cpp17_features";
  std::cout << "string_view size = " << sv.size() << '\n';

  // filesystem.
  std::filesystem::path p = std::filesystem::current_path();
  std::cout << "cwd = " << p.string() << '\n';
  return 0;
}
