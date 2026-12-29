#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$GITHUB_WORKSPACE/alrafidain-essentials"
cd "$PROJECT_DIR"

echo "Project directory: $PWD"
test -f mobile/emulator_test.sh
test -f mobile/app/build/outputs/apk/debug/app-debug.apk

# The emulator action can report a brief ADB-offline period while Android boots.
adb start-server
ready=0
for attempt in $(seq 1 60); do
  state="$(adb get-state 2>/dev/null || true)"
  boot="$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r' || true)"
  if [[ "$state" == "device" && "$boot" == "1" ]]; then
    ready=1
    break
  fi
  echo "Waiting for emulator/ADB (attempt $attempt/60; state=$state; boot=$boot)"
  sleep 3
done

if [[ "$ready" != "1" ]]; then
  echo "Emulator did not become ready. ADB devices:"
  adb devices -l || true
  exit 1
fi

adb devices -l
bash mobile/emulator_test.sh
