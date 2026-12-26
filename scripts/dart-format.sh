#!/usr/bin/env bash
# Formats the app's Dart code (page width and trailing commas: app/analysis_options.yaml). With --check it changes
# nothing and fails when a file is not formatted. The localizations are generated (flutter gen-l10n) and left out.
#   scripts/dart-format.sh [--check]
set -euo pipefail
cd "$(dirname "$0")/../app"
# dart.bat lies next to dart on every system, but only Windows can run it.
case $(uname -s) in
MINGW* | MSYS*) name=dart.bat ;;
*) name=dart ;;
esac
dart=$(command -v "$name" || echo "$HOME/flutter/bin/$name")
args=()
[ "${1:-}" = --check ] && args=(--output=none --set-exit-if-changed)
find lib test -name '*.dart' ! -name 'app_localizations*.dart' -print0 | xargs -0 "$dart" format "${args[@]}"
