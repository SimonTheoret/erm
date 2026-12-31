# Each check runs as a flake check if Nix is installed, or else with the tools in PATH.
# Nix sees only the files that git tracks.

# The flake does not support Intel Macs.
has_nix := if os() + arch() == "macosx86_64" { "false" } else { `command -v nix > /dev/null && echo true || echo false` }
# These checks exist only on Linux.
has_linux_nix := if os() == "linux" { has_nix } else { "false" }
nix_system := arch() + "-" + if os() == "macos" { "darwin" } else { os() }
nix := "nix --extra-experimental-features 'nix-command flakes'"
nix_build := nix + " build --print-build-logs"
# Runs a tool that needs the network, which a flake check cannot use.
online := if env("IN_NIX_SHELL", "") != "" { "" } else if has_nix == "true" { nix + " develop .#online --command" } else { "" }

[private]
default:
    @just --list

[private]
check name fallback use_nix=has_nix:
    {{ if use_nix == "true" { nix_build + " --no-link .#checks." + nix_system + "." + name } else { fallback } }}

# Run the checks. Not included: `integration`, `coverage` and `crev`.
all: fmt nixfmt shfmt ruff ty tix actionlint clippy workspace test deny vet audit process-integration

format:
    cargo fmt --all
    fd --extension nix --type file --exec-batch nixfmt {}
    shfmt --write .
    ruff format .

fmt: (check "fmt" "cargo fmt --all --check")

nixfmt: (check "nixfmt" "fd --extension nix --type file --exec-batch nixfmt --check {}")

shfmt: (check "shfmt" "shfmt --diff .")

ruff: (check "ruff" "ruff check . && ruff format --check .")

# Without Nix, echo.py is checked without the types of its `requests` dependency.
ty: (check "ty" "ty check --error-on-warning && ty check --error-on-warning --ignore unresolved-import --python-version 3.13 tests/integration/echo.py")

# Type-check the Nix files.
tix: (check "tix" "scripts/check-tix.sh")

actionlint: (check "actionlint" "actionlint")

clippy: (check "clippy" "cargo clippy --locked --workspace --all-targets --all-features -- -D warnings")

# Check the boundaries between the crates.
workspace: (check "workspace" "RUSTFLAGS='-D warnings' scripts/check-workspace.sh")

test: (check "test" "export RUSTFLAGS='-D warnings'; cargo test --locked --workspace && cargo test --locked --workspace --all-features")

# Check the policy of deny.toml, including the current advisories.
deny: advisories (check "cargo-deny" "cargo deny --workspace --locked check bans licenses sources")

vet: (check "cargo-vet" "cargo vet --locked")

audit: (check "cargo-audit" "cargo audit --deny unsound")

# Test the binary with the Python process tests.
process-integration: (check "process-integration" "cargo build --locked --features json --target-dir target && ERM_BINARY=target/debug/erm python3 -B -m unittest discover -v -s tests/integration" has_linux_nix)

# Test ERM in NixOS virtual machines. Needs Nix.
integration: (check "integration" "echo 'This check needs Nix on Linux' >&2; exit 1" has_linux_nix)

# Write the text, LCOV, and HTML coverage to target/coverage.
coverage:
    #!/usr/bin/env bash
    set -euo pipefail
    if [[ {{ has_linux_nix }} != true ]]; then
        exec scripts/coverage.sh
    fi
    report=$({{ nix_build }} --no-link --print-out-paths .#checks.{{ nix_system }}.coverage)
    rm -rf target/coverage/html
    mkdir -p target/coverage
    cp -r --no-preserve=mode "$report"/. target/coverage

# Needs the network for the current advisories and yanked crates.
advisories:
    {{ online }} cargo deny --workspace --locked check advisories

# Needs the network for the public web of trust.
crev:
    {{ online }} scripts/crev.sh

bench:
    cargo bench --locked --bench replay_timing
