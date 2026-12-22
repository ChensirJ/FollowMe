#!/bin/zsh
set -eu
cd "${0:A:h}/.."
d=$(mktemp -d)
cp Sources/*.swift Tests/VoiceBench.swift "$d/"
sed -i '' '/let args=CommandLine.arguments$/a\
  if args.count==2 {Task{try! await desk.voiceBench();exit(0)};return}
' "$d/FollowMe.swift"
swiftc -O -parse-as-library -swift-version 5 "$d"/*.swift -o "$d/audio"
"$d/audio" "$PWD/Tests"
