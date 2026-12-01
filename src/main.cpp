// SPDX-FileCopyrightText: 2022-2026 Ryan Sherlock
// SPDX-License-Identifier: MIT

// The application: greets each name on the command line, or the world when
// there is none. A starting point: replace it with the application's own.

#include <app/greeting.hpp>

#include "profiling.hpp"

#include <cstddef>
#include <cstdio>
#include <cstdlib>
#include <exception>
#include <print>
#include <ranges>
#include <span>
#include <string_view>

int main(int argc, char* argv[])
{
    // Printing can throw; the error goes to stderr instead of ending the
    // process with std::terminate.
    try {
        const std::span arguments(argv, static_cast<std::size_t>(argc));
        if (arguments.size() < 2) {
            std::println("{}", app::greet(""));
        }
        for (const std::string_view name : arguments | std::views::drop(1)) {
            APP_ZONE;
            std::println("{}", app::greet(name));
            APP_FRAME;
        }
        // The handler only runs if writing to stdout fails, which no test can
        // arrange reliably, so coverage leaves it out.
        // GCOVR_EXCL_START
    } catch (const std::exception& error) {
        std::fputs(error.what(), stderr);
        std::fputs("\n", stderr);
        return EXIT_FAILURE;
    }
    // GCOVR_EXCL_STOP
    return EXIT_SUCCESS;
}
