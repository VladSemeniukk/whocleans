#!/bin/bash
# All the checks of the project. Stops at the first one that fails.
#
#   tools/check.sh          everything
#   tools/check.sh quick    without the emulator of the database
#   tools/check.sh screens  pictures of every screen in build/screens
set -euo pipefail
cd "$(dirname "$0")/.."

step() { printf '\n\033[1m== %s\033[0m\n' "$1"; }

if [ "${1:-}" = screens ]; then
  rm -rf build/screens
  flutter test --dart-define=PICTURES=true test/app/screens_test.dart
  echo "Pictures: build/screens"
  exit
fi

step 'The keys of the texts are the same in both languages'
python3 - <<'PY'
import json, sys
def keys(value, path=''):
    if not isinstance(value, dict):
        return {path}
    # The forms of a plural differ between the languages.
    if 'other' in value:
        return {path}
    return {k for key in value for k in keys(value[key], f'{path}.{key}')}
uk, en = (keys(json.load(open(f'assets/translations/{l}.json'))) for l in ('uk', 'en'))
if uk != en:
    sys.exit(f'Only in one language: {sorted(uk ^ en)}')
PY

step 'Format'
dart format --output=none --set-exit-if-changed lib test

step 'Analyze'
flutter analyze

step 'Our lints'
(cd tools/whocleans_lints && dart analyze && dart test)

step 'Tests and every screen'
flutter test

if [ "${1:-}" != quick ]; then
  step 'Rules of the database'
  (cd firebase && npm test)
fi

printf '\n\033[1mAll good\033[0m\n'
