#!/bin/bash
# ./build_ipa.sh            -> IPA da ky (TEAM_ID=xxx)
# UNSIGNED=1 ./build_ipa.sh -> IPA chua ky
set -euo pipefail
cd "$(dirname "$0")"
die(){ echo "LỖI: $*" >&2; exit 1; }
GODOT=${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}
command -v xcodebuild >/dev/null || die "Cần macOS + Xcode"
[ -x "$GODOT" ] || die "Không thấy Godot: $GODOT"
if [ -z "${UNSIGNED:-}" ]; then
  : "${TEAM_ID:?Đặt TEAM_ID}"
  sed -i '' "s/ABCDE12345/$TEAM_ID/" export_presets.cfg ios/ExportOptions.plist
fi
rm -rf build; mkdir -p build/ios
python3 tools/fetch_assets.py || true
"$GODOT" --headless --path . --import
"$GODOT" --headless --path . --export-release iOS build/ios/Dem11.ipa
[ -d build/ios/Dem11.xcodeproj ] || die "Godot chưa xuất Xcode project (kiểm tra export templates)"
X=(-project build/ios/Dem11.xcodeproj -scheme Dem11 -configuration Release -sdk iphoneos -destination generic/platform=iOS -archivePath build/Dem11.xcarchive)
if [ -n "${UNSIGNED:-}" ]; then
  xcodebuild "${X[@]}" clean archive CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY=""
  mkdir -p build/Payload
  cp -R build/Dem11.xcarchive/Products/Applications/*.app build/Payload/
  (cd build && zip -qry Dem11-unsigned.ipa Payload)
else
  xcodebuild "${X[@]}" -allowProvisioningUpdates DEVELOPMENT_TEAM="$TEAM_ID" clean archive
  xcodebuild -exportArchive -archivePath build/Dem11.xcarchive -exportPath build/out -exportOptionsPlist ios/ExportOptions.plist -allowProvisioningUpdates
fi
IPA=$(find build -name '*.ipa' | head -1)
[ -s "$IPA" ] || die "Không thấy file IPA"
echo "OK: $IPA"
