#!/usr/bin/env bash
#
# Safely remove a feature worktree after its PR has been merged.
# Guards against accidentally losing uncommitted work by refusing to
# remove a worktree that has staged/unstaged changes or untracked
# files — pass --force to override.
#
# Usage:
#   pnpm cleanup-worktree <short-name> [--force]
#   bash scripts/cleanup-worktree.sh <short-name> [--force]
#
# Where <short-name> matches the name passed to `pnpm new-feature`.
#
# What this does:
#   1. Validates the name
#   2. Reads the app name from package.json
#   3. Checks the worktree exists at ../<app-name>-<feature-name>
#   4. Refuses if there are uncommitted changes or untracked files
#      (unless --force)
#   5. Runs `git worktree remove` (or `--force` variant if requested)
#   6. Prunes stale remote tracking refs with `git fetch --prune`
#   7. Leaves the local branch ref intact (can be deleted manually
#      with `git branch -D feature/<name>` if desired)
#
# Exit codes:
#   0  Worktree removed cleanly
#   1  Name missing or invalid
#   2  Not inside the main repo checkout
#   3  Worktree does not exist at the expected path
#   4  Uncommitted changes or untracked files present (override with --force)
#   5  git worktree remove failed
#
set -euo pipefail

NAME=${1:-}
FORCE=${2:-}

if [ -z "$NAME" ]; then
  echo "✗ Missing feature name"
  echo "  Usage: pnpm cleanup-worktree <short-name> [--force]"
  exit 1
fi

if ! printf '%s' "$NAME" | grep -qE '^[a-z0-9][a-z0-9-]*$'; then
  echo "✗ Invalid feature name: '$NAME'"
  exit 1
fi

MAIN_REPO=$(git rev-parse --show-toplevel 2>/dev/null || echo "")
if [ -z "$MAIN_REPO" ]; then
  echo "✗ Not inside a git repository"
  exit 2
fi

if [ ! -f "$MAIN_REPO/package.json" ]; then
  echo "✗ No package.json found at repo root: $MAIN_REPO"
  exit 2
fi

APP_NAME=$(node -p "require('$MAIN_REPO/package.json').name" 2>/dev/null || echo "")
if [ -z "$APP_NAME" ]; then
  echo "✗ Could not read 'name' from $MAIN_REPO/package.json"
  exit 2
fi

WORKTREE_PATH="$(dirname "$MAIN_REPO")/${APP_NAME}-${NAME}"
BRANCH_NAME="feature/$NAME"

if [ ! -d "$WORKTREE_PATH" ]; then
  echo "✗ Worktree does not exist: $WORKTREE_PATH"
  echo "  Run \`git worktree list\` to see current worktrees."
  exit 3
fi

# Check for uncommitted changes unless --force
if [ "$FORCE" != "--force" ]; then
  if ! ( cd "$WORKTREE_PATH" && git diff --quiet && git diff --cached --quiet ); then
    echo "✗ Uncommitted changes in worktree: $WORKTREE_PATH"
    echo "  Commit, stash, or pass --force to remove anyway:"
    echo "    pnpm cleanup-worktree $NAME --force"
    exit 4
  fi
  UNTRACKED=$( cd "$WORKTREE_PATH" && git ls-files --others --exclude-standard | head -1 )
  if [ -n "$UNTRACKED" ]; then
    echo "⚠ Untracked files in worktree: $WORKTREE_PATH"
    echo "  (first example: $UNTRACKED)"
    echo "  Remove them or pass --force to drop them:"
    echo "    pnpm cleanup-worktree $NAME --force"
    exit 4
  fi
fi

echo "→ Removing worktree $WORKTREE_PATH"
if [ "$FORCE" = "--force" ]; then
  if ! git worktree remove --force "$WORKTREE_PATH"; then
    echo "✗ git worktree remove --force failed"
    exit 5
  fi
else
  if ! git worktree remove "$WORKTREE_PATH"; then
    echo "✗ git worktree remove failed"
    exit 5
  fi
fi

echo "→ Pruning stale remote tracking refs"
git fetch origin --prune > /dev/null 2>&1 || true

echo ""
echo "✓ Worktree removed: $WORKTREE_PATH"
echo ""
echo "The local branch $BRANCH_NAME is preserved (in case you want to"
echo "revisit it). To also delete the branch locally:"
echo "  git branch -D $BRANCH_NAME"
