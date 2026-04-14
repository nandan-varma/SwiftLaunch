#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_NAME="SwiftLaunch"
APP_PATH="$ROOT_DIR/build/$APP_NAME.app"

if [[ ! -d "$APP_PATH" ]]; then
  echo "App not found at $APP_PATH. Run ./build.sh first." >&2
  exit 1
fi

open "$APP_PATH"
