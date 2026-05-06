# Contributing Guide

Thanks for contributing. This guide is for **human developers** working on the app in a multi-developer setup. It complements:

- **`CLAUDE.md`** — project conventions that every Claude Code session enforces (single source of truth for coding rules).
- **`ai_docs/dev_process/claude_code_team_handbook.md`** — Claude Code tooling, skills, agents, and the integrated planning-to-ship pipeline.

If anything in this file and `CLAUDE.md` disagree, `CLAUDE.md` wins — it's the authoritative project rulebook.

> **Naming convention used in this guide.** Replace `<app>` with the value of `name` in your `package.json` (and the directory name your repo is checked out as). The worktree scripts (`pnpm new-feature`, `pnpm cleanup-worktree`) read this value automatically. Replace `<your-org>` with your GitHub org/user.

## Table of Contents

- [TL;DR — First 5 Minutes](#tldr--first-5-minutes)
- [Prerequisites](#prerequisites)
- [First-Time Setup](#first-time-setup)
- [The Workflow — Worktree + PR](#the-workflow--worktree--pr)
- [Multi-Developer Coordination](#multi-developer-coordination)
- [Using Claude Code (Optional)](#using-claude-code-optional)
- [Code Style](#code-style)
- [Commit Messages](#commit-messages)
- [Pull Requests](#pull-requests)
- [Testing](#testing)
- [Security & Gotchas](#security--gotchas)
- [Documentation](#documentation)
- [Getting Help](#getting-help)

---

## TL;DR — First 5 Minutes

```bash
# One-time setup (see detailed steps below)
git clone git@github.com:<your-org>/<app>.git
cd <app>
pnpm install
cp .env.example .env              # fill from the team vault, never commit
gh auth login                      # for PR / CI commands

# Start a new feature (always via worktree — see §Workflow)
pnpm new-feature <short-slug>     # creates ../<app>-<slug> + feature/<slug>
cd ../<app>-<short-slug>
pnpm dev                           # optional — dev server on :3030
```

The repo uses a **worktree + feature-branch + PR** workflow. Do **not** `git checkout -b` in the main repo directory; always use `pnpm new-feature` to get an isolated worktree. This is what enables parallel development across multiple devs without collisions.

---

## Prerequisites

| Tool | Purpose | Install |
|---|---|---|
| Node.js | Match `engines` in `package.json` (≥ 22.13.0) | `nvm install 22` |
| pnpm | Package manager (not npm, not yarn) — 10.27+ | `corepack enable` |
| GitHub CLI (`gh`) | Open PRs, watch CI, manage issues | `brew install gh` |
| Supabase CLI | Only if touching migrations | `brew install supabase/tap/supabase` |
| Claude Code | Optional but strongly recommended | See the handbook |

---

## First-Time Setup

```bash
# Clone and install
git clone git@github.com:<your-org>/<app>.git
cd <app>
pnpm install

# Environment
cp .env.example .env
# → get filled values from your team lead; never commit .env

# Git identity (commits attribute to you)
git config user.name  "<Your Name>"
git config user.email "<your@email>"

# GitHub CLI
gh auth login

# Verify the local toolchain
pnpm typecheck
pnpm lint
pnpm test:unit          # fast; confirms the Vitest node env works
```

If you'll use Claude Code, pause here and read `ai_docs/dev_process/claude_code_team_handbook.md` for the assistant-specific setup (plugins, allow-lists, rules). You only need that once per machine.

---

## The Workflow — Worktree + PR

The team's default for any non-trivial work is an isolated git worktree with a feature branch, ending in a PR merged by squash. The main repo directory (`<app>/`) must stay on `main` at all times — never `git checkout -b` there.

### 1. Start a feature

```bash
cd ~/path/to/<app>     # main repo, always on main
pnpm new-feature <short-slug>       # creates the worktree + branch
cd ../<app>-<short-slug>
```

The script:
- Creates sibling directory `../<app>-<slug>` as a git worktree
- Creates `feature/<slug>` branch off `main`
- Symlinks `.env` (and `.env.local` if present) from the main repo
- Runs `pnpm install` in the new worktree

### 2. Develop

```bash
# Small, focused commits
git add <files>
git commit -m "feat(<area>): <what>"
```

Pre-commit hook runs `lint-staged` (ESLint `--fix` + `vitest related`) on staged files. Seconds. Commit-msg hook runs `commitlint` against the Conventional Commits spec.

### 3. Pre-push sanity check

Pre-push hook runs `pnpm ci:precheck` automatically (lint + typecheck + both Vitest projects). Catches about 80% of CI failures before they reach GitHub.

```bash
git push -u origin feature/<slug>   # first push
git push                             # subsequent pushes
```

### 4. Watch CI

Immediately after pushing:

```bash
pnpm ci:wait
```

Streams GitHub Actions progress. On failure it dumps the failed step logs into your terminal. Fix, commit, push, repeat until green.

### 5. Open the PR

```bash
gh pr create --fill --base main
```

`--fill` uses your first commit's title and description. Edit in the browser afterward if needed.

**Once the Vercel project is provisioned, click the preview URL and test the feature in a real browser before merging.** Local dev doesn't always match preview.

### 6. Merge

After CI is green:

```bash
gh pr merge --squash --delete-branch
```

- `--squash` collapses feature commits into one on `main`. Keeps history linear.
- `--delete-branch` removes the remote branch after merge.

### 7. Clean up the worktree

```bash
cd ..
pnpm cleanup-worktree <short-slug>
```

Removes the worktree directory, prunes stale remote refs, and refuses to proceed if you have uncommitted work (pass `--force` to override).

---

## Multi-Developer Coordination

Each feature lives in its own worktree with its own branch, so day-to-day isolation is strong. The coordination surface is at merge time:

### Rebase before merging

If someone else merged to `main` while your PR was open:

```bash
# from inside your feature worktree
git fetch origin
git rebase origin/main
git push --force-with-lease
```

### Migrations (`supabase/migrations/`)

- Filename pattern: `XXXX_yyyyMMdd_hhmmss_<description>.sql` where `XXXX` is the next increment
- Every migration **must** have a matching rollback file at `supabase/migrations/down/XXXX_..._DOWN.sql` — CI enforces this via `scripts/validate-migrations.sh`
- If two developers pick the same `XXXX` in parallel, the second to merge rebases and renumbers
- Post a heads-up in team chat if you're adding a migration this sprint

### Plan files (`ai_docs/dev_plans/`)

Same `XXXX_yyyyMMdd_hhmmss_*.md` numbering pattern — coordinate or rebase-and-renumber on collision.

### CLAUDE.md edits

`CLAUDE.md` is a merge hotspot because nearly every feature adds a convention. **Put project-wide rule additions in their own small PR**, not bundled with feature code, so conflicts are trivial. The `technical-writer` Claude agent is helpful for this.

### i18n files

New user-facing strings land in **both** `i18n/locales/en/*.json` **and** `i18n/locales/de/*.json` in the same PR. Never ship English-only. New locale files must be registered in `nuxt.config.ts` in both the `en` and `de` arrays.

### Secrets

`.env` is gitignored. `pnpm new-feature` symlinks it from the main repo. If you rotate a secret, update the main-repo `.env` and every worktree picks it up automatically — no per-worktree updates needed.

### Hotfixes while features are in flight

Keep the main repo directory on `main` for hotfixes. Create a throwaway worktree (`pnpm new-feature hotfix-<name>`) so in-progress feature worktrees are untouched.

---

## Using Claude Code (Optional)

If you use Claude Code, the recommended entry point for any non-trivial work is the **`plan-next-feature-vue-nuxt`** skill. It produces an implementation plan with:

- 2+ options analysis (the team values exploring alternatives)
- Specialist agent consultation (solution-architect, database-reviewer, security-reviewer, technical-project-lead)
- Optional performance assessment
- Optional UI design hook (`ui-ux-pro-max` during planning / `frontend-design` during execution)
- Phased implementation steps with checkpoints
- Rollout + rollback strategy
- Project-specific anchors (worktree workflow, migration rollback, RLS patterns)

Invoke it by describing the feature:

```
> plan this feature: <3-5 sentence description>
```

After the plan is approved, the skill outputs the exact next command (`pnpm new-feature <slug>`), then inside the worktree you invoke `superpowers:executing-plans` to run the plan phase-by-phase. Full pipeline documented in `ai_docs/dev_process/claude_code_team_handbook.md`.

---

## Code Style

Full rules in `CLAUDE.md`. Summary here.

### Size limits

| Element | Max |
|---|---|
| File | 500 lines |
| Function | 50 lines |
| Class | 100 lines |
| Line length | 100 characters (ESLint-enforced) |

### Naming

| Element | Convention | Example |
|---|---|---|
| Variables / functions | camelCase | `fetchAppointments`, `isLoading` |
| Components | PascalCase | `ClientCard.vue` |
| Constants | UPPER_SNAKE_CASE | `MAX_FILE_SIZE` |
| Types / Interfaces | PascalCase | `UserProfile` |
| DB columns | snake_case | `auth_user_id`, `access_role_id` |
| CSS classes | kebab-case | `user-card` |

### Comments

- **Default to no comments.** Add one only when the WHY is non-obvious — a hidden constraint, a subtle invariant, a workaround, behavior that would surprise a reader.
- One short line max. Never multi-paragraph docstrings.
- Never reference the current task / PR / fix / issue — those rot. PR description is the right home for that context.
- Don't explain WHAT the code does — well-named identifiers do that.

### Vue / Nuxt

- Use Nuxt UI v4 components with the `U` prefix (`UButton`, `USlider`, etc.).
- All user-facing strings wrapped in `t('...')` and present in **both** `en/` and `de/` locale files.
- Auto-imports for Vue / Nuxt APIs — no explicit imports needed for `ref`, `computed`, `useRoute`, etc.
- Script setup block order: imports → props → emits → composables → reactive state → computed → methods → lifecycle hooks.
- **No direct Supabase calls from client code.** Always go through server API routes with Bearer auth.
- For subtree-scoped state, use `createInjectionState` from `@vueuse/core` (see CLAUDE.md for the pattern and when to reach for it vs `ref` / `useState` / Pinia).

### TypeScript

- Strict mode enabled globally
- Prefer interfaces for object shapes, types for unions / utilities
- Explicit return types on public functions
- Avoid `any`; use `unknown` if the type is genuinely unknown
- Derive types from Zod schemas via `z.infer<>` when schemas are the source of truth

### Database

- Migration filename pattern: `XXXX_yyyyMMdd_hhmmss_<description>.sql`
- Every migration needs a rollback file: `supabase/migrations/down/XXXX_..._DOWN.sql`
- RLS policies match on `get_app_user_id()`, not `auth.uid()` directly. The `public.users.id` is an app-level UUID; `users.auth_user_id` is the Supabase Auth ID.
- Role checks use `WHERE u.auth_user_id = auth.uid()` joined through `users.access_role_id` to `roles.id`.

---

## Commit Messages

Format (Conventional Commits, enforced by `commitlint` via husky):

```
<type>(<optional-scope>): <short description>

<optional body explaining why>
```

Types:

| Type | Use for |
|---|---|
| `feat` | New user-facing feature |
| `fix` | Bug fix |
| `refactor` | Behavior-preserving code change |
| `docs` | Documentation only |
| `test` | Adding or fixing tests |
| `chore` | Tooling, dependencies, config |
| `perf` | Performance improvement |
| `ci` | CI pipeline changes |
| `style` | Whitespace / formatting only |
| `build` | Build system / external deps |
| `revert` | Revert a prior commit |

**Attribution:** This project disables Claude's `Co-Authored-By: Claude` attribution globally. The `no-claude-co-author` rule in `commitlint.config.cjs` belt-and-suspenders-blocks it. Your git identity is sufficient.

### Examples

```
feat(bookings): add confirm-appointment email
```

```
fix(auth): resolve redirect loop on expired session

Auth middleware was redirecting to /login during token refresh.
Added a pending-refresh guard so the redirect only fires after
refresh completes or definitively fails.
```

### Guidelines

- Imperative mood: "add", not "added" or "adds"
- Subject line ≤ 72 characters (commitlint will reject longer)
- Blank line between subject and body
- Explain the **why** in the body; the diff shows the **what**
- Reference related issues / PRs as `Closes #123` or `Refs #456` in the body

---

## Pull Requests

### Before submitting

1. `pnpm ci:precheck` passed (runs automatically on pre-push)
2. Feature tested manually (local dev or Vercel preview once wired)
3. Screenshots for UI changes included in the PR description
4. **`CHANGELOG.md` updated** with a concise one-line summary of the change (always — dev-facing log)
5. **`RELEASE_NOTES.md` updated** if the change is user-visible (UI or logic affecting user behavior) — user-friendly prose for end users / support / sales
6. `CLAUDE.md` updated **only in its own PR** if you're adding a project-wide convention

### PR description template

```markdown
## Summary
<1–3 sentences: what and why>

## Changes
- <specific change 1>
- <specific change 2>

## Testing
- [ ] Unit / component tests added or updated
- [ ] E2E test added (for critical user flows)
- [ ] Manual testing completed

## Screenshots (if UI changed)
<drop images here>

## Related
Closes #<issue>
```

### Review expectations

- CI must be green (`lint-commits`, `validate-migrations`, `lint`, `test-unit`, `test-e2e`, `build`, `semgrep`)
- Address every review comment — resolve with a reply or a commit
- Merge with `--squash` so `main` history stays linear
- Delete the remote branch on merge (`--delete-branch`)

---

## Testing

### Test-Driven Development (TDD)

The team's default is write-tests-first: RED → GREEN → REFACTOR. Write the failing test before implementation. Claude Code's `superpowers:test-driven-development` skill enforces this if you use it.

### Test suite layout

The Vitest suite is split into two projects for speed:

- **`unit`** (`environment: 'node'`) — covers `tests/{api,server,integration,shared,utils,i18n}/**`. Use for pure logic, server utilities, API handlers, Zod schema validation. ~10× faster startup than the Nuxt env.
- **`nuxt`** (`environment: 'nuxt'` — happy-dom + Vue) — covers `tests/{components,composables,middleware,plugins,stores,unit}/**`. Use for anything that imports Vue / Nuxt APIs or auto-imports (`useI18n`, `useRuntimeConfig`, `createError`, etc.).

If a test under `tests/api/` or `tests/server/` uses Nuxt runtime globals, it must be moved to the `nuxt` project — update `vitest.config.ts`.

### Commands

```bash
pnpm test                         # watch mode (interactive)
pnpm test:run                     # both projects, single run
pnpm test:unit                    # unit project only (fast)
pnpm test:nuxt                    # nuxt project only (slower but realistic)
pnpm test:related <file>          # tests whose import graph touches <file>
pnpm test:changed                 # tests affected by uncommitted changes
pnpm test:coverage                # with coverage report
pnpm test:e2e                     # Playwright E2E (headless)
pnpm test:e2e:ui                  # Playwright E2E with interactive UI
```

### Coverage target

**80%** across branches, functions, lines, statements.

### Writing tests — style

```typescript
// tests/composables/useAuth.test.ts
import { describe, it, expect, vi } from 'vitest'

vi.mock('vue-i18n', () => ({
  useI18n: vi.fn(() => ({ t: (key: string) => key }))
}))

import { useAuth } from '~/composables/useAuth'

describe('useAuth', () => {
  it('returns null when not authenticated', () => {
    const { appUser } = useAuth()
    expect(appUser.value).toBeNull()
  })
})
```

Gotchas to know:
- `mockNuxtImport` macro — don't call multiple times for the same import (last call wins)
- `vi.hoisted()` — required for mock variables referenced in `vi.mock()` factories
- Boolean prop defaults — Vue's casting makes `undefined` resolve to `false`; always explicitly pass `:prop="true"` when you want true

---

## Security & Gotchas

- **Never commit `.env`, credentials, or API keys.** `.env` is gitignored — keep it that way.
- **Never paste `.env` contents into Claude or any AI tool.** Transcripts can be cached externally.
- **RLS joins use `get_app_user_id()`**, not `auth.uid()` directly. `public.users.id` is an app-level UUID separate from Supabase Auth — always join through `users.auth_user_id = auth.uid()`. See `CLAUDE.md` for the canonical pattern.
- **No direct Supabase calls from client code** — always go through server API routes with Bearer auth. The exception is realtime subscriptions (OK on client).
- **`super_admin` / administrator role parity** — when checking roles, include all admin-tier roles (`administrator`, `designer` per current scope). Missing a role is the top cause of "I can't see X" bugs.
- **CSP and inline scripts** — Nuxt injects inline `<script>` tags for hydration; a strict `script-src 'self'` CSP breaks hydration. CSP belongs on API routes (JSON), not on HTML pages — at least until nonce-based CSP is wired up.

---

## Documentation

When to document:

| Artifact | Location | When |
|---|---|---|
| Implementation plan | `ai_docs/dev_plans/XXXX_*.md` | Before any non-trivial feature — produced by `plan-next-feature-vue-nuxt` skill or by hand |
| Follow-up backlog | `ai_docs/backlog/app_backlog.md` | Any out-of-scope idea discovered while planning or executing |
| Lessons | `ai_docs/lessons/` | After a mistake or surprise — capture root cause and prevention rule |
| Project conventions | `CLAUDE.md` | A new rule every future Claude session must know (its own small PR) |
| User guides / architecture / API | `docs/` tree | Reference docs for devs or users |
| Top-level overview | `README.md` | Keep it short — link out rather than inline |
| Dev-facing changelog | `CHANGELOG.md` | **Always** — concise one-line summary of each shipped PR, grouped by release (Conventional-Commits-style) |
| User-facing release notes | `RELEASE_NOTES.md` | **Only for user-visible changes** (UI, logic affecting user behavior) — human-friendly prose for end users / support / sales |

---

## Getting Help

1. **Existing docs first:** `CLAUDE.md`, this file, `ai_docs/dev_process/claude_code_team_handbook.md`, `docs/`.
2. **Search PRs:** `gh pr list --search <keyword>` or `gh pr list --state merged --limit 30`.
3. **Team chat** for real-time questions.
4. **Open a discussion issue** for design debates worth archiving.

Thanks for contributing.
