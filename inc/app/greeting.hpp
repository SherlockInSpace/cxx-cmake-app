// SPDX-FileCopyrightText: 2022-2026 Ryan Sherlock
// SPDX-License-Identifier: MIT

#pragma once

#include <string>
#include <string_view>

namespace app {

/**
 * @brief Greets someone. A starting point: replace it with the application's
 * own logic.
 *
 * @param[in] name who to greet; an empty name greets the world.
 * @return "Hello, <name>!"
 */
[[nodiscard]] std::string greet(std::string_view name);

} // namespace app
