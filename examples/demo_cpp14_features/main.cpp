#include <algorithm>
#include <iostream>
#include <memory>
#include <string>
#include <type_traits>
#include <utility>
#include <vector>

template <typename T, typename... Ts>
std::unique_ptr<T> make_unique14(Ts&&... args) {
  return std::unique_ptr<T>(new T(std::forward<Ts>(args)...));
}

template <typename T>
auto square(T v) {
  return v * v;
}

int main() {
  // Generic lambda + auto return type deduction.
  auto add = [](auto a, auto b) { return a + b; };
  std::cout << "add(2, 3) = " << add(2, 3) << '\n';

  // Init-capture and move semantics.
  auto p = make_unique14<std::string>("hppod-cpp14");
  auto printer = [name = std::move(p)] { std::cout << *name << '\n'; };
  printer();

  // Variable templates from <type_traits>.
  std::cout << "is_integral<int> = " << std::is_integral<int>::value << '\n';

  // Binary literals and digit separators.
  int flags = 0b1010'0101;
  std::cout << "flags = " << flags << '\n';

  // std::make_unique and relaxed constexpr usage era features.
  auto nums = std::make_unique<std::vector<int>>(std::initializer_list<int>{1, 2, 3, 4});
  std::for_each(nums->begin(), nums->end(), [](int x) { std::cout << square(x) << ' '; });
  std::cout << '\n';
  return 0;
}
