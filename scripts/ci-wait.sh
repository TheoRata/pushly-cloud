#!/usr/bin/env bash
#
# Wait for ALL GitHub Actions runs matching HEAD, then stream failed
# step logs into the terminal for any that fail.
#
# Designed for the direct-to-main deploy workflow: after `git push origin
# main`, Vercel auto-deploys, so CI failures are the only safety net. This
# script makes those failures visible in-terminal so Claude Code (or you)
# can read and fix them without hunting through the GitHub UI.
#
# Handles multiple concurrent workflows per commit (e.g. CI/CD Pipeline
# AND Semgrep Security Scan). Each run is watched in parallel. On
# completion, the script aggregates pass/fail status and, if any failed,
# dumps a summary + tail-filtered failed-step logs for each failing run.
#
# Usage:
#   pnpm ci:wait
#   bash scripts/ci-wait.sh
#
# Exit codes:
#   0  All CI workflows passed
#   1  No CI runs found for HEAD after 90s (probably forgot to push)
#   2  CI exceeded 20-minute timeout while waiting for completion
#   3  At least one CI workflow failed — failed logs dumped above
#
# Requirements: gh, jq, bash 3.2+ (macOS default)
#
set -eo pipefail

TIMEOUT_SECONDS=1200      # 20 minutes — covers longest known CI run + margin
REGISTER_POLL_SECONDS=90
REGISTER_POLL_INTERVAL=3
TAIL_LINES_PER_FAILURE=1500

COMMIT=$(git rev-parse HEAD)
SHORT_SHA=${COMMIT:0:7}
REPO=$(gh repo view --json nameWithOwner --jq .nameWithOwner 2>/dev/null || echo "unknown")

echo "→ Waiting for CI on commit ${SHORT_SHA}..."

# ---------------------------------------------------------------------
# Step 1: register-poll — wait for at least one run to appear
# ---------------------------------------------------------------------
RUNS_JSON="[]"
RUN_COUNT=0
ELAPSED=0
while [ $ELAPSED -lt $REGISTER_POLL_SECONDS ]; do
  RUNS_JSON=$(gh run list --commit "$COMMIT" \
    --json databaseId,workflowName 2>/dev/null || echo '[]')
  RUN_COUNT=$(printf '%s' "$RUNS_JSON" | jq 'length' 2>/dev/null || echo 0)
  if [ "$RUN_COUNT" -gt 0 ]; then
    break
  fi
  sleep $REGISTER_POLL_INTERVAL
  ELAPSED=$((ELAPSED + REGISTER_POLL_INTERVAL))
  printf "  waiting for runs to register... (%ds/%ds)\r" \
    "$ELAPSED" "$REGISTER_POLL_SECONDS"
done
echo ""

if [ "$RUN_COUNT" -eq 0 ]; then
  echo "✗ No CI runs found for commit ${SHORT_SHA} after ${REGISTER_POLL_SECONDS}s"
  echo "  Did you forget to push? Try: git push origin main"
  exit 1
fi

# ---------------------------------------------------------------------
# Step 2: parse all runs into parallel arrays
# ---------------------------------------------------------------------
# macOS ships bash 3.2 which does NOT support associative arrays, so we
# use two indexed arrays (RUN_IDS + RUN_NAMES) keyed by position and
# track PIDs and exit codes alongside.
RUN_IDS=()
RUN_NAMES=()
while IFS=$'\t' read -r id name; do
  [ -z "$id" ] && continue
  RUN_IDS+=("$id")
  RUN_NAMES+=("$name")
done < <(printf '%s' "$RUNS_JSON" | jq -r '.[] | "\(.databaseId)\t\(.workflowName)"')

echo "→ Found ${#RUN_IDS[@]} workflow run(s) for ${SHORT_SHA}:"
for i in "${!RUN_IDS[@]}"; do
  echo "    • ${RUN_NAMES[$i]}  (run #${RUN_IDS[$i]})"
done
echo ""

# ---------------------------------------------------------------------
# Step 3: launch one gh run watch per run, in parallel, each logging
# ---------------------------------------------------------------------
RUN_PIDS=()
RUN_LOGS=()
for i in "${!RUN_IDS[@]}"; do
  RID="${RUN_IDS[$i]}"
  LOG="/tmp/ci-wait-${SHORT_SHA}-${RID}.log"
  : > "$LOG"
  gh run watch "$RID" --exit-status > "$LOG" 2>&1 &
  RUN_PIDS+=("$!")
  RUN_LOGS+=("$LOG")
