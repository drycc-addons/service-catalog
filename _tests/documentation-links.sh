#!/usr/bin/env bash
# Copyright 2026 The Kubernetes Authors.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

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

! grep -RIn --include='*.md' 'https://service-catalog\.drycc\.dev' \
  "$ROOT/README.md" "$ROOT/docs" \
  || fail "documentation still links to the retired service-catalog host"

! grep -RIn --include='*.md' 'https://povilasv\.me/go-advanced-testing-tips-tricks/' \
  "$ROOT/README.md" "$ROOT/docs" \
  || fail "documentation still links to the retired golden-files article"

! grep -RIn --include='*.md' 'https://www\.openservicebrokerapi\.org/' \
  "$ROOT/README.md" "$ROOT/docs" "$ROOT/charts" \
  || fail "documentation still links to the retired Open Service Broker site"

grep -qF 'https://github.com/drycc-addons/service-catalog/tree/main/docs' \
  "$ROOT/README.md" \
  || fail "README does not link to the tracked documentation directory"

printf 'documentation link assertions passed\n'
