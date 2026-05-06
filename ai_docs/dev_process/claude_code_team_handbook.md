# Claude Code — Team Development Handbook (<app>)

**Audience:** Developers joining the <app> team who want to use Claude Code effectively.
**Scope:** (1) install Claude Code, (2) replicate the team's configuration, (3) work safely in parallel with other developers via git worktrees, (4) use the skills / slash commands / subagents the team relies on, and (5) follow the integrated planning-to-ship pipeline.

**Prerequisite reading order:**
1. `CLAUDE.md` at the repo root — project coding rules Claude itself follows. Read it to understand why Claude pushes back on certain patterns.
2. This handbook.
3. `CONTRIBUTING.md` — the human-developer view of the same workflow.
4. The `plan-next-feature-vue-nuxt` skill files under `.claude/skills/plan-next-feature-vue-nuxt/` — SKILL.md (playbook) + template.md (plan structure) + project-anchors.md (project-specific facts).

---

## 1. Install Claude Code

```bash
# macOS
brew install anthropic-claude-code     # or: npm i -g @anthropic-ai/claude-code

claude --version                       # verify
claude login                           # one-time browser OAuth
```

Open the repo in a terminal and run `claude` to start an interactive session. Claude reads `CLAUDE.md` and the `.claude/` directory automatically.

---

## 2. Configuration layers — what lives where

Claude Code merges configuration from four layers (most specific wins). Understanding these layers is what lets the team work in parallel without stepping on each other.

| Layer | File | Scope | Tracked in git? | Purpose |
|---|---|---|---|---|
| 1. User global | `~/.claude/settings.json` | All projects on your machine | **No** (personal) | Your personal defaults — plugin marketplaces, hooks, sound, auto-allow globs for <app> worktrees |
| 2. User rules | `~/.claude/rules/common/*.md` | All projects | **No** (personal) | Your coding-style rules, git workflow, testing requirements, agent orchestration preferences |
| 3. Project committed | `.claude/settings.json` | This repo | **Yes** | Team-wide plugin whitelist — everyone gets the same plugin set |
| 4. Project local | `.claude/settings.local.json` | This repo | **No** (gitignored) | Your personal allow-list for bash commands, MCP servers, etc. — never committed |

Also committed in the repo:
- `.claude/agents/*.md` — subagent definitions (see §8).
- `.claude/commands/*.md` — slash commands (see §6).
- `.claude/skills/*/SKILL.md` — skill bundles including the team's primary planning skill (see §7).

---

## 3. First-time setup

After cloning the repo:

### 3a. Your global `~/.claude/settings.json` (copy this exactly)

Replace `<YOUR_USER>` with your own username. This is the minimum config the team uses. The path globs are worktree-aware so Claude can edit files in any `<app>-<feature>` worktree directory without re-prompting you.

```json
{
  "permissions": {
    "defaultMode": "auto",
    "allow": [
      "Read(//Users/<YOUR_USER>/Documents/<your-projects-dir>/<app>/**)",
      "Read(//Users/<YOUR_USER>/Documents/<your-projects-dir>/<app>-*/**)",
      "Edit(//Users/<YOUR_USER>/Documents/<your-projects-dir>/<app>/**)",
      "Edit(//Users/<YOUR_USER>/Documents/<your-projects-dir>/<app>-*/**)",
      "Write(//Users/<YOUR_USER>/Documents/<your-projects-dir>/<app>/**)",
      "Write(//Users/<YOUR_USER>/Documents/<your-projects-dir>/<app>-*/**)",

      "Bash(ls:*)", "Bash(cat:*)", "Bash(grep:*)", "Bash(find:*)",
      "Bash(head:*)", "Bash(tail:*)", "Bash(wc:*)", "Bash(tree:*)",
      "Bash(echo:*)", "Bash(test:*)", "Bash(awk:*)", "Bash(cut:*)",
      "Bash(tr:*)", "Bash(xargs:*)", "Bash(sort:*)",

      "Bash(git status:*)", "Bash(git log:*)", "Bash(git diff:*)",
      "Bash(git show:*)", "Bash(git branch:*)", "Bash(git worktree:*)",
      "Bash(git check-ignore:*)", "Bash(git ls-tree:*)",

      "Bash(pnpm install)", "Bash(pnpm install:*)",
      "Bash(pnpm typecheck:*)", "Bash(pnpm lint:*)",
      "Bash(pnpm test:*)", "Bash(pnpm test:run:*)",
      "Bash(pnpm test:unit)", "Bash(pnpm test:nuxt)",
      "Bash(pnpm build:*)", "Bash(pnpm dev)",
      "Bash(pnpm list:*)", "Bash(pnpm ls:*)", "Bash(pnpm exec:*)",
      "Bash(pnpm new-feature:*)", "Bash(pnpm cleanup-worktree:*)",
      "Bash(pnpm ci:precheck:*)", "Bash(pnpm ci:wait:*)",

      "Bash(gh pr:*)", "Bash(gh run:*)", "Bash(gh auth:*)", "Bash(gh api:*)"
    ]
  },
  "enabledPlugins": {
    "superpowers@claude-plugins-official": true,
    "claude-md-management@claude-plugins-official": true,
    "skill-creator@claude-plugins-official": true
  },
  "extraKnownMarketplaces": {
    "superpowers-marketplace": { "source": { "source": "github", "repo": "obra/superpowers-marketplace" } },
    "voltagent-subagents":    { "source": { "source": "github", "repo": "VoltAgent/awesome-claude-code-subagents" } },
    "claude-code-workflows":  { "source": { "source": "github", "repo": "wshobson/agents" } }
  },
  "effortLevel": "high"
}
```

