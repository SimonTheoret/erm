#!/usr/bin/env bash
# Write the text, LCOV, and HTML coverage of the Rust and process integration tests.
# Usage: coverage.sh [--dependencies-only]
# target/coverage receives summary.txt, lcov.info, and html/.
set -euo pipefail
# Ignore an inherited target directory: this script deletes the old report.
export CARGO_TARGET_DIR="$PWD/target/coverage"
coverage_env=$(cargo llvm-cov show-env --sh)
eval "$coverage_env"

if [[ ${1:-} == --dependencies-only ]]; then
	cargo test --locked --workspace --all-features --no-run
	cargo build --locked --all-features
	exit
fi

cargo llvm-cov clean --workspace
cargo test --locked --workspace --all-features
cargo build --locked --all-features
ERM_BINARY="$CARGO_TARGET_DIR/debug/erm" python3 -B -m unittest discover -v -s tests/integration
# Without -p, the report covers only the root crate.
packages=$(cargo metadata --locked --no-deps --format-version 1 |
	python3 -c 'import json, sys; print(*("-p " + p["name"] for p in json.load(sys.stdin)["packages"]))')
read -ra package_flags <<<"$packages"
report=(cargo llvm-cov report "${package_flags[@]}")
rm -rf "$CARGO_TARGET_DIR/html"
"${report[@]}" --lcov --output-path "$CARGO_TARGET_DIR/lcov.info"
# Codecov matches files by their path in the repository.
sed -i.bak "s|^SF:$PWD/|SF:|" "$CARGO_TARGET_DIR/lcov.info"
rm "$CARGO_TARGET_DIR/lcov.info.bak"
"${report[@]}" --html --output-dir "$CARGO_TARGET_DIR"
"${report[@]}" | tee "$CARGO_TARGET_DIR/summary.txt"
