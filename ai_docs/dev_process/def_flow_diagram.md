 The full pipeline (one feature, end-to-end — app-agnostic)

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
  │                                                                          |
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
  │        — README / CHANGELOG updates if user-visible                      │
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
  
  ★ Insight ─────────────────────────────────────
  - The diagram now describes the pattern, not the project. Where it used to say pnpm new-feature it now says "the project's worktree-creation command (defined in project-anchors.md)". This makes the flow itself reusable across projects — only the concrete commands change.
  - Phase 5 perf is now informational, not gating. The visual cue ("does NOT block merge", "surfaces insights to user in final summary") communicates the new behavior at a glance — no more accidental "STOP" interrupts on routine work.
  - The skill files (SKILL.md + template.md) are already project-agnostic. Only project-anchors.md carries the original project specifics — which is exactly the architecture you asked for. Swap that one file for any new project and the whole pipeline travels with you.
  ─────────────────────────────────────────────────