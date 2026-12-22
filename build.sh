#!/bin/zsh
set -e
cd "${0:A:h}"
a=FollowMe.app
mkdir -p "$a/Contents/MacOS"
swiftc -O -parse-as-library -swift-version 5 Sources/*.swift -o "$a/Contents/MacOS/FollowMe"
plutil -lint "$a/Contents/Info.plist"
xattr -cr "$a"
codesign --force --sign - "$a"
codesign --verify "$a"
