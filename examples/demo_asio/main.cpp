#include <asio.hpp>
#include <iostream>

int main() {
  asio::io_context io;
  asio::post(io, [] { std::cout << "demo_asio: task posted" << std::endl; });
  io.run();
  return 0;
}
