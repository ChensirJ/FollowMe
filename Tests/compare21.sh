#!/bin/zsh
set -eu
cd "${0:A:h}/.."
tmp=$(mktemp -d)
cp "${1:-Sources}"/*.swift Tests/Compare21.swift "$tmp"
sed -i '' '/let args=CommandLine.arguments$/a\
  if args.count==2 {Task{await desk.compare21()};return}
' "$tmp/FollowMe.swift"
swiftc -O -parse-as-library -swift-version 5 "$tmp"/*.swift -o "$tmp/Test"
"$tmp/Test" "$PWD"
