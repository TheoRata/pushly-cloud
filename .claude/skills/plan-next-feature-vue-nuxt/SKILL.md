---
name: plan-next-feature-vue-nuxt
description: Produces a comprehensive, options-driven implementation plan for a feature, refactor, migration, or infrastructure change in a Vue/Nuxt/Supabase project. Use BEFORE writing any code for non-trivial work. The skill mandates analysis of 2+ options before recommending one, surveys the codebase for current state, anchors the plan in project-specific conventions, and ends with the next worktree command. Trigger phrases include "plan this feature", "create an implementation plan", "draft a dev plan", "explore options for X", "design how to X", "what's the best way to X".
allowed-tools: [Read, Write, Edit, Glob, Grep, Bash]
---

# Plan Next Feature

You produce implementation plans that:
1. **Surface alternatives before committing** — the user explicitly values exploring options
2. **Anchor in actual project conventions** — read `project-anchors.md` and CLAUDE.md, don't fabricate
3. **Right-size the plan** — small refactors get small plans; multi-component initiatives get larger plans; aim for the smallest plan that captures every load-bearing decision
4. **Are executable by a separate session** — without needing the planning conversation's context

## Pipeline integration

```
[ superpowers:brainstorming ]   →   [ plan-next-feature-vue-nuxt ]   →   [ superpowers:using-git-worktrees ]
       (define WHAT)                       (define HOW — this skill)              (create workspace)
                                  (+ ui-ux-pro-max during planning if UI work + user opted in)
                                                                                         ↓
                                       [ superpowers:executing-plans  OR  subagent-driven-development ]
                                                  (+ systematic-debugging on failure)
                                                  (+ frontend-design during execution if UI work + user opted in)
                                                                                         ↓
                                       [ superpowers:verification-before-completion ]
                                                  (with perf assessment review if §4 was opted into)
                                                                                         ↓
                                       [ requesting-code-review  ⇄  receiving-code-review ]
                                                  (review loop — push back on weak suggestions)
                                                                                         ↓
                                       [ superpowers:finishing-a-development-branch ]
                                                  (tests-pass + merge/PR/keep/discard + cleanup)
```

**Before this skill:** if the requirement is fuzzy, invoke `superpowers:brainstorming` first. This skill assumes the WHAT is reasonably defined; it determines the HOW.

**After this skill (full closure):** the user runs the project's worktree-creation command (see `project-anchors.md`), then invokes `superpowers:executing-plans` (sequential) or `superpowers:subagent-driven-development` (parallel-friendly) inside the worktree. On failure during execution, invoke `superpowers:systematic-debugging` rather than guessing. After execution: `verification-before-completion` (with perf assessment review if §4 was opted into — informational only, does not block merge) → `requesting-code-review` ⇄ `receiving-code-review` (loop) → `superpowers:finishing-a-development-branch` (handles tests-pass check, merge/PR/keep/discard decision, and worktree cleanup as one structured gate).

## The Playbook

### Step 1 — Read the project's anchors

Before writing anything, read in this order:
1. `.claude/skills/plan-next-feature-vue-nuxt/project-anchors.md` — swappable project-specific facts
2. `.claude/skills/plan-next-feature-vue-nuxt/template.md` — the structural skeleton you will fill
3. The most recent 2–3 entries in the project's `dev_plans/` directory — to mirror naming, sizing, and shape conventions

If `project-anchors.md` is missing or contains only placeholders, ask the user one targeted question: "Project anchors file is empty — should I generate plan-relevant facts from CLAUDE.md, or pause for you to fill it in?"

### Step 2 — Classify the work

Decide which category the work falls into. This determines which template sections apply:

| Category | Applies to | Template sections to emphasize |
|---|---|---|
| `new-feature` | Greenfield feature with DB + API + UI | All sections |
| `refactor` | Code reorganization, no behavior change | Skip DB/API; emphasize options + impact analysis + phased steps |
| `migration` | Cross-cutting change (library upgrade, framework migration) | Skip per-domain sections; emphasize phased rollout + rollback |
| `infra-or-workflow` | Tooling, CI, dev process, deployment | Skip DB/API/UI; emphasize verification + rollback |
| `bugfix-large` | Bug spanning multiple components | Skip greenfield sections; emphasize root cause + regression test |

