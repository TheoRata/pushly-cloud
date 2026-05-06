#!/usr/bin/env bash
# Validate Supabase migration files:
# 1. No duplicate numeric prefixes in up migrations
# 2. Down migrations use the standardized _DOWN.sql suffix
# 3. No _down/_DOWN files in the main migrations directory
# 4. Date components in filenames are valid (month 01-12, day 01-31)
# 5. Every new migration (prefix > LEGACY_CUTOFF) MUST have a matching _DOWN.sql
#
# Fresh repo — no legacy baseline yet. Once migrations land and get
# deployed, raise LEGACY_CUTOFF to the highest known-deployed prefix so
# older files are exempt from the rollback requirement.
set -euo pipefail

MIGRATIONS_DIR="supabase/migrations"
DOWN_DIR="supabase/migrations/down"
EXIT_CODE=0

# Known legacy duplicate prefixes (already deployed, cannot renumber).
# Fresh repo — empty. Fix collisions before merging instead.
KNOWN_DUPLICATE_PREFIXES=""

# Migrations at or below this prefix are legacy and exempt from requiring
# a down migration. Fresh repo starts at 0; bump only when renumbering
# would require touching already-deployed migrations.
LEGACY_CUTOFF=0

# No up migrations yet → every check is trivially OK. Keep the script
# running so CI attaches the expected job to the PR anyway.
if ! ls "$MIGRATIONS_DIR"/*.sql > /dev/null 2>&1; then
  echo "No migrations present yet — skipping all migration checks."
  echo "First migration must follow: $MIGRATIONS_DIR/XXXX_yyyyMMdd_hhmmss_name.sql"
  echo "                     + $DOWN_DIR/XXXX_yyyyMMdd_hhmmss_name_DOWN.sql"
  exit 0
fi

# --- Check 1: Duplicate migration prefixes ---
echo "=== Check 1: Duplicate migration prefixes ==="

duplicates=$(
  ls "$MIGRATIONS_DIR"/*.sql 2>/dev/null \
    | xargs -n1 basename \
    | grep -oE '^[0-9]+' \
    | sort \
    | uniq -d
)

new_duplicates=""
if [ -n "$duplicates" ]; then
  for prefix in $duplicates; do
    if echo "$KNOWN_DUPLICATE_PREFIXES" | grep -qw "$prefix"; then
      echo "  SKIP — known legacy duplicate: $prefix"
    else
      new_duplicates="$new_duplicates $prefix"
    fi
  done
fi

if [ -n "$new_duplicates" ]; then
  echo "ERROR: Duplicate migration prefixes found:"
  for prefix in $new_duplicates; do
    echo "  Prefix $prefix:"
    ls "$MIGRATIONS_DIR"/"${prefix}"_*.sql 2>/dev/null \
      | xargs -n1 basename \
      | sed 's/^/    /'
  done
  EXIT_CODE=1
else
  echo "  OK — no duplicate migration prefixes"
fi

# --- Check 2: Down migration naming convention ---
echo "=== Check 2: Down migration naming convention ==="

if [ -d "$DOWN_DIR" ]; then
  bad_names=$(
    ls "$DOWN_DIR"/*.sql 2>/dev/null \
      | xargs -n1 basename \
      | grep -v '_DOWN\.sql$' \
      || true
  )

  if [ -n "$bad_names" ]; then
    echo "WARNING: Down migrations not using _DOWN.sql suffix:"
    echo "$bad_names" | sed 's/^/    /'
    echo "  New down migrations must use the pattern:"
    echo "    XXXX_yyyyMMdd_hhmmss_description_DOWN.sql"
  else
    echo "  OK — all down migrations use _DOWN.sql suffix"
  fi
fi

# --- Check 3: No _down/_DOWN files in the main migrations directory ---
echo "=== Check 3: No rollback files in main migrations directory ==="

misplaced_down=$(
  ls "$MIGRATIONS_DIR"/*.sql 2>/dev/null \
    | xargs -n1 basename \
    | grep -iE '_(down|rollback)\.sql$' \
    || true
)

if [ -n "$misplaced_down" ]; then
  echo "ERROR: Rollback/down files found in main migrations directory."
  echo "  These must be moved to $DOWN_DIR/:"
  echo "$misplaced_down" | sed 's/^/    /'
  EXIT_CODE=1
else
  echo "  OK — no rollback files in main migrations directory"
fi

# --- Check 4: Validate date components in filenames ---
echo "=== Check 4: Date validation in migration filenames ==="

date_errors=""
for f in "$MIGRATIONS_DIR"/*.sql; do
  name=$(basename "$f")
  date_part=$(echo "$name" | grep -oE '^[0-9]+_[0-9]{8}' | grep -oE '[0-9]{8}$' || true)
  if [ -z "$date_part" ]; then
    continue
  fi

  month=${date_part:4:2}
  day=${date_part:6:2}

  month_num=$((10#$month))
  day_num=$((10#$day))

  if [ "$month_num" -lt 1 ] || [ "$month_num" -gt 12 ]; then
    date_errors="$date_errors\n    $name (invalid month: $month)"
  elif [ "$day_num" -lt 1 ] || [ "$day_num" -gt 31 ]; then
    date_errors="$date_errors\n    $name (invalid day: $day)"
  fi
done

if [ -n "$date_errors" ]; then
  echo "ERROR: Migrations with invalid date components:"
  echo -e "$date_errors"
  echo "  Expected format: XXXX_yyyyMMdd_hhmmss_description.sql"
  EXIT_CODE=1
else
  echo "  OK — all migration dates are valid"
fi

# --- Check 5: New migrations must have a corresponding down migration ---
echo "=== Check 5: Down migration required for new migrations (prefix > $LEGACY_CUTOFF) ==="

missing_down=""
for f in "$MIGRATIONS_DIR"/*.sql; do
  name=$(basename "$f")
  prefix=$(echo "$name" | grep -oE '^[0-9]+')
  prefix_num=$((10#$prefix))

  if [ "$prefix_num" -le "$LEGACY_CUTOFF" ]; then
    continue
  fi

  down_exists=$(ls "$DOWN_DIR"/"${prefix}"_* 2>/dev/null | head -1 || true)
  if [ -z "$down_exists" ]; then
    missing_down="$missing_down\n    $name"
  fi
done

if [ -n "$missing_down" ]; then
  echo "ERROR: New migrations without corresponding _DOWN.sql in $DOWN_DIR/:"
  echo -e "$missing_down"
  echo "  Every migration with prefix > $LEGACY_CUTOFF must have a rollback file."
  echo "  Create: ${DOWN_DIR}/XXXX_yyyyMMdd_hhmmss_description_DOWN.sql"
  EXIT_CODE=1
else
  echo "  OK — all new migrations have down files"
fi

echo ""
if [ "$EXIT_CODE" -eq 0 ]; then
  echo "All migration checks passed."
else
  echo "Migration validation FAILED. See errors above."
fi

exit $EXIT_CODE
