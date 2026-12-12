#!/usr/bin/env bash
# Запуск всех автотестов на симуляторе iPhone.
# Использование: ./scripts/test.sh            (симулятор выбирается сам)
#                DEVICE="iPhone 17" ./scripts/test.sh
set -euo pipefail
cd "$(dirname "$0")/.."

DEVICE="${DEVICE:-$(xcrun simctl list devices available | grep -oE 'iPhone [^(]+' | head -1 | sed 's/ *$//')}"
if [ -z "$DEVICE" ]; then
  echo "Нет доступного симулятора iPhone. Установите его: Xcode → Settings → Components." >&2
  exit 1
fi

mkdir -p build
echo "Xcode: $(xcodebuild -version | head -1)"
echo "Симулятор: $DEVICE"

xcodebuild test \
  -project Breathe.xcodeproj \
  -scheme Breathe \
  -destination "platform=iOS Simulator,name=$DEVICE" \
  CODE_SIGNING_ALLOWED=NO \
  2>&1 | tee build/test-log.txt | grep -E "✔|✘|Test run|passed|failed|error:|\*\* TEST" || true

# Итог берём из полного лога: зелёный только при TEST SUCCEEDED.
grep -q "\*\* TEST SUCCEEDED \*\*" build/test-log.txt
