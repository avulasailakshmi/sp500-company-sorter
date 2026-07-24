#!/usr/bin/env bash

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ACTUAL_OUTPUT="$(mktemp)"
trap 'rm -f "$ACTUAL_OUTPUT"' EXIT

"$PROJECT_DIR/sp500_companies.sh" \
  "$PROJECT_DIR/tests/fixtures/constituents_sample.csv" \
  > "$ACTUAL_OUTPUT"

diff -u "$PROJECT_DIR/tests/expected_output.tsv" "$ACTUAL_OUTPUT"
echo "All tests passed."
