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
    scripts/check-workspace.sh {{quote(profile)}}

deny:
    cargo deny --workspace --locked check

# Needs the network for the current advisories and yanked crates.
advisories:
    cargo deny --workspace --locked check advisories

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
    scripts/coverage.sh