Explanation of important keys:
- `defaultMode: "auto"` — Claude auto-approves tool calls that match the allow-list, prompts otherwise.
- `Read/Edit/Write` globs — the `<app>-*/**` pattern covers every feature worktree automatically.
- `enabledPlugins` — plugins pull in additional skills, commands, and subagents at the user level (see §5).
- `extraKnownMarketplaces` — makes the three repos below installable via the plugin browser.

### 3b. Your user rules (optional but recommended)

See `~/.claude/rules/common/` in the Tech Lead's setup. Copy the files into your own `~/.claude/rules/common/` so Claude uses the same coding-style, git-workflow, testing, and agent-orchestration defaults the team uses. These are personal preferences — not committed to the repo — but keeping them aligned reduces friction during code review.

### 3c. Authenticate external services

```bash
gh auth login          # GitHub CLI — required for PR / CI-watch commands
supabase login         # Supabase CLI — required for migrations (only if doing DB work)
```

---

## 4. The `.claude/` directory in this repo (what you get for free)

When you clone the repo, these are already set up for you:

```
.claude/
├── agents/            # subagent definitions (tracked) — see §8
├── commands/          # slash commands (tracked) — see §6
├── skills/            # skills (tracked) — see §7
├── settings.json      # Team plugin whitelist (tracked)
└── settings.local.json # Your personal allow-list (gitignored)
```

**How team members interact with them:**
- To run a slash command: type `/commit`, `/review`, `/ss-create-new-implementation-plan-using-template`, etc.
- To use a subagent: ask Claude "use the solution-architect agent to ...", "use the qa-test-case-writer to ...".
- Skills are auto-invoked by Claude when your task description matches their `description` front-matter — no explicit call needed.

---

## 5. Plugins — what's installed and why

Plugins are bundles of skills/commands/agents distributed via plugin marketplaces (git repos). The team's shared baseline is defined in the repo's `.claude/settings.json`; your personal add-ons live in your global `~/.claude/settings.json`.

### Team-baseline plugins (repo `.claude/settings.json`)

| Plugin | Source | What it gives you |
|---|---|---|
| `superpowers` | obra/superpowers-marketplace | Process skills: brainstorming, writing-plans, executing-plans, TDD, debugging, worktrees, code-review loop, verification-before-completion, finishing-a-development-branch |
| `frontend-design` | obra/superpowers-marketplace | High-quality frontend generation — distinctive UI output (opt-in during planning) |
| `feature-dev` | obra/superpowers-marketplace | Guided feature development flow |
| `code-review` | obra/superpowers-marketplace | PR review pipeline |
| `pr-review-toolkit` | obra/superpowers-marketplace | Silent-failure hunter, comment analyzer, type-design analyzer |
| `commit-commands` | obra/superpowers-marketplace | `/commit`, `/commit-push-pr`, `/clean_gone` worktree janitor |
| `claude-md-management` | obra/superpowers-marketplace | Audit and revise CLAUDE.md |
| `code-simplifier` | obra/superpowers-marketplace | Simplify changed code |

