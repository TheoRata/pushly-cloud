#!/usr/bin/env bash
#
# Create an isolated git worktree + branch for a new feature, with
# .env symlinked and dependencies installed. This is the one-command
# entry point for the parallel development workflow documented in
# CLAUDE.md under "Parallel Development Workflow".
#
# Usage:
#   pnpm new-feature <short-name>
#   bash scripts/new-feature.sh <short-name>
#
# Where <short-name> is a lowercase kebab-case identifier like
# "stripe-deposit" or "user-onboarding".
#
# What this does:
#   1. Validates the name (must match ^[a-z0-9][a-z0-9-]*$)
#   2. Reads the app name from package.json
#   3. Creates a worktree at ../<app-name>-<feature-name> linked to a
#      new branch feature/<feature-name>
#   4. Symlinks .env (and .env.local if present) into the worktree
#      so Nuxt/Supabase plugins don't crash at dev startup
#   5. Symlinks .mcp.json so project MCP servers load
#   6. Symlinks .claude/settings.local.json so the Claude Code
#      permission allowlist carries over
#   7. Runs pnpm install in the new worktree
#   8. Prints next-step instructions
#
# Exit codes:
#   0  Worktree ready
#   1  Name missing or invalid
#   2  Current directory is not the main repo checkout
#   3  Worktree path already exists
#   4  git worktree add failed
#   5  pnpm install failed
#
set -euo pipefail

NAME=${1:-}

if [ -z "$NAME" ]; then
  echo "✗ Missing feature name"
  echo "  Usage: pnpm new-feature <short-name>"
  echo "  Example: pnpm new-feature stripe-deposit"
  exit 1
fi

if ! printf '%s' "$NAME" | grep -qE '^[a-z0-9][a-z0-9-]*$'; then
  echo "✗ Invalid feature name: '$NAME'"
  echo "  Must start with a lowercase letter or digit and contain only"
  echo "  lowercase letters, digits, and hyphens."
  exit 1
fi

# Must be run from the main repo checkout (not from inside a worktree
# or an unrelated directory)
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

REPO_NAME=$(basename "$MAIN_REPO")
if [ "$REPO_NAME" != "$APP_NAME" ]; then
  echo "⚠ Repo directory name ($REPO_NAME) differs from package.json name ($APP_NAME)."
  echo "  Worktree will be named ${APP_NAME}-${NAME} based on package.json."
fi

WORKTREE_PATH="$(dirname "$MAIN_REPO")/${APP_NAME}-${NAME}"
BRANCH_NAME="feature/$NAME"

if [ -e "$WORKTREE_PATH" ]; then
  echo "✗ Worktree path already exists: $WORKTREE_PATH"
  echo "  Pick a different name or remove the existing directory first:"
  echo "    pnpm cleanup-worktree $NAME"
  exit 3
fi

echo "→ Creating worktree at $WORKTREE_PATH"
echo "  Branch: $BRANCH_NAME"
if ! git worktree add "$WORKTREE_PATH" -b "$BRANCH_NAME"; then
  echo "✗ git worktree add failed"
  exit 4
fi

# Symlink .env and (if present) .env.local so Nuxt/Supabase plugins
# find them at dev/test startup. Known trap: without .env the Supabase
# plugin crashes during Nuxt initialization.
if [ -f "$MAIN_REPO/.env" ]; then
  ln -s "$MAIN_REPO/.env" "$WORKTREE_PATH/.env"
  echo "✓ Symlinked .env from main repo"
fi
if [ -f "$MAIN_REPO/.env.local" ]; then
  ln -s "$MAIN_REPO/.env.local" "$WORKTREE_PATH/.env.local"
  echo "✓ Symlinked .env.local from main repo"
fi

# Symlink .mcp.json — gitignored project MCP server definitions.
# Without it, MCP tools don't load in the worktree so Claude Code
# can't use them.
if [ -f "$MAIN_REPO/.mcp.json" ]; then
  ln -s "$MAIN_REPO/.mcp.json" "$WORKTREE_PATH/.mcp.json"
  echo "✓ Symlinked .mcp.json from main repo"
fi

# Symlink .claude/settings.local.json — gitignored personal permissions
# allowlist and enabledMcpjsonServers opt-in flags. Without it, every
# tool use prompts for approval again in the worktree.
if [ -f "$MAIN_REPO/.claude/settings.local.json" ]; then
  mkdir -p "$WORKTREE_PATH/.claude"
  ln -s "$MAIN_REPO/.claude/settings.local.json" \
        "$WORKTREE_PATH/.claude/settings.local.json"
  echo "✓ Symlinked .claude/settings.local.json from main repo"
fi

echo "→ Installing dependencies in $WORKTREE_PATH"
if ! ( cd "$WORKTREE_PATH" && pnpm install ); then
  echo "✗ pnpm install failed in the worktree"
  echo "  Worktree still exists at $WORKTREE_PATH — investigate or"
  echo "  run: pnpm cleanup-worktree $NAME --force"
  exit 5
fi

echo ""
echo "════════════════════════════════════════════════════"
echo "✓ Worktree ready: $WORKTREE_PATH"
echo "════════════════════════════════════════════════════"
echo ""
echo "Next steps:"
echo "  cd $WORKTREE_PATH"
echo "  code .                         # or your editor of choice"
echo "  pnpm dev                       # dev server on :3030"
echo ""
echo "When ready to land the feature:"
echo "  git add <files> && git commit -m \"feat: ...\""
echo "  git push -u origin $BRANCH_NAME"
echo "  gh pr create --fill --base main"
echo "  pnpm ci:wait                   # watches PR's CI checks"
echo "  gh pr merge --squash --delete-branch"
echo "  cd - && pnpm cleanup-worktree $NAME"
