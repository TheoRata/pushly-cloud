#!/usr/bin/env bash
# Validate test file organization:
# 1. No duplicate test files testing the same module at the same scope
#
# "Same scope" means two files that both test a composable/store/utility
# from the same level. Files in different test layers (e2e, api, server,
# middleware) are NOT duplicates even if they share a base name.
#
# Duplicate patterns this detects:
#   tests/composables/<name>.spec.ts  vs  tests/unit/<name>.test.ts
#   tests/stores/<name>.spec.ts       vs  tests/unit/stores/<name>.test.ts
#   tests/utils/<name>.spec.ts        vs  tests/unit/<name>.test.ts
#   tests/server/utils/<name>.spec.ts vs  tests/api/unit/<name>.test.ts
set -euo pipefail

TESTS_DIR="tests"
EXIT_CODE=0

# Fresh repo — no known legacy duplicates yet. If two files with the
# same base name end up in canonical + secondary locations during a
# merge, resolve by keeping only the canonical location.
KNOWN_LEGACY_DUPLICATES=""

echo "=== Check 1: Duplicate composable/store/utility test files ==="

new_duplicates=false
legacy_count=0

check_dir_pair() {
  local spec_dir="$1"
  local unit_dir="$2"

  [ -d "$spec_dir" ] || return 0

  for spec_file in "$spec_dir"/*.spec.ts; do
    [ -f "$spec_file" ] || continue
    base=$(basename "$spec_file" .spec.ts)
    unit_file="${unit_dir}/${base}.test.ts"
    if [ -f "$unit_file" ]; then
      if echo "$KNOWN_LEGACY_DUPLICATES" | grep -qw "$base"; then
        legacy_count=$((legacy_count + 1))
      else
        new_duplicates=true
        echo "  NEW DUPLICATE: $spec_file"
        echo "             AND $unit_file"
      fi
    fi
  done
}

check_dir_pair "$TESTS_DIR/composables" "$TESTS_DIR/unit"
check_dir_pair "$TESTS_DIR/stores" "$TESTS_DIR/unit/stores"
check_dir_pair "$TESTS_DIR/utils" "$TESTS_DIR/unit"
check_dir_pair "$TESTS_DIR/server/utils" "$TESTS_DIR/api/unit"

if [ "$legacy_count" -gt 0 ]; then
  echo "  SKIP — $legacy_count known legacy duplicate pairs (to merge incrementally)"
fi

if [ "$new_duplicates" = true ]; then
  echo ""
  echo "ERROR: New duplicate test files found."
  echo "  Merge into the canonical location and delete the duplicate:"
  echo "    Composables: tests/unit/<name>.test.ts"
  echo "    Stores:      tests/unit/stores/<name>.test.ts"
  echo "    API routes:  tests/api/unit/<name>.test.ts"
  EXIT_CODE=1
else
  echo "  OK — no new duplicate test files"
fi

echo ""
if [ "$EXIT_CODE" -eq 0 ]; then
  echo "All test file checks passed."
else
  echo "Test file validation FAILED. See errors above."
fi

exit $EXIT_CODE
