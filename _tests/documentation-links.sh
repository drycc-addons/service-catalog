#!/usr/bin/env bash
# Documentation links must not point at retired external hosts.
#
# This is an offline complement to the repository's href checker: it catches
# the known dead domains deterministically without making the unit suite depend
# on external network availability.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

! grep -RIn --include='*.md' 'https://service-catalog\.drycc\.cc' \
  "$ROOT/README.md" "$ROOT/docs" \
  || fail "documentation still links to the retired service-catalog host"

! grep -RIn --include='*.md' 'https://povilasv\.me/go-advanced-testing-tips-tricks/' \
  "$ROOT/README.md" "$ROOT/docs" \
  || fail "documentation still links to the retired golden-files article"

grep -qF 'https://github.com/drycc-addons/service-catalog/tree/main/docs' \
  "$ROOT/README.md" \
  || fail "README does not link to the tracked documentation directory"

printf 'documentation link assertions passed\n'
