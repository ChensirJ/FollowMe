#!/bin/zsh
set -eu
cd "${0:A:h}/.."
tmp=$(mktemp -d)
cp "${1:-Sources}"/*.swift Tests/Online30.swift "$tmp"
sed -i '' '/let args=CommandLine.arguments$/a\
  if args.count==2 {Task{await desk.online30()};return}
' "$tmp/FollowMe.swift"
swiftc -parse-as-library -swift-version 5 "$tmp"/*.swift -o "$tmp/Test"
"$tmp/Test" "$PWD"
