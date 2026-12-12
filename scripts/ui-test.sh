#!/usr/bin/env bash
# UI-приёмка на iPhone Simulator с чистым профилем.
# При необходимости укажите DEVICE_ID UUID нужного симулятора.
set -euo pipefail
cd "$(dirname "$0")/.."

DEVICE_ID="${DEVICE_ID:-$(xcrun simctl list devices available -j | python3 -c 'import json, sys; devices = [d for runtime in json.load(sys.stdin)["devices"].values() for d in runtime if d["name"].startswith("iPhone")]; print(next((d["udid"] for d in devices if d["name"] == "iPhone 17"), devices[0]["udid"] if devices else ""))')}"
if [ -z "$DEVICE_ID" ]; then
  echo "Нет доступного iPhone Simulator. Установите образ iOS в Xcode → Settings → Components." >&2
  exit 1
fi

mkdir -p build
RESULT_PATH="build/ui-$(date +%Y%m%d-%H%M%S).xcresult"
xcrun simctl list devices available | grep -F "$DEVICE_ID"
xcodebuild test \
  -project Breathe.xcodeproj \
  -scheme BreatheUIAcceptance \
  -destination "platform=iOS Simulator,id=$DEVICE_ID" \
  -parallel-testing-enabled NO \
  -derivedDataPath build/ui-derived-data \
  -resultBundlePath "$RESULT_PATH" \
  CODE_SIGNING_ALLOWED=NO \
  2>&1 | tee build/ui-test-log.txt
