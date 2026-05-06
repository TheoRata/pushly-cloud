#!/usr/bin/env bash
#
# Local pre-push verification — mimics CI's fast jobs so cheap failures
# are caught before they reach GitHub Actions and (via Vercel) prod.
#
# Invoked by .husky/pre-push. Bypass with `git push --no-verify` when
# you want to push a WIP and let CI evaluate it (e.g. for E2E-only
# failures or build regressions you can't reproduce locally).
#
# Mirrors CI jobs:
#   - Lint & Type Check   → pnpm lint + pnpm typecheck
#   - Unit/Component Tests → pnpm test:run (includes coverage threshold)
#
# Intentionally does NOT run (left to CI):
#   - Migration validation (fast but rarely changes)
#   - E2E / Playwright (too slow for a push gate)
#   - Full Nuxt build (long; let CI surface build regressions)
#
set -e

echo "→ Pre-push checks (bypass with \`git push --no-verify\`)"
echo ""

run_step() {
  local label="$1"
  shift
  echo "▶ $label"
  local start
  start=$(date +%s)
  if "$@"; then
    local dur=$(( $(date +%s) - start ))
    echo "✓ $label (${dur}s)"
    echo ""
  else
    local exit_code=$?
    local dur=$(( $(date +%s) - start ))
    echo ""
    echo "✗ $label failed after ${dur}s (exit ${exit_code})"
    echo "  Fix the error above, or bypass with \`git push --no-verify\`."
    exit $exit_code
  fi
}

run_step "Lint" pnpm lint
run_step "Typecheck" pnpm typecheck
run_step "Unit/Component tests" pnpm test:run

echo "✓ All pre-push checks passed — pushing to remote"
