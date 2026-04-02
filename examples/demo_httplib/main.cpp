#include <httplib.h>
#include <iostream>

int main() {
  httplib::Headers headers = {{"X-Demo", "hppod"}};
  std::cout << "demo_httplib: headers=" << headers.size() << std::endl;
  return 0;
}
