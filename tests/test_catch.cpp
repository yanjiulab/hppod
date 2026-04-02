#define CATCH_CONFIG_MAIN
#include <catch.hpp>

#include "project/app.hpp"

TEST_CASE("build_message is non-empty", "[project]") {
  REQUIRE_FALSE(project::build_message().empty());
}