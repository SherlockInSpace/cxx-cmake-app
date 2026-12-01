// SPDX-FileCopyrightText: 2022-2026 Ryan Sherlock
// SPDX-License-Identifier: MIT

#include <app/greeting.hpp>

#include <gtest/gtest.h>

namespace {

TEST(greeting, greetsByName)
{
    EXPECT_EQ("Hello, Ada!", app::greet("Ada"));
}

TEST(greeting, greetsTheWorldWithoutAName)
{
    EXPECT_EQ("Hello, world!", app::greet(""));
}

} // namespace
