#include <algorithm>
#include <concepts>
#include <coroutine>
#include <iostream>
#include <numeric>
#include <ranges>
#include <string>
#include <vector>

template <typename T>
concept Number = std::integral<T> || std::floating_point<T>;

template <Number T>
T twice(T v) {
  return v * 2;
}

struct Generator {
  struct promise_type {
    int current_value = 0;
    Generator get_return_object() {
      return Generator{
          std::coroutine_handle<promise_type>::from_promise(*this)};
    }
    std::suspend_always initial_suspend() noexcept { return {}; }
    std::suspend_always final_suspend() noexcept { return {}; }
    std::suspend_always yield_value(int value) noexcept {
      current_value = value;
      return {};
    }
    void return_void() {}
    void unhandled_exception() { std::terminate(); }
  };

  std::coroutine_handle<promise_type> h;
  ~Generator() {
    if (h) h.destroy();
  }
  bool next() {
    if (!h || h.done()) return false;
    h.resume();
    return !h.done();
  }
  int value() const { return h.promise().current_value; }
};

Generator range3(int start) {
  co_yield start;
  co_yield start + 1;
  co_yield start + 2;
}

int main() {
  // Concepts.
  std::cout << "twice(21) = " << twice(21) << '\n';

  // Ranges pipeline.
  std::vector<int> nums{1, 2, 3, 4, 5, 6, 7, 8};
  auto view = nums | std::views::filter([](int x) { return x % 2 == 0; })
              | std::views::transform([](int x) { return x * x; });
  std::cout << "even squares: ";
  for (int v : view) std::cout << v << ' ';
  std::cout << '\n';

  // Coroutines.
  std::cout << "coroutine values: ";
  auto g = range3(10);
  while (g.next()) std::cout << g.value() << ' ';
  std::cout << '\n';

  // std::erase_if (C++20).
  std::vector<std::string> words{"hppod", "demo", "cxx20", "alpha"};
  std::erase_if(words, [](const std::string& w) { return w.size() < 5; });
  std::cout << "remaining words = " << words.size() << '\n';
  return 0;
}