### Optional personal plugins (your `~/.claude/settings.json`)

| Plugin | Source | When to enable |
|---|---|---|
| `voltagent-lang` | VoltAgent/awesome-claude-code-subagents | You want language-specialist subagents (`vue-expert`, `typescript-pro`, `rust-engineer`, etc.) |
| `everything-claude-code` | marketplace | Large buffet of patterns — heavy, selectively enable |
| `n8n-mcp-skills` | czlonkowski/n8n-skills | You're doing n8n workflow work |

**Rule of thumb:** keep the team baseline in `.claude/settings.json` minimal and shared; put personal productivity plugins in your global settings. Don't enable plugins in the repo that the rest of the team hasn't agreed on.

---

## 6. Slash commands — quick reference

Commands live in `.claude/commands/*.md` and are invoked by typing `/<name>`.

| Command | Purpose |
|---|---|
| `/ss-create-new-implementation-plan-using-template` | **Legacy** — uses the older template. Kept for compatibility; prefer the `plan-next-feature-vue-nuxt` skill for new plans (see §7). |
| `/ss-save-dev-plan` | Persist the plan currently in the conversation to `ai_docs/dev_plans/`. |
| `/commit` | Stage, commit with a conventional-commits message, sanity-check. |
| `/review` | Invoke the `code-reviewer` agent on current unstaged changes or a specified target. |
| `/test` | Run tests relevant to the change. |
| `/issue` | Create a GitHub issue. |
| `/primer` | Load high-value context at the start of a session. |
| `/team-setup` | Print this handbook for onboarding a new developer. |
| `/custom-init` | One-time project initialization helper. |

Plugin-provided commands (once enabled): `/commit-push-pr`, `/clean_gone`, and the PR-review-toolkit commands.

---

## 7. Skills — the planning-to-ship pipeline

Skills live in `.claude/skills/<name>/SKILL.md` and auto-fire when your request matches the `description` field.

### The primary planning skill: `plan-next-feature-vue-nuxt`

**Use this for any non-trivial feature, refactor, migration, or infrastructure change.** It produces a comprehensive, options-driven implementation plan with:
- Mandatory 2+ options analysis (the team explicitly values exploring alternatives)
- Current-state survey based on real file reads
- Specialist agent consultation during options analysis (solution-architect, database-reviewer, security-reviewer, technical-project-lead)
- Optional performance assessment (reasoned before/after, opt-in only)
- Optional UI design hook (user picks `ui-ux-pro-max` / `frontend-design` / both / neither if UI work is in scope)
- Second-order consequences (RED/YELLOW/GREEN triage)
- Phased implementation steps with checkpoint gates
- Rollout + rollback strategy
- Named success criteria and risks
- Project-specific anchors (migration rollback files, worktree workflow, RLS patterns)

Output: `ai_docs/dev_plans/XXXX_yyyyMMdd_hhmmss_<slug>.md` plus the next command you need to run (worktree creation).

Skill directory: `.claude/skills/plan-next-feature-vue-nuxt/`
- `SKILL.md` — the playbook (project-agnostic)
- `template.md` — the plan structure (project-agnostic)
- `project-anchors.md` — <app>-specific facts (swap this file to reuse the skill in another project)

### The integrated pipeline (8 phases)

```
1. EXPLORATION  →  superpowers:brainstorming (optional, for fuzzy requirements)
2. PLANNING     →  plan-next-feature-vue-nuxt  (+ specialist agents)
                   (+ ui-ux-pro-max if UI work + user opted in during planning)
                   (+ performance assessment if user flagged perf as important)
3. ISOLATION    →  superpowers:using-git-worktrees  →  pnpm new-feature <slug>
4. EXECUTION    →  superpowers:executing-plans (sequential)
                   OR superpowers:subagent-driven-development (parallel-friendly)
                   (+ qa-test-case-writer, developer-*, code-reviewer agents)
                   (+ frontend-design if UI work + user opted in for execution)
                   (+ systematic-debugging on failure)
5. VERIFICATION →  superpowers:verification-before-completion
                   (+ database-reviewer / security-reviewer / code-reviewer)
                   (+ technical-project-lead for launch-readiness on high-blast-radius PRs)
                   (+ perf assessment review if opted in — informational, not blocking)
6. REVIEW LOOP  →  superpowers:requesting-code-review ⇄ receiving-code-review
                   (+ backlog handoff: follow-ups → ai_docs/backlog/app_backlog.md)
7. SHIP         →  superpowers:finishing-a-development-branch
                   (tests-pass + merge/PR/keep/discard + worktree cleanup)
8. POST-RELEASE →  technical-writer agent
                     — CHANGELOG.md (ALWAYS — concise one-line summary of each change)
                     — RELEASE_NOTES.md (ONLY if change is user-visible — UI or logic)
                     — i18n parity check across locales
                     — CLAUDE.md amendments if new conventions emerged
                   technical-project-lead agent (post-release learning capture)
```

