#include <sigslot/signal.hpp>
#include <iostream>

int main() {
  sigslot::signal<int> sig;
  sig.connect([](int v) { std::cout << "demo_sigslot: " << v << std::endl; });
  sig(42);
  return 0;
}
