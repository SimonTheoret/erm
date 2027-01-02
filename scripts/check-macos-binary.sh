#!/usr/bin/env bash
set -euo pipefail
binary=$1 expected_version=$2

expected_libraries="\
/System/Library/Frameworks/CoreFoundation.framework/Versions/A/CoreFoundation
/System/Library/Frameworks/Security.framework/Versions/A/Security
/System/Library/Frameworks/SystemConfiguration.framework/Versions/A/SystemConfiguration
/usr/lib/libSystem.B.dylib"

list_libraries() {
	llvm-readobj --needed-libs "$binary" |
		awk '/^NeededLibraries \[/ { inside = 1; next } /^\]/ { inside = 0 } inside { print $1 }'
}

read_oldest_version() {
	llvm-readobj --macho-version-min "$binary" | awk '$1 == "Version:" { print $2 }'
}

libraries=$(list_libraries)
if [[ $libraries != "$expected_libraries" ]]; then
	echo "$binary does not load the expected macOS libraries:" >&2
	diff --unified --label expected --label actual \
		<(echo "$expected_libraries") <(echo "$libraries") >&2 || true
	echo "If every Mac has the new ones, update expected_libraries in scripts/check-macos-binary.sh." >&2
	exit 1
fi

version=$(read_oldest_version)
if [[ $version != "$expected_version" ]]; then
	echo "$binary needs macOS $version instead of $expected_version." >&2
	exit 1
fi