The full reference diagram is inside `SKILL.md` of the skill itself.

### Key skills

| Skill | When it fires |
|---|---|
| `plan-next-feature-vue-nuxt` | "plan this feature", "create an implementation plan", "draft a dev plan" — THE primary planning entry point |
| `ss-create-new-implementation-plan-using-template` | Legacy variant using the older template — prefer the one above |
| `ss-save-dev-plan` | "save the plan", "persist this plan" |
| `brainstorming` | Any creative / open-ended request; auto-triggers when requirements are fuzzy |
| `writing-plans` | General-purpose planning for multi-step tasks |
| `executing-plans` | When you have a written plan and need to run it phase-by-phase |
| `subagent-driven-development` | Executing a plan with independent tasks in parallel |
| `dispatching-parallel-agents` | 2+ independent tasks that can run without shared state |
| `test-driven-development` | Writing new features / bug fixes — enforces RED → GREEN → REFACTOR |
| `systematic-debugging` | Any bug / test failure / unexpected behavior — before guessing |
| `using-git-worktrees` | Starting feature work that needs isolation from current workspace |
| `finishing-a-development-branch` | Implementation complete — structured merge/PR/keep/discard gate + cleanup |
| `requesting-code-review` | Completing tasks, before merging |
| `receiving-code-review` | When you get review feedback — push back on weak suggestions, don't blindly accept |
| `verification-before-completion` | Before claiming any work is "done" — runs local CI mirror |
| `writing-skills` | Creating or editing skill files |
| `using-superpowers` | Establishes how to find and use skills — auto-loaded at session start |
| `agent-browser` | Browser automation for UI testing |
| `ui-ux-pro-max` | UI/UX design intelligence (palettes, font pairings, charts, stack patterns) — invoked during planning if user opts in |

---

## 8. Subagents — when to delegate

Located in `.claude/agents/`. Ask Claude "use the X agent to …" and Claude spawns a subagent with its own context window. Useful for research, independent reviews, and parallel work.

| Agent | Use when |
|---|---|
| `solution-architect` | Making architectural / scalability / integration / platform decisions; producing ADRs |
| `technical-project-lead` | Initiative-level synthesis; build-vs-buy; launch-readiness gate on high-blast-radius PRs; post-release learning capture |
| `project-manager` | Issue creation, sprint planning, ticket grooming, priority-matrix scoring |
| `qa-strategic` | Test-plan design, coverage strategy, edge-case discovery |
| `qa-test-case-writer` | Writing tests first (TDD) for a feature or bug fix |
| `qa-e2e` | Running Playwright journeys; maintaining E2E suites |
| `code-reviewer` | Right after writing a logical chunk of code |
| `security-reviewer` | Code handling auth, user input, payments, secrets, RLS |
| `database-reviewer` | Writing SQL, migrations, schemas, RLS; query-plan analysis |
| `code-debugger` | Investigating a specific failure; root-cause analysis |
| `code-cleaner` | Dead code cleanup, duplication, refactor mechanics |
| `developer-fullstack` | End-to-end feature spanning DB → API → UI |
| `developer-frontend` | Vue/Nuxt-specific frontend work |
| `developer-backend` | Nuxt server routes, Supabase RPC, API design |
| `devops` | CI/CD, containers, deployment, monitoring |
| `technical-writer` | i18n maintenance, CLAUDE.md amendments, agent/command prose, docs/ taxonomy, README/CHANGELOG, doc rot cleanup |

Each agent's frontmatter constrains its tools and model. Advisory agents (reviewers, architect) use read-only tools + `opus`. Implementation agents (developer-*, code-cleaner) include write tools + `sonnet`. Don't change these without consulting the tech lead.

---

## 9. Day-to-day workflow — the golden path

