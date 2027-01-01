#!/bin/bash
# Fails if $VERSION doesn't suit the module path in go.mod: from v2, Go requires the path to end in /v<major>.
set -euo pipefail

MODULE=$(awk '$1 == "module" { print $2; exit }' go.mod | tr -d '"\r')
if [ -z "$MODULE" ]; then
  echo "ERROR: no module path found in go.mod" >&2
  exit 1
fi

MAJOR=${VERSION%%.*}
BASE=$(printf '%s' "$MODULE" | sed -E 's|/v[0-9]+$||')
if [ "$MAJOR" -ge 2 ]; then
  EXPECTED="$BASE/v$MAJOR"
else
  EXPECTED="$BASE"
fi

if [ "$MODULE" != "$EXPECTED" ]; then
  echo "ERROR: v$VERSION needs the module path in go.mod to be $EXPECTED, but it is $MODULE" >&2
  exit 1
fi
echo "Module path $MODULE suits v$VERSION"
