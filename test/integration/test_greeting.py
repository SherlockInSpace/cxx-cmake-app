# SPDX-FileCopyrightText: 2022-2026 Ryan Sherlock
# SPDX-License-Identifier: MIT

"""The application as a user runs it: one greeting per name on stdout."""


def test_greets_each_name(run_app):
    result = run_app("Ada", "Grace")
    assert result.returncode == 0
    assert result.stdout.splitlines() == ["Hello, Ada!", "Hello, Grace!"]
    assert result.stderr == ""


def test_greets_the_world_without_a_name(run_app):
    result = run_app()
    assert result.returncode == 0
    assert result.stdout.splitlines() == ["Hello, world!"]
