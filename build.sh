#!/bin/zsh
set -eu
cd "${0:A:h}"

if [[ ! -d Runtime || ! -x Runtime/node ]]; then
  echo "Missing Runtime/node. Run ./prepare-runtime.sh first." >&2
  exit 1
fi

short_version=$(plutil -extract CFBundleShortVersionString raw FollowMe.app/Contents/Info.plist)
current_build=$(plutil -extract CFBundleVersion raw FollowMe.app/Contents/Info.plist)
build_version="${1:-$current_build}"
[[ "$build_version" == <-> ]] || { echo "Build version must be numeric: $build_version" >&2; exit 2; }

identity="${FOLLOWME_SIGN_ID:--}"
if [[ "$identity" != "-" ]]; then
  security find-identity -v -p codesigning | grep -Fq "$identity" || {
    echo "Signing identity unavailable: $identity (refusing silent ad-hoc fallback)" >&2
    exit 3
  }
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

app="$tmp/FollowMe.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp FollowMe.app/Contents/Info.plist "$app/Contents/"
plutil -replace CFBundleShortVersionString -string "$short_version" "$app/Contents/Info.plist"
plutil -replace CFBundleVersion -string "$build_version" "$app/Contents/Info.plist"
plutil -replace CFBundleDevelopmentRegion -string en "$app/Contents/Info.plist"
plutil -replace CFBundleLocalizations -json '["en","zh-Hans"]' "$app/Contents/Info.plist"
plutil -lint "$app/Contents/Info.plist" >/dev/null

cp FollowMe.app/Contents/Resources/FollowMe.icns "$app/Contents/Resources/"
ditto --norsrc --noextattr Resources "$app/Contents/Resources"
ditto --norsrc --noextattr Runtime "$app/Contents/Resources/Runtime"

swiftc -O -parse-as-library -swift-version 5 Sources/*.swift -o "$app/Contents/MacOS/FollowMe"
xattr -cr "$app"

if [[ "$identity" == "-" ]]; then
  codesign --force --sign - "$app"
  codesign --verify --strict "$app"
  zip_name="FollowMe-${short_version}-local-arm64.zip"
else
  codesign --force --timestamp=none --sign "$identity" "$app"
  codesign --verify --strict --deep "$app"
  zip_name="FollowMe-${short_version}-build${build_version}-arm64.zip"
fi

rm -rf FollowMe.app/Contents/MacOS FollowMe.app/Contents/_CodeSignature FollowMe.app/Contents/Resources/Runtime
ditto --norsrc --noextattr "$app" FollowMe.app
xattr -cr FollowMe.app
codesign --verify --strict --deep FollowMe.app

ditto -c -k --norsrc --noextattr --keepParent "$app" "$zip_name"
shasum -a 256 "$zip_name" > "${zip_name}.sha256"
echo "Built and verified: FollowMe.app (v${short_version} build ${build_version}) -> ${zip_name}"
