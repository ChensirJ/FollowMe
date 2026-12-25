#!/bin/zsh
set -eu
cd "${0:A:h}"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

echo "==> Checking Info.plist"
plutil -lint FollowMe.app/Contents/Info.plist

echo "==> Typechecking & compiling full app target"
swiftc -O -parse-as-library -swift-version 5 Sources/*.swift -o "$tmp/FollowMe"

for suite in Language30 Language27 Language28; do
  echo "==> Running $suite (en & zh-Hans)"
  swiftc -swift-version 5 Sources/Language.swift Sources/Advanced.swift "Tests/${suite}.swift" -o "$tmp/$suite"
  "$tmp/$suite" -AppleLanguages '(en)'
  "$tmp/$suite" -AppleLanguages '(zh-Hans)'
done

echo "==> Running VoiceGate29"
swiftc -swift-version 5 Sources/Voice.swift Tests/VoiceGate29.swift -o "$tmp/VoiceGate29"
"$tmp/VoiceGate29"

echo "==> Running SmartAgent32"
cp Sources/SmartAgent.swift "$tmp/KeyMapOnly.swift"
sed -i '' '/^extension Desk {/,$d' "$tmp/KeyMapOnly.swift"
swiftc -parse-as-library -swift-version 5 Sources/Language.swift Sources/Advanced.swift Sources/Speech.swift Sources/Brain.swift "$tmp/KeyMapOnly.swift" Tests/SmartAgent32.swift -o "$tmp/SmartAgent32"
"$tmp/SmartAgent32"

echo "All checks passed."