**For any non-trivial feature work, use the worktree + PR flow combined with the 8-phase pipeline above.**

### Step 1 — Start from the main repo dir

```bash
cd ~/Documents/<your-projects-dir>/<app>   # main repo, stays on main
claude                                    # start Claude here for planning
```

### Step 2 — Plan the feature (Phase 1 + 2 of the pipeline)

Inside Claude, describe the feature in 3–5 sentences. The planning skill auto-fires:

```
> plan this feature: I want to add a "portfolio export to PDF" feature
> accessible from the Artist's dashboard. Available to administrators
> and designers. Must include last-modified image metadata. No UI
> design freedom needed — match the existing "appointment export"
> pattern.
```

The skill will:
1. Read `project-anchors.md` and CLAUDE.md conventions
2. Survey the current state via real file reads
3. Ask about performance concerns (you say "not important" if routine)
4. Ask about UI design hook if UI is in scope (you pick one of a/b/c/d)
5. Generate 2+ options with pros/cons, pick one with named dissent
6. **Pause for your approval** before filling the rest of the plan
7. Save to `ai_docs/dev_plans/XXXX_<date>_<name>.md`
8. Output the next command (worktree creation)

If the requirement is fuzzy, Claude will suggest `superpowers:brainstorming` first — take the suggestion.

### Step 3 — Create the worktree (Phase 3)

```bash
pnpm new-feature <short-slug>
cd ../<app>-<short-slug>
claude                                     # new Claude session inside the worktree
```

The plan file (on `main`) is inherited by the new feature branch. Open it in the worktree to confirm.

### Step 4 — Execute the plan (Phase 4)

Inside the worktree Claude session:

```
> execute the plan in ai_docs/dev_plans/XXXX_<date>_<name>.md
```

This invokes `superpowers:executing-plans` (sequential) or `subagent-driven-development` (parallel where the plan allows). Claude will:
- Follow the phased implementation steps
- Invoke `qa-test-case-writer` for TDD scaffolding
- Invoke `developer-frontend` / `-backend` / `-fullstack` for implementation
- Invoke `code-reviewer` after each chunk
- Invoke `systematic-debugging` on failure (rather than guessing)
- Invoke `frontend-design` during component work IF you opted in during planning

### Step 5 — Verification (Phase 5)

```
> use verification-before-completion before I commit
```

This runs `pnpm ci:precheck` locally (lint + typecheck + both vitest projects). For high-blast-radius changes (payments, migrations, auth), also:

```
> use technical-project-lead for launch-readiness review
```

Which produces a ship / no-ship checklist.

### Step 6 — Review loop (Phase 6)

```
> use requesting-code-review on my unstaged changes
```

Pair with:

```
> use receiving-code-review if the reviewer's suggestions seem questionable
```

Append any discovered follow-ups to `ai_docs/backlog/app_backlog.md`.

### Step 7 — Ship (Phase 7)

```
> use finishing-a-development-branch to close this out
```

This single skill:
- Verifies all tests pass
- Presents options (merge / PR / keep open / discard)
- Handles push → `pnpm ci:wait` → `gh pr create` → Vercel preview (once wired) → `gh pr merge --squash --delete-branch`
- Runs `pnpm cleanup-worktree <slug>`

### Step 8 — Post-release (Phase 8)

For every shipped PR:

```
> use technical-writer to update CHANGELOG.md with a concise summary of this
> change. If the change is user-visible (UI or logic affecting user behavior),
> also update RELEASE_NOTES.md in user-friendly prose. Verify i18n parity
> across locales. Amend CLAUDE.md only if a new project-wide convention emerged.
>
> use technical-project-lead to capture post-release learnings
```

Two distinct logs, one combined discipline:

- **`CHANGELOG.md` (always updated)** — dev-facing technical log. One line per shipped PR, grouped by release, Conventional-Commits-style entries. This is the searchable "what changed" reference.
- **`RELEASE_NOTES.md` (only for user-visible changes)** — user-facing prose notes. Written so end-users / support / sales can read it. Skip for pure refactors, internal tooling, CI, and anything that doesn't change what a user sees or does.

Lessons land in `ai_docs/lessons/` or `tasks/lessons.md`. The `technical-project-lead` agent writes structured post-release retros (did we hit the success metric? estimation accuracy? surprises worth preventing?).

---

## 10. Working in parallel with other developers

