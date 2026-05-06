# <YourDomain> App — Developer Onboarding & Daily Workflow

> **Audience:** a developer joining the `<your-org>/<app>` repository for the first time.
> **Scope:** how we work day-to-day — parallel development with git worktrees, PR flow, CI/CD,
> hooks, local verification loops, and how to use Claude Code (our primary AI pair programmer)
> safely and productively.
>
> This document is the single source of truth for **process**. For project **conventions** (code
> style, DB patterns, testing rules, RLS, naming) read [`CLAUDE.md`](../../CLAUDE.md) at the repo
> root first. For the product spec see
> [`project_inputs/<app>-prd-input.md`](../<app>-prd-input.md).

---

## 1. Mental model in one paragraph

We practice **parallel development with isolated git worktrees**. The main checkout at
`~/.../<app>/` always stays on `main`. Each feature lives in its own worktree directory
next to it (`../<app>-<feature>`) on its own `feature/<name>` branch. You push that branch, open a
**Pull Request against `main`**, wait for CI to go green, click the preview URL, self-review, then
**squash-merge and delete the branch**. Hotfixes and doc-only changes may go direct to `main`
from the main checkout. The tooling (`pnpm new-feature`, `pnpm cleanup-worktree`, `pnpm ci:wait`)
exists so none of this requires memorizing git commands.

---

## 2. Prerequisites (one-time, per developer)

### 2.1 Tools