done

# ---------------------------------------------------------------------
# Step 4: start a watchdog that will kill all watchers on timeout
# ---------------------------------------------------------------------
(
  sleep "$TIMEOUT_SECONDS"
  for pid in "${RUN_PIDS[@]}"; do
    kill "$pid" 2>/dev/null || true
  done
) &
WATCHDOG_PID=$!
disown "$WATCHDOG_PID" 2>/dev/null || true

# ---------------------------------------------------------------------
# Step 5: wait for each watcher sequentially, collecting exit codes
# ---------------------------------------------------------------------
RUN_EXITS=()
set +e
for pid in "${RUN_PIDS[@]}"; do
  wait "$pid"
  RUN_EXITS+=("$?")
done
set -e

# Clean up the watchdog if it's still sleeping
kill "$WATCHDOG_PID" 2>/dev/null || true

# ---------------------------------------------------------------------
# Step 6: classify each run — passed / failed / incomplete (timeout)
# ---------------------------------------------------------------------
ANY_INCOMPLETE=0
FAILED_COUNT=0
PASSED_COUNT=0
for i in "${!RUN_IDS[@]}"; do
  RID="${RUN_IDS[$i]}"
  STATUS=$(gh run view "$RID" --json status --jq .status 2>/dev/null || echo "unknown")
  if [ "$STATUS" != "completed" ]; then
    ANY_INCOMPLETE=1
    continue
  fi
  if [ "${RUN_EXITS[$i]}" -eq 0 ]; then
    PASSED_COUNT=$((PASSED_COUNT + 1))
  else
    FAILED_COUNT=$((FAILED_COUNT + 1))
  fi
done

if [ $ANY_INCOMPLETE -eq 1 ]; then
  echo ""
  echo "✗ CI exceeded ${TIMEOUT_SECONDS}s timeout — giving up on waiting"
  echo "  Check manually: https://github.com/${REPO}/commit/${COMMIT}/checks"
  exit 2
fi

if [ $FAILED_COUNT -eq 0 ]; then
  echo ""
  echo "✓ All ${PASSED_COUNT} CI workflow(s) passed for commit ${SHORT_SHA}"
  # Cleanup per-run log files (only on full success)
  for log in "${RUN_LOGS[@]}"; do rm -f "$log"; done
  exit 0
fi

# ---------------------------------------------------------------------
# Step 7: at least one failure — dump summary + failed logs for each
# ---------------------------------------------------------------------
echo ""
echo "════════════════════════════════════════════════════"
echo "✗ CI FAILED for commit ${SHORT_SHA}"
echo "  ${PASSED_COUNT} passed, ${FAILED_COUNT} failed of ${#RUN_IDS[@]} total"
echo "════════════════════════════════════════════════════"

for i in "${!RUN_IDS[@]}"; do
  if [ "${RUN_EXITS[$i]}" -eq 0 ]; then
    continue
  fi
  RID="${RUN_IDS[$i]}"
  RNAME="${RUN_NAMES[$i]}"
  RURL="https://github.com/${REPO}/actions/runs/${RID}"

  echo ""
  echo "┌──────────────────────────────────────────────────"
  echo "│ ✗ ${RNAME}"
  echo "│   run #${RID}"
  echo "│   ${RURL}"
  echo "└──────────────────────────────────────────────────"
  echo ""
  echo "── Run summary (jobs, steps, annotations) ──────"
  echo ""
  gh run view "$RID" 2>&1 || echo "(gh run view returned non-zero)"

  echo ""
  echo "── Failed step logs (tail ${TAIL_LINES_PER_FAILURE} lines) ──"
  echo ""
  gh run view "$RID" --log-failed 2>&1 | tail -"$TAIL_LINES_PER_FAILURE" \
    || echo "(gh run view --log-failed returned non-zero)"
  echo ""
done

echo ""
echo "════════════════════════════════════════════════════"
echo "Next: read the failures above, fix, commit, push, and run \`pnpm ci:wait\` again"
exit 3
