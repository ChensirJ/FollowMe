#!/bin/zsh
set -eu
cd "${0:A:h}/.."
tmp=$(mktemp -d)
cp Sources/*.swift "$tmp/"
cp Tests/Interaction.swift.test "$tmp/Regression.swift"
sed -i '' '/^  desk.capsule=w/a\
  Task{try? await Task.sleep(nanoseconds:300000000);await self.regression()};
' "$tmp/FollowMe.swift"
swiftc -parse-as-library -swift-version 5 "$tmp"/*.swift -o "$tmp/Regression"
"$tmp/Regression"