Because each developer works in their own `<app>-<feature>/` worktree with its own feature branch, there are **no local collisions**. Coordination surfaces at merge time:

- **Rebase before merge.** If another PR merged to `main` while yours was open, `git fetch origin && git rebase origin/main` from the feature worktree before merging.
- **Migrations.** Two developers cannot use the same `XXXX` prefix. The pre-push hook doesn't prevent a prefix collision — coordinate via team chat if both of you are creating migrations in the same sprint, or rename the prefix on rebase. CI enforces a matching rollback file under `supabase/migrations/down/`.
- **CLAUDE.md edits.** `CLAUDE.md` is a merge hotspot. Put project-wide rule additions in their own tiny PR, not bundled with a feature PR, so conflicts are trivial.
- **Plan files.** `ai_docs/dev_plans/` also numbers sequentially — same pattern as migrations; coordinate or rebase-and-renumber.
- **i18n files.** New keys land in both `en/` and `de/` in the same PR. New locale files must be registered in `nuxt.config.ts` in both the `en` and `de` arrays.
- **Shared secrets.** `.env` is gitignored; `pnpm new-feature` symlinks it from the main repo. If you rotate a secret, update the main-repo `.env` and every worktree picks it up automatically.
- **Hotfix while features in flight.** Keep the main repo directory on `main` for hotfixes. Create a throwaway worktree (`pnpm new-feature hotfix-X`) so in-progress feature worktrees stay untouched.

---

## 11. Troubleshooting

**Claude asks permission for every pnpm/gh command.**
→ You didn't copy the global `~/.claude/settings.json` allow-list in §3a. Fix and restart Claude.

**Claude can't see files in my worktree (`<app>-foo/...`).**
→ Your global settings `Edit/Read/Write` globs are missing the `<app>-*/**` variant. See §3a.

**Supabase plugin crashes on Nuxt boot in a worktree.**
→ `.env` is gitignored and the worktree is missing its symlink. `pnpm new-feature` creates it automatically; if you made the worktree manually with `git worktree add`, run:
```bash
ln -s ../<app>/.env .env
```

**`pnpm ci:wait` returns 0 but CI is actually red.**
→ You're on an older hooks checkout — pull `main` and re-install hooks (`pnpm exec husky`).

**Planning skill picks wrong file prefix.**
→ Claude picks the next increment from the newest file in `ai_docs/dev_plans/`. If two devs committed plans out-of-order, rebase and renumber the smaller PR.

**A subagent can't find a skill or plugin.**
→ Subagents inherit the parent's plugin configuration but can lack global settings. Restart Claude in the project directory, not in a subdirectory outside the worktree.

**commitlint rejects my commit message.**
→ The message doesn't match Conventional Commits or violates a project-specific rule (72-char subject limit, no Claude co-author footer). Amend the message and retry. Bypass with `--no-verify` only when absolutely necessary.

---

## 12. Security & secrets

- **Never hardcode secrets** — use `.env` and `useRuntimeConfig()`.
- **Never paste `.env` contents into Claude.** Claude's transcript is cached in `~/.claude/sessions/` and could be synced to third-party marketplaces.
- **RLS parity** — every RLS policy must join `users.auth_user_id = auth.uid()` (not `users.id = auth.uid()`) and use `get_app_user_id()` when comparing to owner columns. The `security-reviewer` agent flags divergence automatically. See `CLAUDE.md` for the canonical pattern.
- **Review subagent tool usage** — the `developer-*` and `code-cleaner` agents have `Write`, `Edit`, `Bash`. Treat them as you would a junior dev with PR access.

---

## 13. Quick mental model

> Claude Code reads `CLAUDE.md` + `.claude/` from the repo, merges them with your global `~/.claude/` config, and uses the allow-list to decide which tool calls to auto-run. Plugins pull in additional skills/commands/agents from marketplace git repos. Skills are auto-triggered by description matching; commands are user-triggered with `/name`; subagents are delegated explicitly.
>
> For features, always follow the 8-phase pipeline:
> **brainstorm (if fuzzy) → plan-next-feature-vue-nuxt → pnpm new-feature → executing-plans → verification-before-completion → requesting-/receiving-code-review → finishing-a-development-branch → technical-writer + technical-project-lead (post-release)**.
>
> Each phase hands off to the next with a named output. Specialist agents get invoked where depth is needed; their outputs get synthesized, not duplicated.

Welcome to the team.
