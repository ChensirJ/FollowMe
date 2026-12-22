#!/bin/zsh
set -eu
cd "${0:A:h}/.."
d=$(mktemp -d)
cp Sources/*.swift Tests/Live.swift "$d"
sed -i '' '/let args=CommandLine.arguments$/a\
  if args.count>2 {Task{await desk.liveCheck()};return}
' "$d/FollowMe.swift"
swiftc -parse-as-library -swift-version 5 "$d"/*.swift -o "$d/Test"
"$d/Test" "$PWD/FollowMe.app/Contents/Resources/Runtime" "$PWD/Tests/chrome.html"
