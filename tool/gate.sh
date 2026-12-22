#!/usr/bin/env bash
# The repository's gate: the analysis and tests of tool/ci.sh. The grid station runs it as a bead's
# validation plan.
set -euo pipefail
cd "$(dirname "$0")/.."

step() { echo; echo "gate: $*"; }

# The analysis server keeps its plugins' state here in place of the home directory, which the
# station's sandbox refuses it.
export ANALYZER_STATE_LOCATION_OVERRIDE="${TMPDIR:-/tmp}/dart-server"

# The station runs a plan offline first: its package cache already holds what a build resolved.
fetch() { dart pub get --offline >/dev/null 2>&1 || dart pub get; }


# `flutter` writes to its own install each time it starts, which the station's sandbox refuses. Its
# bundled Dart and its tool's snapshot do the same work without that, and without its install's lock.
FLUTTER_ROOT=$(cd "$(dirname "$(command -v flutter)")/.." && pwd)
export FLUTTER_ALREADY_LOCKED=true FLUTTER_ROOT PATH="$FLUTTER_ROOT/bin/cache/dart-sdk/bin:$PATH"
flutter_tool() {
  dart --packages="$FLUTTER_ROOT/packages/flutter_tools/.dart_tool/package_config.json" \
    "$FLUTTER_ROOT/bin/cache/flutter_tools.snapshot" --no-version-check --suppress-analytics "$@"
}

# Every test but one, which times out in the station's sandbox, where no program may read the process
# table. tool/ci.sh runs it.
sandboxed='^(?!.*detached child death ends resident hold promptly and reaps)'

step workspace; fetch
bash tool/validate.sh --repo
for d in packages/*/; do
  step "$d"
  if grep -q 'sdk: flutter' "$d/pubspec.yaml"; then
    (cd "$d" && dart analyze --fatal-infos)
    if [[ -d $d/test ]]; then (cd "$d" && flutter_tool test --no-pub -x integration); fi
  else
    (cd "$d" && dart analyze --fatal-infos && dart test -x integration --name "$sandboxed")
  fi
done
