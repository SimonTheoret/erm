format:
    cargo fmt --all
    fd --extension nix --type file --exec-batch nixfmt {}
    shfmt --write .
    ruff format .

format-check:
    cargo fmt --all --check
    fd --extension nix --type file --exec-batch nixfmt --check {}
    shfmt --diff .
    ruff format --check .

check-workspace profile="dev":
    #!/usr/bin/env bash
    set -euo pipefail
    check_crate() {
        cargo check --profile {{quote(profile)}} --locked -p "$1" --all-targets
        dependencies=$(cargo tree --locked -p "$1" --all-features --prefix none)
        if grep -E "^($2) v" <<< "$dependencies"; then
            echo "Unexpected dependency in $1" >&2
            exit 1
        fi
    }
    check_crate erm-ir 'axum|reqwest|erm-record|erm-replay'
    check_crate erm-record 'axum|erm-replay'
    check_crate erm-replay 'axum|reqwest|erm-record'
    # Cargo rejects ambiguous package names when more than one version resolves.
    for dependency in axum http tower-http; do
        cargo tree --workspace --all-features --locked -i "$dependency" > /dev/null
    done

deny:
    cargo deny --workspace --locked check

vet:
    cargo vet --locked

# crev's author: the public web of trust starts from this identity.
crev_root_id := "FYlr8YoYGVvDwHQxqEIs89reKKDy-oWisoO0qXXEfHE"
crev_root_url := "https://github.com/dpc/crev-proofs"
# About 97 of the trusted repositories are reachable.
crev_min_repos := "80"

crev:
    #!/usr/bin/env bash
    set -euo pipefail
    cargo crev repo fetch url {{ crev_root_url }}
    # crev exits 0 when it cannot fetch a repository, which could hide a rejection.
    fetch_log=$(cargo crev repo fetch trusted --for-id {{ crev_root_id }} 2>&1)
    echo "$fetch_log"
    fetched=$(grep -cE '^https://.* (new:|no updates)' <<< "$fetch_log" || true)
    if [[ $fetched -lt {{ crev_min_repos }} ]]; then
        echo "Fetched only $fetched reviewer repositories, expected at least {{ crev_min_repos }}" >&2
        exit 1
    fi
    # Exit code 255 means that some crates are not verified; any other failure is an error.
    unverified=255
    report=$(cargo crev crate verify --for-id {{ crev_root_id }} --all-features --dev-dependencies \
        --force-print-header --show-reviews true --show-issues true) || [[ $? -eq $unverified ]]
    echo "$report"
    if grep '^warn ' <<< "$report" >&2; then
        echo "A trusted reviewer rejects the dependencies above" >&2
        exit 1
    fi

bench:
    cargo bench --locked --bench replay_timing

# Write the text, LCOV, and HTML coverage of the Rust and process integration tests to target/coverage.
coverage:
    #!/usr/bin/env bash
    set -euo pipefail
    export CARGO_TARGET_DIR="$PWD/target/coverage"
    coverage_env=$(cargo llvm-cov show-env --sh)
    eval "$coverage_env"
    cargo llvm-cov clean --workspace
    cargo test --locked --workspace --all-features
    cargo build --locked --all-features
    ERM_BINARY="$CARGO_TARGET_DIR/debug/erm" python3 -B -m unittest discover -v -s tests/integration
    # Without -p, the report covers only the root crate.
    packages=$(cargo metadata --locked --no-deps --format-version 1 |
        python3 -c 'import json, sys; print(*("-p " + p["name"] for p in json.load(sys.stdin)["packages"]))')
    read -ra package_flags <<< "$packages"
    report=(cargo llvm-cov report "${package_flags[@]}")
    rm -rf "$CARGO_TARGET_DIR/html"
    "${report[@]}" --lcov --output-path "$CARGO_TARGET_DIR/lcov.info"
    "${report[@]}" --html --output-dir "$CARGO_TARGET_DIR"
    "${report[@]}" | tee "$CARGO_TARGET_DIR/summary.txt"
