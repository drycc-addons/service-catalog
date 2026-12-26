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

# The catalog chart must be published into the drycc-addons Harbor project.
#
# Runs with host bash only: no cluster, no network, no registry login. The
# assertions read the tracked Woodpecker chart pipeline and the chart itself,
# and fail when publication targets the ownerless legacy `charts`/
# `charts-testing` project.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PIPELINE="$ROOT/.woodpecker/chart.yaml"
CHART="$ROOT/charts/catalog/Chart.yaml"

EXPECTED_REPO='oci://$DRYCC_REGISTRY/$CI_REPO_OWNER/$([ -z $CI_COMMIT_TAG ] && echo charts-testing || echo charts)'

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

# Publication is scoped to the repository owner (drycc-addons), matching the
# other component pipelines.
grep -qF "helm push catalog-\$CHART_VERSION.tgz ${EXPECTED_REPO}" "$PIPELINE" \
  || fail "chart publication is not scoped to the repository owner"

# The packaged chart keeps its own name so consumers resolve it as
# <project>/catalog, and the pipeline resolves dependencies before packaging.
grep -q '^name: catalog$' "$CHART" \
  || fail "the packaged chart must be named catalog"
grep -q 'helm package -u charts/catalog' "$PIPELINE" \
  || fail "the pipeline must resolve dependencies before packaging"
grep -q 'imageTag: "canary"' "$ROOT/charts/catalog/values.yaml" \
  || fail "the tracked values keep the canary tag substituted at publish time"

# User-facing install examples name the same drycc-addons project the pipeline
# publishes to; the ownerless legacy project must not remain in the docs.
for document in "$ROOT/README.md" "$ROOT/docs/install.md"; do
  grep -qF 'oci://registry.mxcdp.com/drycc-addons/charts/catalog' "$document" \
    || fail "stable chart example missing in ${document#$ROOT/}"
  grep -qF 'oci://registry.mxcdp.com/drycc-addons/charts-testing/catalog' "$document" \
    || fail "testing chart example missing in ${document#$ROOT/}"
  ! grep -qE 'oci://registry\.drycc\.dev/charts(-testing)?/catalog' "$document" \
    || fail "legacy chart example remains in ${document#$ROOT/}"
done

printf 'chart source assertions passed\n'
