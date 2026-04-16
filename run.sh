#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_NAME="SwiftLaunch"
BUILD_DIR="$ROOT_DIR/build"
APP_PATH="$BUILD_DIR/$APP_NAME.app"

if [[ ! -d "$APP_PATH" ]]; then
  echo "App not found at $APP_PATH. Run ./build.sh first." >&2
  exit 1
fi

if pgrep -x "$APP_NAME" >/dev/null; then
  osascript -e "tell application \"$APP_NAME\" to quit" >/dev/null 2>&1 || true
  for _ in {1..20}; do
    if ! pgrep -x "$APP_NAME" >/dev/null; then
      break
    fi
    sleep 0.1
  done
  if pgrep -x "$APP_NAME" >/dev/null; then
    pkill -x "$APP_NAME" || true
  fi
fi

open "$APP_PATH"
