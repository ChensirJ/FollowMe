#!/bin/zsh
set -eu
cd "${0:A:h}"
tmp=$(mktemp -d)
a="$tmp/FollowMe.app"
mkdir -p "$a/Contents/MacOS" "$a/Contents/Resources"
cp FollowMe.app/Contents/Info.plist "$a/Contents/"
cp FollowMe.app/Contents/Resources/FollowMe.icns "$a/Contents/Resources/"
ditto --norsrc --noextattr Resources "$a/Contents/Resources"
ditto Runtime "$a/Contents/Resources/Runtime"
swiftc -O -parse-as-library -swift-version 5 Sources/*.swift -o "$a/Contents/MacOS/FollowMe"
plutil -lint "$a/Contents/Info.plist"
xattr -cr "$a"
codesign --force --sign "${FOLLOWME_SIGN_ID:--}" "$a"
codesign --verify --strict "$a"
ditto --noextattr "$a" FollowMe.app
codesign --verify FollowMe.app
ditto -c -k --norsrc --noextattr --keepParent "$a" FollowMe-3.0.0-local-arm64.zip
