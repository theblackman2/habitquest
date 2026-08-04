#!/usr/bin/env bash

set -euo pipefail

flutter_bin="$(command -v flutter)"
dart_bin="$(dirname "$flutter_bin")/dart"

flutter pub get
flutter gen-l10n
flutter pub run build_runner build
"$dart_bin" format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
