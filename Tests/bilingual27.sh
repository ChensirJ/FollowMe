#!/bin/zsh
set -eu
cd "${0:A:h}/.."
mkdir -p Reports/27
tmp=$(mktemp -d)
cp "${1:-Sources}"/*.swift Tests/Online30.swift Tests/Bilingual27.swift "$tmp"
sed -i '' '/let args=CommandLine.arguments$/a\
  if args.count>=2 {Task{await desk.bilingual27()};return}
' "$tmp/FollowMe.swift"
swiftc -parse-as-library -swift-version 5 "$tmp"/*.swift -o "$tmp/Test"
for lang in zh-Hans en;do
 "$tmp/Test" "$PWD" -AppleLanguages "($lang)" >"Reports/27/$lang.log" 2>"Reports/27/$lang.err" || echo "failure $lang"
 cat "Reports/27/$lang.log"
done