For trivial bugfixes (single-file, obvious cause), DO NOT use this skill — direct fix is faster.

### Step 3 — Confirm brainstorming has happened

If the requirement is fuzzy, recommend `superpowers:brainstorming` first and pause. Sample line: "Before I plan this, the requirement is broad enough that brainstorming first would catch unstated needs. Want to invoke `superpowers:brainstorming`, or proceed with my best read of the requirement?"

### Step 4 — Survey current state

Use Read/Grep/Glob to inventory affected areas. **Do NOT guess.** Specifically:
- Affected files (paths + line ranges)
- Affected database tables
- Affected API routes and schemas
- Affected composables and components
- Where similar patterns already exist in the codebase (cite specific files)

This survey populates the "Current State" section of the template. A plan written without surveying first is generic boilerplate.

### Step 4b — UI design hook (only if UI changes are in scope)

If Step 4 surfaced any user-facing UI changes (new pages, new components, modified layouts, new forms, design-system additions), present the design-skill options to the user and capture their choice. Skip this step entirely for server-only / infra / internal-refactor work.

> **This work involves UI changes. Want me to consult a design skill for additional intelligence? Pick one:**
>
> **(a) `ui-ux-pro-max` during PLANNING** — design intelligence catalog (styles, palettes, font pairings, charts, stack-specific recommendations). Best when the visual direction is NOT yet decided and you want options to inform design tokens.
> **(b) `frontend-design` during EXECUTION** — distinctive, production-grade interface output. Best when the visual direction IS set and you want strong execution quality on the built components.
> **(c) Both** — `ui-ux-pro-max` to inform the plan, `frontend-design` to inform the build.
> **(d) Neither** — skip; the developer-frontend agent will use standard component patterns from the project's existing UI library.

Record the user's choice in §5.4.1 ("UI Design Approach") of the plan so it propagates into execution. If `ui-ux-pro-max` was chosen for planning: invoke it now (before Step 5) and fold its output (palette suggestions, font pairings, layout patterns) into §5.4 of the plan. If `frontend-design` was chosen for execution: just record the choice — the execution session will invoke it when building components.

### Step 5 — Generate options (mandatory: 2+ for non-trivial work)

For any non-trivial work, generate **at least two viable approaches** before recommending one. For each option produce:
- Approach (1–2 sentences)
- Pros (3–5 specific points, ideally citing existing pattern reuse)
- Cons (3–5 specific points, including risks)
- Implementation complexity (Low/Medium/High with one-line justification)
- Reversibility (one-way / two-way door)

If you can only think of one viable approach, say so explicitly: "Only one viable approach because [specific constraint]. Here's why alternatives don't fit." Don't fabricate fake options to hit the "2+" rule.

**For deeper analysis on specific facets, invoke the matching specialist agent and incorporate their findings:**

| If the option involves… | Invoke this agent | What you ask for |
|---|---|---|
| Architecture / integration topology / vendor selection | `solution-architect` | Trade-off depth on the architectural facet of the option |
| Database schema, query plans, RLS policy correctness | `database-reviewer` | Schema soundness + index strategy + RLS coverage per option |
| Authentication, authorization, secrets, payment flows | `security-reviewer` | Threat surface per option, sensitive data handling |
| Build-vs-buy escalation | `technical-project-lead` | Strategic + financial + team-capability weighting |

You can invoke 2–3 of these in parallel during options generation. Synthesize their outputs into the option's pros/cons rather than copy-pasting.

### Step 6 — Recommend with named dissent

Pick the best option. Explain why in 2–3 sentences. Then **explicitly name the strongest argument AGAINST the recommendation.** A recommendation without dissent is advocacy, not engineering judgment.

### Step 7 — Pause for user decision

Present options + recommendation and ask: "Proceed with Option [X]? (Or reply with the option number you prefer, or push back on the analysis.)" **Do not fill the rest of the template before the user picks a direction** — that burns context on sections the user might reject.

### Step 8 — Fill the template

After the user picks a direction, fill out `template.md` for that direction. Skip sections per the work-category table from Step 2. Replace placeholders with concrete content. Mark sections `N/A — <reason>` only when genuinely irrelevant; never leave placeholders unresolved.

