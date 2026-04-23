#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$ROOT_DIR/SwiftLaunch"
BUILD_DIR="$ROOT_DIR/build"
DERIVED_DATA="$BUILD_DIR/DerivedData"
APP_NAME="SwiftLaunch"

PROJECT_PATH="$PROJECT_DIR/SwiftLaunch.xcodeproj"
PROJECT_YML="$PROJECT_DIR/project.yml"

if [[ -f "$PROJECT_YML" ]]; then
  if ! command -v xcodegen >/dev/null 2>&1; then
    echo "xcodegen not found. Install it or generate the project manually." >&2
    exit 1
  fi
  (cd "$PROJECT_DIR" && xcodegen)
fi

if [[ ! -d "$PROJECT_PATH" ]]; then
  echo "No .xcodeproj found at $PROJECT_PATH. Run xcodegen in $PROJECT_DIR first." >&2
  exit 1
fi

mkdir -p "$BUILD_DIR"

xcodebuild \
  -project "$PROJECT_PATH" \
  -scheme "$APP_NAME" \
  -configuration Release \
  -sdk macosx \
  -derivedDataPath "$DERIVED_DATA" \
  CONFIGURATION_BUILD_DIR="$BUILD_DIR" \
  build

APP_TARGET="$BUILD_DIR/$APP_NAME.app"

if [[ ! -d "$APP_TARGET" ]]; then
  echo "Build succeeded but $APP_TARGET not found." >&2
  exit 1
fi

echo "Built $APP_TARGET"
