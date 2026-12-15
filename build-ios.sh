#!/usr/bin/env bash
# Builds Siege Lines for iPhone from the Unity source in tgopinath/siege-lines.
#   ./build-ios.sh            Unity exports the Xcode project, then xcodebuild builds it for iPhone (unsigned)
#   ./build-ios.sh --export   only export the Xcode project (open xcode/Unity-iPhone.xcodeproj to sign and run)
# Needs Unity 6000.6.12f1 with iOS Build Support, a signed-in Unity licence, and Xcode. Unity's iOS player
# library is far over GitHub's file limit, so the Xcode project is generated here instead of being committed.
set -euo pipefail
cd "$(dirname "$0")"
UNITY="${UNITY_PATH:-/Applications/Unity/Hub/Editor/6000.6.12f1/Unity.app/Contents/MacOS/Unity}"
[ -x "$UNITY" ] || { echo "Unity 6000.6.12f1 not found; set UNITY_PATH." >&2; exit 1; }
SOURCE_REPO="https://github.com/tgopinath/siege-lines.git"
SOURCE_REF="${SOURCE_REF:-6f2cb552bc3d305b3c09e6a5cddbff1f694b472c}"
MODE="${1:-}"

if [ ! -d game/.git ]; then git clone -q "$SOURCE_REPO" game; fi
git -C game fetch -q origin "$SOURCE_REF" && git -C game checkout -q -f --detach FETCH_HEAD && git -C game clean -fdq
if [ -x ./ios-prepare.sh ]; then ./ios-prepare.sh; fi
mkdir -p game/Assets/Editor && cp IOSBuild.cs game/Assets/Editor/IOSBuild.cs   # Assets/Editor is the game's editor assembly

rm -rf xcode && mkdir -p logs
echo "Unity is exporting the Xcode project (log: logs/unity.log)..."
"$UNITY" -batchmode -nographics -projectPath "$PWD/game" -buildTarget iOS \
  -executeMethod IOSBuild.BuildXcodeProject -logFile "$PWD/logs/unity.log" \
  || { tail -40 logs/unity.log; exit 1; }
[ "$MODE" = "--export" ] && { echo "Exported: xcode/Unity-iPhone.xcodeproj"; exit 0; }

xcodebuild -project xcode/Unity-iPhone.xcodeproj -scheme Unity-iPhone -configuration Release \
  -destination 'generic/platform=iOS' -derivedDataPath build CODE_SIGNING_ALLOWED=NO build
echo "Built: build/Build/Products/"
