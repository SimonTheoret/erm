#!/usr/bin/env bash
# Compile each library crate alone and check that it does not depend on its siblings' internals.
# Usage: check-workspace.sh [cargo profile]
set -euo pipefail
profile=${1:-dev}

check_crate() {
	cargo check --profile "$profile" --locked -p "$1" --all-targets
	dependencies=$(cargo tree --locked -p "$1" --all-features --prefix none)
	if grep -E "^($2) v" <<<"$dependencies"; then
		echo "Unexpected dependency in $1" >&2
		exit 1
	fi
}

check_crate erm-ir 'axum|reqwest|erm-record|erm-replay'
check_crate erm-record 'axum|erm-replay'
check_crate erm-replay 'axum|reqwest|erm-record'
# Cargo rejects ambiguous package names when more than one version resolves.
for dependency in axum http tower-http; do
	cargo tree --workspace --all-features --locked -i "$dependency" >/dev/null
done
