#!/usr/bin/env bash
# UI-приёмка на iPhone Simulator с чистым профилем.
# При необходимости укажите DEVICE_ID UUID нужного симулятора.
set -euo pipefail
cd "$(dirname "$0")/.."

DEVICE_ID="${DEVICE_ID:-$(xcrun simctl list devices available -j | python3 -c '
import json, sys
runtimes = json.load(sys.stdin)["devices"]
def version(key):
    return tuple(map(int, key.split(".iOS-")[-1].split("-")))
for runtime in sorted((r for r in runtimes if ".iOS-" in r), key=version, reverse=True):
    phones = [d for d in runtimes[runtime] if d["name"].startswith("iPhone")]
    if phones:
        device = next((d for d in phones if d["name"] == "iPhone 17 Pro"), phones[0])
        print(device["udid"])
        break
')}"
if [ -z "$DEVICE_ID" ]; then
  echo "Нет доступного iPhone Simulator. Установите образ iOS в Xcode → Settings → Components." >&2
  exit 1
fi

mkdir -p build
RESULT_PATH="build/ui-$(date +%Y%m%d-%H%M%S).xcresult"
xcrun simctl list devices available | grep -F "$DEVICE_ID"
xcrun simctl bootstatus "$DEVICE_ID" -b

# Сначала собираем и запускаем само приложение, чтобы сохранить независимый снимок запуска.
xcodebuild build-for-testing \
  -project Breathe.xcodeproj \
  -scheme BreatheUIAcceptance \
  -destination "platform=iOS Simulator,id=$DEVICE_ID" \
  -derivedDataPath build/ui-derived-data \
  CODE_SIGNING_ALLOWED=NO
xcrun simctl install "$DEVICE_ID" build/ui-derived-data/Build/Products/Debug-iphonesimulator/Breathe.app
xcrun simctl launch "$DEVICE_ID" ru.hse.mad.breathe
sleep 3
xcrun simctl io "$DEVICE_ID" screenshot build/ui-launch.png

xcodebuild test-without-building \
  -project Breathe.xcodeproj \
  -scheme BreatheUIAcceptance \
  -destination "platform=iOS Simulator,id=$DEVICE_ID" \
  -parallel-testing-enabled NO \
  -derivedDataPath build/ui-derived-data \
  -resultBundlePath "$RESULT_PATH" \
  CODE_SIGNING_ALLOWED=NO \
  2>&1 | tee build/ui-test-log.txt
