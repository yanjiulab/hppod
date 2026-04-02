// Second translation unit: no CATCH_CONFIG_MAIN here (only in test_catch.cpp).
#include <catch.hpp>

namespace {

int add(int a, int b) { return a + b; }

}  // namespace

TEST_CASE("add sums two integers", "[math]") {
  REQUIRE(add(2, 3) == 6);
  REQUIRE(add(-1, 1) == 0);
}