| Tool | Required version | Install |
|---|---|---|
| Node.js | >= 22.13 | `brew install node@22` or [nvm](https://github.com/nvm-sh/nvm) |
| pnpm | >= 10.27 | `corepack enable && corepack prepare pnpm@latest --activate` |
| Git | >= 2.45 | `brew install git` |
| GitHub CLI (`gh`) | >= 2.80 | `brew install gh` — then `gh auth login` |
| Supabase CLI | >= 2.10 | `brew install supabase/tap/supabase` |
| Claude Code CLI | latest | See [claude.com/code](https://claude.com/code) — optional but strongly recommended |
| `jq` | any | `brew install jq` — required by `scripts/ci-wait.sh` |

### 2.2 Access

Ask the repo owner to grant you:

- **Write** access to `<your-org>/<app>`.
- Invites to the **Vercel**, **Supabase**, **Sentry**, **PostHog**, **Stripe**, **Resend**,
  and **Trigger.dev** projects for the app.
- `.env` secrets — delivered via 1Password / secure channel. **Never** request secrets over
  plain Slack / email.

### 2.3 Local bootstrap

```bash
git clone git@github.com:<your-org>/<app>.git
cd <app>
cp .env.example .env                     # fill in values from the secrets channel
pnpm install                             # runs `nuxt prepare` via postinstall
pnpm dev                                 # verify http://localhost:3030 loads
```

Once `pnpm dev` renders the home page, your environment is healthy.

---

## 3. Repository layout (quick reference)

```
<app>/                 # main checkout — stays on `main` always
├── app/                            # Vue/Nuxt frontend (Nuxt 4 srcDir)
├── server/                         # Nitro server routes, schemas, ai/ utils
├── shared/                         # types consumed by both client + server
├── supabase/migrations/            # DB migrations (incl. down/ rollbacks)
├── trigger.dev/                    # Trigger.dev background jobs
├── tests/{unit,components,api,e2e} # vitest + playwright
├── i18n/locales/{en,de}            # translation JSON
├── ai_docs/
│   ├── dev_plans/                  # implementation plans (XXXX_yyyyMMdd_hhmmss_name.md)
│   ├── dev_templates/              # plan templates (task_template_vue_nuxt_supabase.md)
│   ├── prep/                       # upstream product prep docs
│   ├── lessons/                    # post-mortems, "never again" notes
│   └── backlog/                    # follow-up items not yet prioritized
├── project_inputs/                 # raw inputs (PRD input, widgets, this doc)
├── scripts/                        # new-feature, cleanup-worktree, ci-wait, validate-*
├── .husky/                         # pre-commit, pre-push git hooks
├── .github/workflows/              # ci.yml, codeql.yml
├── .claude/                        # Claude Code project-level config (agents/, skills/, etc.)
├── CLAUDE.md                       # project conventions — read this
└── README.md                       # setup, scripts, stack
```

---

## 4. The daily workflow (parallel worktree + PR)

**Default rule:** every non-trivial change starts with a worktree and ends with a PR.
Fast-path direct-to-main pushes are allowed only for the narrow cases in §5.

### 4.1 Start a new feature

```bash
cd ~/Documents/<your-projects-dir>/<app>   # must be the MAIN checkout, on main
pnpm new-feature supplier-onboarding              # creates ../<app>-supplier-onboarding
```

Behind the scenes, `scripts/new-feature.sh`:

1. Validates the name (`^[a-z0-9][a-z0-9-]*$` — lowercase kebab).
2. `git worktree add ../<app>-<name> -b feature/<name>`.
3. Symlinks `.env`, `.env.local` (if present), `.mcp.json`, and
   `.claude/settings.local.json` from the main repo into the new worktree — without this the
   Supabase plugin crashes on dev startup and Claude Code re-prompts for every permission.
4. Runs `pnpm install` in the new worktree so IDE/TS server work immediately.

**Why worktrees?** Two real problems they solve:

- **Parallel dev servers without port / cache collisions.** Each worktree has its own
  `.nuxt/`, `node_modules/.cache/`, vitest watch state, and TypeScript language server.
- **Zero context-switch friction.** No `git stash` needed to switch features; just `cd` to the
  other directory.

**Never** run `git checkout -b` or `git switch -c` in the main checkout. The main checkout stays
on `main`. If anything else needs committing, make a worktree for it.

### 4.2 Develop

```bash
cd ../<app>-supplier-onboarding
code .                                     # or idea, cursor, whatever you use
pnpm dev                                   # dev server on :3030 (or a port of your choice)
```

Test-driven development is the house style. Write the test first, watch it fail, write the
minimal code that passes, refactor. See [`CLAUDE.md`](../../CLAUDE.md) → "Testing" for paths and
the 80 % coverage floor.

### 4.3 Commit

```bash
git add <files>
git commit -m "feat(bookings): add Stripe deposit link generator"
```

On commit, `.husky/pre-commit` runs `pnpm lint-staged`:

- ESLint `--fix` on staged `.ts .vue .js .mjs`.
- `vitest related --run` on tests whose import graph touches the staged files.

Typical round-trip: a few seconds. If lint auto-fixes something, the fixed content is staged
for you — just re-run `git commit` (or let your editor's git integration retry).

**Commit messages:** Conventional Commits (`feat`, `fix`, `refactor`, `docs`, `test`, `chore`,
`perf`, `ci`). One-line subject ≤ 72 chars, imperative mood, present tense. Body optional but
encouraged for non-obvious *why*.

### 4.4 Push the feature branch

```bash
git push -u origin feature/supplier-onboarding     # first push
git push                                           # subsequent
```

On push, `.husky/pre-push` runs `scripts/pre-push-check.sh`, which executes the *fast* CI jobs
locally:

- `pnpm lint`
- `pnpm typecheck`
- `pnpm test:run`

Typical duration: 1–3 min. Catches ~80 % of CI failures before they reach GitHub.

Bypass with `git push --no-verify` **only** when you explicitly want CI to evaluate a WIP push
(e.g. to reproduce an E2E failure that only happens in CI).

### 4.5 Open a PR

```bash
gh pr create --fill --base main
```

`--fill` uses your commit message as the PR title and body. Edit in the GitHub UI after opening
if the description needs more context.

On PR open:

- **GitHub Actions** triggers `.github/workflows/ci.yml` — validates migrations, lints,
  typechecks, runs tests with coverage, runs E2E against Playwright, builds the app.
- **Vercel** posts a preview URL comment on the PR
  (`<app>-git-feature-supplier-onboarding-<your-org>.vercel.app`).
- **GitHub CodeQL** runs SAST scanning on a schedule and on every PR.

### 4.6 Wait for CI, self-review, click the preview

```bash
pnpm ci:wait
```

`scripts/ci-wait.sh` polls for *all* workflow runs on your SHA, watches them in parallel, and
on any failure dumps the failed step logs (via `gh run view --log-failed`) directly into your
terminal. You read, fix, commit, push, and run `pnpm ci:wait` again. This replaces the "hunt
through the GitHub Actions UI" loop.

**Before clicking merge:**

- Open the Vercel preview URL and click through the feature in a real browser.
- Read your own diff in the PR's "Files changed" tab — it's a different view than your IDE
  and catches things.

### 4.7 Merge

```bash
gh pr merge --squash --delete-branch
```

- `--squash` collapses your feature commits into a single commit on `main`. Linear history,
  easier bisect.
- `--delete-branch` removes the remote branch after merge. The local branch ref is preserved
  locally (in case you want to revisit).

GitHub Actions re-runs on `main` with the squashed commit, and Vercel deploys to **production**
once CI is green on `main`.

### 4.8 Clean up the worktree

```bash
cd ..
pnpm cleanup-worktree supplier-onboarding
```

`scripts/cleanup-worktree.sh` refuses to run if the worktree has uncommitted changes or
untracked files — override with `--force`. It removes the directory, prunes stale
`origin/feature/*` refs, and leaves your local branch alone (delete with
`git branch -D feature/supplier-onboarding` if you want to tidy up).

---

## 5. When direct-to-`main` is acceptable

Only these narrow cases:

- Documentation-only commits (`CLAUDE.md`, `README.md`, `ai_docs/*`, this doc).
- Single-atomic-commit hotfix where you are 100 % certain, tests pass locally, no other work
  is in flight.
- Dependency version bumps with no runtime surface change (e.g. patch-level bump).

Workflow for direct-to-main:

```bash
# from the main checkout, on main
git pull --rebase origin main
# make the change
git add <files>
git commit -m "fix: ..."
git push origin main
pnpm ci:wait                               # don't leave CI red unattended
```

**If you're about to open a second terminal to do unrelated work while something else is
in-flight: stop and `pnpm new-feature` instead.** Five seconds of worktree setup is cheaper
than a bisect after two parallel direct-to-main pushes tangle.

---

## 6. Multi-developer scenarios

| Scenario | How |
|---|---|
| Two devs, two different features | Each `pnpm new-feature` their own, each pushes their own branch, each opens their own PR. No collision. |
| Two devs, one feature | Both check out the same `feature/<name>` branch (one via worktree, one via plain `git clone` + `git checkout`). Pull before pushing. Coordinate via commits on the shared branch. |
| Hotfix while features are in flight | Keep the main checkout on `main`. Make the hotfix in a throwaway worktree (`pnpm new-feature hotfix-cjd-webhook`) so the in-progress feature worktrees aren't disturbed. |
| Rebasing onto a newer `main` | From inside the feature worktree: `git fetch origin && git rebase origin/main`. Resolve conflicts, force-push with `--force-with-lease`. |

---

## 7. Database migrations (mandatory workflow)

Every migration **must** have a matching rollback. CI enforces this.

- **Up migrations** live in `supabase/migrations/` with the pattern
  `XXXX_yyyyMMdd_hhmmss_meaningful_change.sql` (e.g. `0007_20260501_143000_add_bookings_table.sql`).
- **Down migrations** live in `supabase/migrations/down/` with the pattern
  `XXXX_yyyyMMdd_hhmmss_meaningful_change_DOWN.sql`.
- `scripts/validate-migrations.sh` runs in CI and rejects:
  - Duplicate numeric prefixes.
  - Rollback files misplaced in the main `migrations/` directory.
  - Invalid date parts (month > 12, day > 31).
  - A new migration lacking its corresponding `_DOWN.sql`.

RLS rules: policies must use `get_app_user_id()`, **not** `auth.uid()` directly — see
[`CLAUDE.md`](../../CLAUDE.md) for the long explanation and the worked example.

---

## 8. Testing

| Layer | Framework | Location | When it runs |
|---|---|---|---|
| Unit | Vitest 4 | `tests/unit/**.test.ts` | pre-commit (related only), pre-push (full), CI |
| Component | Vitest 4 + Nuxt Test Utils | `tests/components/**.test.ts` | pre-push, CI |
| API | Vitest 4 | `tests/api/unit/**.test.ts` | pre-push, CI |
| E2E | Playwright | `tests/e2e/**.spec.ts` | CI only (expensive) |

Coverage floor: **80 %** on lines, functions, branches, statements — enforced in
`vitest.config.ts`. If a change drops coverage below 80 % on changed files, CI fails.

TDD loop: write the failing test → implement → green → refactor. When fixing a bug, add the
regression test first; it must fail on the unfixed code.

---

## 9. Continuous Integration / Deployment

### 9.1 Workflows

`.github/workflows/ci.yml` (adapted from <another-project>'s CI, streamlined for <app>):

| Job | Runs on | Purpose |
|---|---|---|
| `validate-migrations` | every PR / push | Enforces migration naming + down-file rules. |
| `lint` | every PR / push | `pnpm lint` + `pnpm typecheck`. |
| `test-unit` | every PR / push | `pnpm test:coverage` with the 80 % floor. |
| `test-e2e` | every PR / push | Playwright against a built app. |
| `build` | every PR / push | `pnpm build` — smoke-check that it compiles. |
| `deploy` | push to `main` only | Vercel production deploy. |
| `preview` | PR only | Vercel preview URL, commented on the PR. |

`.github/workflows/codeql.yml`: GitHub CodeQL SAST scanning on schedule + on PRs touching JS/TS.

### 9.2 Branch protection on `main` (one-time repo-admin setup)

GitHub → repo → Settings → Branches → "Add rule":

- **Branch name pattern:** `main`
- **Require a pull request before merging** ✅
- **Require status checks to pass before merging** ✅ → add:
  - `Lint & Type Check`
  - `Unit & Component Tests`
  - `Validate Migrations`
  - `Build`
- **Require branches to be up to date before merging** ✅
- **Do not allow bypassing the above settings** ✅
- Optionally require 1 reviewer approval for team setups.

Until branch protection is enabled, nothing prevents a direct-to-main push from shipping a
broken build via Vercel's auto-deploy. **Enable it before inviting other developers.**

### 9.3 Vercel preview deployments

Vercel is wired to deploy a preview for every branch push. The preview URL appears as a
comment on the PR. Always click it and exercise the feature in a real browser before clicking
merge — local dev can't fully replicate the serverless edge behavior.

---

## 10. Claude Code (our AI pair programmer)

We rely on Claude Code for planning, implementation, review, and CI debugging. To keep
everyone effective, the repo ships shared configuration:

### 10.1 What's in `.claude/` (project-level, committed)

| Path | Purpose |
|---|---|
| `.claude/agents/` | Custom agent definitions: `planner`, `code-reviewer`, `tdd-guide`, `security-reviewer`, `architect`, `build-error-resolver`, `e2e-runner`, `refactor-cleaner`, `database_reviewer`, `general-*` (backend, frontend, fullstack, devops, qa, pm, technical-writer, technical-project-lead, solution-architect, code-quality-debugger). |
| `.claude/commands/` | Slash commands: `/commit`, `/review`, `/brainstorm`, `/write-plan`, `/execute-plan`, `/proceed-autonomously`, `/primer`, `/test`, `/issue`, `/reviewpr`, `/custom-init`, `/evaluate_repository`, `/help-commands`, `/fix-github-issue`, `/create-prd`, and the `/ss-*` skills below. |
| `.claude/skills/` | Folder-based skills: `brainstorming`, `writing-plans`, `executing-plans`, `test-driven-development`, `systematic-debugging`, `requesting-code-review`, `receiving-code-review`, `finishing-a-development-branch`, `using-git-worktrees`, `using-superpowers`, `verification-before-completion`, `dispatching-parallel-agents`, `subagent-driven-development`, `writing-skills`, `agent-browser`, `ui-ux-pro-max`, and the `ss-*` skills. |
| `.claude/settings.json` | **Committed** — enables plugins for the project: `frontend-design`, `code-review`, `superpowers`, `feature-dev`, `code-simplifier`, `commit-commands`, `claude-md-management`, `pr-review-toolkit`, `explanatory-output-style`. |
| `.claude/settings.local.json` | **Gitignored** — personal permission allowlist + enabled MCP servers. Each developer maintains their own copy; see §10.4 for the recommended starting shape. |
| `.claude/worktrees/` | **Gitignored** — Claude Code's internal scratch worktrees. Never commit. |

### 10.2 The two `/ss-*` skills (custom to this project)

| Invocation | What it does |
|---|---|
| `/ss-create-new-implementation-plan-using-template` | Generates a comprehensive implementation plan from a feature requirement using `ai_docs/dev_templates/task_template_vue_nuxt_supabase.md`, saves it to `ai_docs/dev_plans/XXXX_yyyyMMdd_hhmmss_<name>.md`. Use **before** writing code. |
| `/ss-save-dev-plan` | Takes the plan currently in context and persists it to `ai_docs/dev_plans/` with the same naming convention. Use after a brainstorming session that produced an implementation plan you want captured. |

Both skills are shipped in `.claude/skills/ss-*/SKILL.md` so they're available to every
developer after clone. They're also mirrored in `.claude/commands/` so you can invoke them as
classic slash commands (`/ss-save-dev-plan`).

### 10.3 The global `~/.claude/rules/common/*.md` (applies to every project)

These files are loaded by Claude Code on every turn and enforce house-wide discipline:

- `coding-style.md` — immutability, small files, explicit error handling, no hardcoded values.
- `git-workflow.md` — Conventional Commits; PR process.
- `testing.md` — 80 % coverage floor, strict TDD loop.
- `performance.md` — model-selection strategy (Haiku 4.5 / Sonnet 4.6 / Opus 4.5), context
  window management, extended thinking, Plan Mode.
- `patterns.md` — skeleton-project reuse, Repository pattern, consistent API envelope.
- `hooks.md` — PreToolUse / PostToolUse / Stop hooks, cautious use of auto-accept.
- `development-workflow.md` — the research→plan→TDD→review→commit pipeline; agent usage.
- `agents.md` — agent orchestration matrix (planner, architect, tdd-guide, code-reviewer,
  security-reviewer, build-error-resolver, e2e-runner, refactor-cleaner, doc-updater).
- `security.md` — mandatory pre-commit security checklist, secret management, response
  protocol if a leak is detected.

New team members don't need to replicate these locally — they live in the user's own
`~/.claude/rules/common/` and apply to whichever projects they open. If you do want to adopt
them, ask the repo owner for a copy.

### 10.4 Recommended `.claude/settings.local.json` starter (personal, gitignored)

Copy this as your starting point, then let Claude Code prompt you and append entries
as needed:

```jsonc
{
  "permissions": {
    "allow": [
      // Filesystem scope — this repo + any worktrees
      "Read(//Users/<you>/Documents/<your-projects-dir>/<app>/**)",
      "Read(//Users/<you>/Documents/<your-projects-dir>/<app>-*/**)",
      "Edit(//Users/<you>/Documents/<your-projects-dir>/<app>/**)",
      "Edit(//Users/<you>/Documents/<your-projects-dir>/<app>-*/**)",
      "Write(//Users/<you>/Documents/<your-projects-dir>/<app>/**)",
      "Write(//Users/<you>/Documents/<your-projects-dir>/<app>-*/**)",

      // Shell reads (never mutating)
      "Bash(ls:*)", "Bash(cat:*)", "Bash(grep:*)", "Bash(find:*)",
      "Bash(head:*)", "Bash(tail:*)", "Bash(wc:*)", "Bash(tree:*)",
      "Bash(echo:*)", "Bash(test:*)", "Bash(awk:*)", "Bash(cut:*)",
      "Bash(tr:*)", "Bash(xargs:*)", "Bash(sort:*)",

      // Git — read-only + worktree management
      "Bash(git status:*)", "Bash(git log:*)", "Bash(git diff:*)",
      "Bash(git show:*)", "Bash(git branch:*)", "Bash(git worktree:*)",
      "Bash(git check-ignore:*)", "Bash(git ls-tree:*)",
      "Bash(git add:*)", "Bash(git commit:*)", "Bash(git push:*)",
      "Bash(git checkout:*)", "Bash(git merge:*)", "Bash(git rebase:*)",
      "Bash(git stash:*)", "Bash(git reset:*)", "Bash(git revert:*)",

      // pnpm
      "Bash(pnpm install)", "Bash(pnpm install:*)",
      "Bash(pnpm typecheck:*)", "Bash(pnpm lint:*)", "Bash(pnpm lint:fix)",
      "Bash(pnpm test:*)", "Bash(pnpm test:run:*)",
      "Bash(pnpm build:*)", "Bash(pnpm dev)",
      "Bash(pnpm list:*)", "Bash(pnpm ls:*)", "Bash(pnpm exec:*)",
      "Bash(pnpm add:*)", "Bash(pnpm remove:*)", "Bash(pnpm view:*)",
      "Bash(pnpm new-feature:*)", "Bash(pnpm cleanup-worktree:*)",
      "Bash(pnpm ci:wait)", "Bash(pnpm ci:precheck)",

      // GitHub CLI
      "Bash(gh pr:*)", "Bash(gh run:*)", "Bash(gh auth:*)",
      "Bash(gh api:*)", "Bash(gh repo:*)",

      // Supabase CLI
      "Bash(supabase db:*)", "Bash(npx supabase:*)",

      // Approved WebFetch domains
      "WebFetch(domain:ui.nuxt.com)",
      "WebFetch(domain:github.com)",
      "WebFetch(domain:docs.stripe.com)",
      "WebFetch(domain:supabase.com)",
      "WebFetch(domain:vercel.com)",
      "WebFetch(domain:trigger.dev)",
      "WebFetch(domain:posthog.com)",

      // MCP servers (see .mcp.json)
      "mcp__context7__resolve-library-id",
      "mcp__context7__query-docs",
      "mcp__time__get_current_time",
      "mcp__ide__getDiagnostics"
    ]
  },
  "enabledMcpjsonServers": ["context7", "time"]
}
```

Replace `<you>` with your macOS / Linux username. Then iterate — Claude Code will prompt for
any unapproved tool and you can append.

### 10.5 Optional: recommended global `~/.claude/settings.json` additions

If you want the same experience the team lead has:

- `"defaultMode": "auto"` — Claude Code auto-approves anything in your allowlist without
  prompting. Speeds up flow significantly; trusts the allowlist to contain only safe patterns.
- `"effortLevel": "high"` — wider reasoning budget on complex tasks.
- Enable the same plugins the repo uses (see `.claude/settings.json` in the repo).

### 10.6 MCP (Model Context Protocol) servers

Project-level `.mcp.json` is gitignored (can contain API keys). The **names** of servers the
project expects:

- `context7` — live library documentation lookups during coding.
- `time` — resolves "today / now" correctly without guessing.

Each developer maintains their own `.mcp.json` — copy the sample below into the repo root:

```jsonc
{
  "mcpServers": {
    "context7": {
      "type": "stdio",
      "command": "npx",
      "args": ["-y", "@upstash/context7-mcp"],
      "env": {}
    },
    "time": {
      "type": "stdio",
      "command": "uvx",
      "args": ["mcp-server-time", "--local-timezone=Europe/Zurich"],
      "env": {}
    }
  }
}
```

---

## 11. Implementation-plan discipline

For anything non-trivial (anything that touches > 2 files or adds a new feature), draft a plan
before writing code.

1. **Draft the plan** — `/ss-create-new-implementation-plan-using-template` in Claude Code, or
   write manually following `ai_docs/dev_templates/task_template_vue_nuxt_supabase.md`.
2. **Save it** — `/ss-save-dev-plan` or save manually to
   `ai_docs/dev_plans/XXXX_yyyyMMdd_hhmmss_<meaningful-name>.md`. `XXXX` is the next increment
   above the latest plan in that folder.
3. **Reference the plan in the PR description** — "implements
   `ai_docs/dev_plans/0007_…_stripe_deposit.md`" is enough for a reviewer to orient.

Plans are living documents. If you change direction during implementation, update the plan and
say why in the commit. Don't invent parallel realities where the code and plan disagree.

---

## 12. The "Stop-the-Line" rule

If anything unexpected happens — a test fails, the build breaks, a production smoke test shows
the wrong behavior — **stop adding features**. Preserve the evidence (error output, repro
steps), triage (reproduce → localize → minimize → root-cause → regression-test → verify), and
only then resume forward motion. New features on top of a red bar compound the debugging
surface.

The pattern is codified in [`CLAUDE.md`](../../CLAUDE.md) → "Error Handling and Recovery
Patterns". Read it before your first debug session.

---

## 13. Definition of Done

A change is ready to merge when:

- Behavior matches the acceptance criteria in the plan (or the issue / PRD section it links to).
- `pnpm ci:precheck` is green locally (lint + typecheck + tests).
- CI on the PR is green — `pnpm ci:wait` printed the passing summary.
- Risky changes sit behind a feature flag or config gate (see `configurations` table
  patterns). No half-ready code behind flags left on.
- The code follows the patterns documented in [`CLAUDE.md`](../../CLAUDE.md) — no new
  `auth.uid()` in RLS policies, no direct Supabase calls from the client, `U*` prefixes on
  Nuxt UI components, etc.
- Tests demonstrate the change. If you fixed a bug, a regression test proves the unfixed path
  was broken.
- The PR description has a 1-line summary of *what changed* and a 1-line summary of *how you
  know it works*.

---

## 14. Common traps (in order of how likely they are to bite you)

1. **Committing branch work in the main checkout.** The main checkout must stay on `main`.
   Always `pnpm new-feature <name>` for feature work, even if "it's just a quick change."
2. **Missing `.env` in a new worktree.** `scripts/new-feature.sh` symlinks it — if the symlink
   is missing (e.g. the main repo's `.env` didn't exist when you ran the script), the
   Supabase plugin crashes Nuxt on startup. Fix: `ln -s ../<app>/.env .env` from inside
   the worktree.
3. **Direct Supabase calls from the client.** Forbidden. Always call our server routes with
   `Authorization: Bearer <token>`. RLS + `requireOwnerOrRoles` enforce the rule on the server
   side; bypassing the server breaks that enforcement.
4. **Using `auth.uid()` directly in RLS policies.** Use `get_app_user_id()` — the mismatch
   between `auth.uid()` and `public.users.id` is documented in `CLAUDE.md` and has bitten this
   codebase before.
5. **Forgetting the `_DOWN.sql` migration.** CI will reject the PR. Always write the rollback
   alongside the up migration.
6. **Pushing with `--no-verify` as a habit.** The pre-push check exists because it catches
   real issues. Bypass only when you *want* CI to evaluate a WIP.
7. **Opening a second terminal with a second concurrent task without `pnpm new-feature`.**
   Two parallel edits in the same directory corrupt each other silently.
8. **Letting a red CI run sit unattended on `main`.** Vercel will try to deploy anyway and
   may ship a broken build. `pnpm ci:wait` after every direct-to-main push.
9. **Editing a file larger than 500 lines, a function > 50 lines, or a class > 100 lines.**
   Refactor first. The ESLint config flags lines > 100 chars.
10. **Hardcoded colors.** Use Tailwind's color system. Every background/text/border class
    needs a `dark:` variant (the theme has dark backgrounds — bare light-only colors break the
    hierarchy).

---

## 15. FAQ

**Q: Do I need Claude Code to contribute?**
No. It's strongly recommended because the repo ships `.claude/` configuration that makes the
team's conventions automatic, but every script, hook, and workflow is shell/pnpm-driven and
works the same without an AI assistant.

**Q: Where do I put prep / research notes that aren't yet a plan?**
`ai_docs/scratch/` or `ai_docs/notes/`. Once the idea matures into a plan, move it to
`ai_docs/dev_plans/` following the `XXXX_…` convention.

**Q: Can I commit directly from inside a Claude Code session?**
Yes — with `/commit` (bundled slash command) or by asking Claude to commit. The `.husky/`
hooks run either way. Be sure the commit message follows Conventional Commits.

**Q: How do I run a single test file?**
`pnpm test:run tests/unit/health.test.ts`.

**Q: What if `pnpm ci:wait` says "no CI runs found"?**
You probably forgot to `git push`, or the push was blocked by the pre-push hook. Check
`git log origin/feature/<name>..HEAD` — if non-empty, you still have local commits.

**Q: How do I add a new `.env` key?**
1. Add it to `.env.example` with a blank value (commit this).
2. Add it to your local `.env` with the real value (never commit `.env`).
3. If server-side, wire it via `useRuntimeConfig()` in `nuxt.config.ts` and use it from
   `server/` routes.
4. If client-side (very rare), add it under `runtimeConfig.public` and prefix with
   `NUXT_PUBLIC_`.
5. Update the team secrets store (1Password) so other devs can sync.

**Q: Can I push to `main` from a worktree?**
Technically yes (a worktree is a full working copy), but don't — the whole point of the
worktree workflow is the PR gate. Push the feature branch instead.

---

## 16. Where to go next

- **Start writing code:** read [`CLAUDE.md`](../../CLAUDE.md) end-to-end, then pick a ticket
  and run `pnpm new-feature <name>`.
- **Understand the product:**
  [`project_inputs/<app>-prd-input.md`](../<app>-prd-input.md) is the raw PRD input.
  The formal PRD will land in `ai_docs/prep/` once it's written.
- **See how an existing feature was built:** browse `ai_docs/dev_plans/` for completed plans
  and the linked PRs on GitHub.
- **Something unclear?** Open a draft PR with your question in the description — that's
  faster than Slack and captures the answer in a searchable place.
