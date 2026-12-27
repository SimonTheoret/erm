# 2. Use parameterezied macro in unit tests

Date: 2026-12-27

## Status

Superseded

Superseded by [3. Use tests-cases for parameterization of unit tests](0003-use-tests-cases-for-parameterization-of-unit-tests.md)

## Context

Many unit tests use vectors of literal cases in unit tests. This makes it hard
to find exactly which test failed.

## Decision

We add [parameterized](https://docs.rs/parameterized/latest/parameterized/) as
a new dev dependency and use it throughout our existing unit tests.

## Consequences

We have to rework our current unit tests to make them use the parameterized macro.
