#!/usr/bin/env bash
# Formats the app's Dart code (page width and trailing commas: app/analysis_options.yaml). With --check it changes
# nothing and fails when a file is not formatted. The localizations are generated (flutter gen-l10n) and left out.
#   scripts/dart-format.sh [--check]
set -euo pipefail
cd "$(dirname "$0")/../app"
dart=$(command -v dart.bat || command -v dart || echo "$HOME/flutter/bin/dart")
args=()
[ "${1:-}" = --check ] && args=(--output=none --set-exit-if-changed)
find lib test -name '*.dart' ! -name 'app_localizations*.dart' -print0 | xargs -0 "$dart" format "${args[@]}"
