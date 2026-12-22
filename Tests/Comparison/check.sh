#!/bin/zsh
set -eu
cd "${0:A:h}/../.."
tmp=$(mktemp -d)
sed '/^extension Desk/,$d' Sources/Locator.swift > "$tmp/Locator.swift"
swiftc -parse-as-library "$tmp/Locator.swift" Tests/Comparison/Checks.swift -o "$tmp/check"
"$tmp/check"