For the "Project-Specific Anchors" section near the end of the template, pull in the anchors from `project-anchors.md` that actually apply to this plan (don't dump all of them).

### Step 9 — Save the plan

Find the next plan number:
```bash
ls <dev_plans_dir> | grep -E '^[0-9]{4}_' | sort | tail -1
```
Increment by 1. Use the project's filename pattern (see `project-anchors.md`). Use a real calendar date and 24-hour time.

Write the file. Don't stage or commit it — that's the user's call (they may want to add it to a feature branch via worktree).

### Step 10 — Output next-step command + pipeline closure

End with the suggested next actions, naming the full closure (not just the next command):

```
✅ Plan saved: <path>

▶ Next action (isolation):
    <project's worktree-creation command — see project-anchors.md>
    cd <worktree dir>

▶ Then (execution):
    Invoke `superpowers:executing-plans` (sequential)
        OR `superpowers:subagent-driven-development` (parallel-friendly)
    On failure → `superpowers:systematic-debugging`

▶ Pipeline closure (after execution completes):
    1. `superpowers:verification-before-completion`
       — review perf assessment from §4 (if opted into) — informational, surfaces insights to the user but does NOT block merge
       — invoke specialist review agents per below
    2. `superpowers:requesting-code-review`  ⇄  `superpowers:receiving-code-review`
       — push back on weak suggestions; don't blindly accept
    3. Append discovered follow-ups to project backlog (path in project-anchors.md)
    4. `superpowers:finishing-a-development-branch`
       — handles tests-pass check, merge/PR/keep/discard decision, worktree cleanup

▶ Specialist agents likely invoked during execution:
    <list 2-4 agents based on the plan's contents>

▶ Design skills (if UI work + user opted in via §5.4.1 of plan):
    - ui-ux-pro-max — consulted during planning; outputs folded into §5.4
    - frontend-design — consulted by developer-frontend agent during execution
    (omit this section if §5.4.1 = "neither" or if no UI work)

▶ Specialist agents to invoke before merge:
    - code-reviewer (always)
    - database-reviewer (if migrations involved)
    - security-reviewer (if auth/payments/secrets/RLS involved)
    - technical-project-lead (launch-readiness for high-blast-radius PRs)

▶ Post-release (after merge):
    - technical-writer agent — i18n verification, CLAUDE.md amendments, doc updates
    - technical-project-lead agent — post-release learning capture into ai_docs/lessons/
```

## Quality Bar

Before declaring the plan done, verify:

- [ ] At least 2 options analyzed for non-trivial work, OR explicit "only one viable" justification
- [ ] Recommendation has named dissent
- [ ] Current State section based on real file reads, not assumptions
- [ ] Skipped sections marked `N/A — <reason>` rather than left blank
- [ ] Implementation steps ordered by dependency, NOT by user-visible feature priority
- [ ] Each step names the file(s) it touches
- [ ] Rollout AND rollback strategies named
- [ ] Project-specific anchors honored (call out the ones that apply, ignore the rest)
- [ ] Plan is sized appropriately — a refactor plan over 1000 lines is almost certainly bloated
- [ ] Specialist agents invoked where their depth was needed; their findings synthesized (not copy-pasted)
- [ ] If UI changes are in scope: design-skill consultation decision recorded in §5.4.1 of the plan (none / ui-ux-pro-max / frontend-design / both); if `ui-ux-pro-max` was chosen, its output is folded into §5.4

## Worktree workflow integration

Two ways to combine this skill with a worktree-based feature workflow:

**Default — plan inside worktree (recommended for most work):**
1. User invokes this skill (from main repo dir or a worktree dir, doesn't matter for plan creation)
2. Plan saved to `dev_plans/`
3. User runs project's worktree-creation command (see `project-anchors.md`) to create a feature branch + isolated workspace
4. The plan file IS already in the working tree — gets carried into the worktree (if created from main after plan was committed) OR is added to the feature branch (if plan was created uncommitted)
5. Implementation happens inside the worktree
6. Single PR contains the plan + the implementation = clean review unit

**Alternative — plan on main first, then worktree (for big multi-PR initiatives):**
1. User invokes this skill from the main repo dir
2. Plan saved + committed to main as a docs-only commit
3. User runs worktree-creation command (the worktree branches from main and inherits the plan)
4. Implementation happens across one or more PRs that all reference the plan

Pick the default unless the initiative spans 3+ PRs; then the alternative is cleaner.

**Anti-pattern — plan on a branch separate from implementation:** don't. Plan + implementation should travel together so PR review can verify "did the implementation match the plan?"

## Anti-patterns

- **Single-option "analysis"** — not analysis. The user values exploration; honor that.
- **Plans that don't read the codebase first** — generic plans full of placeholders. Always survey current state with real reads.
- **Plans that dump every template section regardless of relevance** — bloat hurts execution. Skip with `N/A` and a one-line reason.
- **Implementation steps in user-priority order, not dependency order** — surfaces interface problems too late. Always dependency-order.
- **Plans without a rollback strategy** — every shipped change must be revertable. Name how.
- **Plans that re-derive CLAUDE.md** — reference, don't restate.
- **Skipping the user-decision pause after Step 6** — burns context filling sections the user might reject.
- **Self-narrating in the plan** ("In this section we will discuss…") — write directly, not about writing.
- **Forced choreography** (mandatory A/B/C menus, exact emoji-prefixed messages, "say proceed to continue") — fights the orchestrator's natural flow. Just produce the artifact and ask one clear question at decision points.

## Full pipeline reference (visual)

The compact diagram at the top of this skill shows the linear flow at a glance. This expanded reference shows what happens inside each phase — which agents get invoked, which superpowers skills participate, and which outputs land where. Project-specific commands (worktree creation, dev-plan paths, lessons file) live in `project-anchors.md`; the diagram references them generically so the same pipeline applies in any project that swaps in its own anchors.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                   1. EXPLORATION PHASE  (optional)                       │
│                                                                          │
│   superpowers:brainstorming                                              │
│        — for fuzzy requirements: surface unstated needs first            │
│        — skip if requirement is already well-defined                     │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
                                       ↓
┌─────────────────────────────────────────────────────────────────────────┐
│                          2. PLANNING PHASE                               │
│                                                                          │
│   plan-next-feature-vue-nuxt   (this skill)                              │
│                                                                          │
│        During options analysis (invoke in parallel for depth):           │
│        ├──→ solution-architect agent                                     │
│        ├──→ database-reviewer agent                                      │
│        ├──→ security-reviewer agent                                      │
│        └──→ technical-project-lead agent (build-vs-buy escalation)       │
│                                                                          │
│        Performance assessment (OPTIONAL — opt-in only):                  │
│        ├── If user flagged perf as important OR work obviously hits      │
│        │   a hot path: capture REASONED before/after in §4 of plan       │
│        └── Otherwise mark §4 as N/A and skip                             │
│                                                                          │
│        UI design intelligence (OPTIONAL — only if UI changes in scope):  │
│        ├── User selects: ui-ux-pro-max / frontend-design / both / none   │
│        ├── If ui-ux-pro-max chosen: invoke NOW to inform design tokens,  │
│        │   palettes, font pairings, style direction → fold into §5.4     │
│        └── Choice recorded in §5.4.1 — propagates to execution phase     │
│                                                                          │
│        → user reviews + approves Option N                                │
│        → plan saved to <project's dev-plans dir> with project-defined    │
│          numbering convention                                            │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
                                       ↓
┌─────────────────────────────────────────────────────────────────────────┐
│                         3. ISOLATION PHASE                               │
│                                                                          │
│   superpowers:using-git-worktrees                                        │
│        → run the project's worktree-creation command                     │
│          (defined in project-anchors.md, e.g. a wrapper script           │
│          that creates ../<repo>-<slug>, branches feature/<slug>,         │
│          symlinks .env, runs install)                                    │
│        → cd into the worktree                                            │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
                                       ↓
┌─────────────────────────────────────────────────────────────────────────┐
│                  4. EXECUTION PHASE  (inside worktree)                   │
│                                                                          │
│   superpowers:executing-plans (sequential)                               │
│   OR superpowers:subagent-driven-development (parallel-friendly)         │
│                                                                          │
│        Per phase invokes:                                                │
│        ├──→ qa-test-case-writer agent (TDD: tests first)                 │
│        ├──→ developer-backend / -frontend / -fullstack agents            │
│        └──→ code-reviewer agent (after each chunk)                       │
│                                                                          │
│   Discipline overlays:                                                   │
│   ├── superpowers:test-driven-development                                │
│   ├── superpowers:systematic-debugging  ← invoke on failure, don't guess │
│   └── everything-claude-code:strategic-compact (between phases if full)  │
│                                                                          │
│   UI design quality (OPTIONAL — if §5.4.1 chose frontend-design):        │
│        ├── frontend-design skill consulted by developer-frontend agent   │
│        │   while building components / pages                             │
│        └── Aim: distinctive, production-grade visual quality             │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
                                       ↓
┌─────────────────────────────────────────────────────────────────────────┐
│                       5. VERIFICATION PHASE                              │
│                                                                          │
│   superpowers:verification-before-completion                             │
│        ├── PERF ASSESSMENT REVIEW (if §4 was opted into)                 │
│        │      — reasoned before/after refinement                         │
│        │      — informational only, does NOT block merge                 │
│        │      — surfaces insights to user in final summary               │
│        ├──→ database-reviewer agent (if migrations involved)             │
│        ├──→ security-reviewer agent (if auth/secrets/sensitive data)     │
│        ├──→ code-reviewer agent (final pass)                             │
│        └──→ technical-project-lead agent (launch-readiness gate          │
│              for high-blast-radius changes — payments, privileged        │
│              roles, data migrations, anything irreversible)              │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
                                       ↓
┌─────────────────────────────────────────────────────────────────────────┐
│                       6. REVIEW LOOP PHASE                               │
│                                                                          │
│   superpowers:requesting-code-review                                     │
│        ⇅                                                                 │
│   superpowers:receiving-code-review                                      │
│        — push back on weak suggestions, don't blindly accept             │
│        — loop until resolution                                           │
│                                                                          │
│   Backlog handoff:                                                       │
│        → append discovered follow-ups to project's backlog file          │
│          (path defined in project-anchors.md)                            │
│        → format: [date] [plan #] description — reason out of scope       │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
                                       ↓
┌─────────────────────────────────────────────────────────────────────────┐
│                          7. SHIP PHASE                                   │
│                                                                          │
│   superpowers:finishing-a-development-branch  ← single gate              │
│        ├── verifies all tests pass                                       │
│        ├── presents options: merge / PR / keep open / discard            │
│        ├── handles push → CI wait → PR creation → preview verified →     │
│        │   squash-merge → branch deletion                                │
│        └── runs the project's worktree cleanup command                   │
│                                                                          │
│   Replaces the manual git/CI sequence — one structured invocation        │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
                                       ↓
┌─────────────────────────────────────────────────────────────────────────┐
│                      8. POST-RELEASE PHASE                               │
│                                                                          │
│   technical-writer agent                                                 │
│        — verify i18n keys shipped in ALL supported locales               │
│        — CLAUDE.md amendments if new conventions emerged                 │
│        — Update RELEASE_NOTES.md if change is user-visible (UI, logic)   │
│        — Always update CHANGELOG.md with a concise summary of each change │
│        — IF perf assessment surfaced major insights: include in          │
│          PR description / release notes                                  │
│                                                                          │
│   technical-project-lead agent                                           │
│        — post-release learning capture                                   │
│        → appends to project's lessons file                               │
│        → did we hit the success metric named in §11 of the plan?         │
│        → estimation accuracy: were we off by 2× or more?                 │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

## Per-project portability

This skill is project-agnostic by design. To reuse in another project:
1. Copy the skill directory to the new project's `.claude/skills/`
2. **Replace `project-anchors.md`** with the new project's facts (stack, conventions, rituals, file locations)
3. Optionally rename the skill to match the new stack (`plan-next-feature-django`, `plan-next-feature-rails`, etc.)
4. `template.md` should NOT need editing — it's structural. If it does, that's a sign the structure didn't generalize and is worth refactoring.
5. `SKILL.md` may need one-line tweaks (the example trigger phrases) but the playbook is generic.
