#!/usr/bin/env bash
# Compile each library crate alone and check that it does not depend on its siblings' internals.
# Usage: check-workspace.sh [cargo profile]
set -euo pipefail
profile=${1:-dev}

# Usage: check_crate <package> <regex of forbidden dependencies>
check_crate() {
	local package=$1 forbidden=$2 dependencies
	cargo check --profile "$profile" --locked --package "$package" --all-targets
	dependencies=$(cargo tree --locked --package "$package" --all-features --prefix none)
	if grep -E "^($forbidden) v" <<<"$dependencies"; then
		echo "Unexpected dependency in $package" >&2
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
