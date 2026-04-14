#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$ROOT_DIR/SwiftLaunch"
BUILD_DIR="$ROOT_DIR/build"
DERIVED_DATA="$BUILD_DIR/DerivedData"
APP_NAME="SwiftLaunch"

PROJECT_PATH="$PROJECT_DIR/SwiftLaunch.xcodeproj"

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
  build

APP_SOURCE="$DERIVED_DATA/Build/Products/Release/$APP_NAME.app"
APP_TARGET="$BUILD_DIR/$APP_NAME.app"

if [[ ! -d "$APP_SOURCE" ]]; then
  echo "Build succeeded but $APP_SOURCE not found." >&2
  exit 1
fi

rm -rf "$APP_TARGET"
cp -R "$APP_SOURCE" "$APP_TARGET"

echo "Built $APP_TARGET"
