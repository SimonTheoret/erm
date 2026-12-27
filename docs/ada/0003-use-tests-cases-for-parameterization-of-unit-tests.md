# 3. Use tests-cases for parameterization of unit tests

Date: 2026-12-27

## Status

Proposed

Supersedes [2. Use parameterezied macro in unit tests](0002-use-parameterezied-macro-in-unit-tests.md)

## Context

Many unit tests use vectors of literal cases in unit tests. This makes it hard
to find exactly which test failed.

## Decision

We add [test-cases](https://docs.rs/test-case/latest/test_case/) as
a new dev dependency and use it throughout our existing unit tests.

## Consequences

We have to rework our current unit tests to make them use the parameterized macro.
