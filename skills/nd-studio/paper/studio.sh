#!/bin/bash
set -eu
dir=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
xcrun swiftc "$dir/Theme.swift" "$dir/ProofPlate.swift" "$dir/ThemeQR.swift" "$dir/main.swift" -o "$tmp/proof"
"$tmp/proof" "$@"
