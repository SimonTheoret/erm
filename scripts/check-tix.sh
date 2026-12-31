#!/usr/bin/env bash
# `tix check` succeeds despite warnings, and its summary does not count those about tix.toml.
set -euo pipefail

status=0
report=$(tix check 2>&1) || status=$?
echo "$report"
if [[ $status != 0 ]]; then
	exit "$status"
fi
if grep -qi 'warning:' <<<"$report" || ! grep -q ' 0 errors, 0 warnings$' <<<"$report"; then
	echo "tix reported warnings" >&2
	exit 1
fi
