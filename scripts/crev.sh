#!/usr/bin/env bash
# Fail if a reviewer in the web of trust rejects a dependency. Needs the network.
set -euo pipefail
# crev's author: the public web of trust starts from this identity.
root_id=FYlr8YoYGVvDwHQxqEIs89reKKDy-oWisoO0qXXEfHE
root_url=https://github.com/dpc/crev-proofs
# About 97 of the trusted repositories are reachable.
min_repos=80

cargo crev repo fetch url "$root_url"
# crev exits 0 when it cannot fetch a repository, which could hide a rejection.
fetch_log=$(cargo crev repo fetch trusted --for-id "$root_id" 2>&1)
echo "$fetch_log"
fetched=$(grep -cE '^https://.* (new:|no updates)' <<<"$fetch_log" || true)
if [[ $fetched -lt $min_repos ]]; then
	echo "Fetched only $fetched reviewer repositories, expected at least $min_repos" >&2
	exit 1
fi
# Exit code 255 means that some crates are not verified; any other failure is an error.
unverified=255
report=$(cargo crev crate verify --for-id "$root_id" --all-features --dev-dependencies \
	--force-print-header --show-reviews true --show-issues true) || [[ $? -eq $unverified ]]
echo "$report"
if grep '^warn ' <<<"$report" >&2; then
	echo "A trusted reviewer rejects the dependencies above" >&2
	exit 1
fi
