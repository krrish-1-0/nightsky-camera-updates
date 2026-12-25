#!/usr/bin/env bash
# Usage: ./publish-update.sh <versionCode> <versionName> <release notes>
# Publishes a new GitHub Release on the public nightsky-camera-updates repo
# and updates version.json so the in-app checker offers the new APK.
set -euo pipefail

VERSION_CODE="$1"
VERSION_NAME="$2"
NOTES="${3:-Bug fixes and improvements.}"
REPO="krrish-1-0/nightsky-camera-updates"
SRC_APK_DIR="C:/Users/kapta/Documents/Qoder/2026-12-25/3676424f/nightsky/NightSkyCameraStudio/app/build/outputs/apk/debug"
TAG="v${VERSION_NAME}"

cd "$(dirname "$0")"
cp "$SRC_APK_DIR/app-arm64-v8a-debug.apk" NightSky-arm64-v8a.apk
cp "$SRC_APK_DIR/app-armeabi-v7a-debug.apk" NightSky-armeabi-v7a.apk
cp "$SRC_APK_DIR/app-universal-debug.apk" NightSky-universal.apk

gh release create "$TAG" NightSky-arm64-v8a.apk NightSky-universal.apk NightSky-armeabi-v7a.apk \
  --repo "$REPO" --title "NightSky Camera Studio v${VERSION_NAME}" --notes "$NOTES" --latest
gh release edit "$TAG" --repo "$REPO" --draft=false --latest

BASE_URL="https://github.com/${REPO}/releases/download/${TAG}"
cat > version.json <<EOF
{
  "latest_version": ${VERSION_CODE},
  "version_name": "${VERSION_NAME}",
  "apk_url": "${BASE_URL}/NightSky-arm64-v8a.apk",
  "apk_url_universal": "${BASE_URL}/NightSky-universal.apk",
  "apk_url_armeabi_v7a": "${BASE_URL}/NightSky-armeabi-v7a.apk",
  "release_notes": "${NOTES}"
}
EOF

git add version.json
git commit -m "Update version.json to ${VERSION_NAME} (${VERSION_CODE})"
git push origin main
echo "Published ${TAG} and updated version.json."
