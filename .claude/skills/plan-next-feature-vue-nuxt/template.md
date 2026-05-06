# Implementation Plan: <Title>

> Replace `<placeholders>` with concrete content. Skip sections marked `N/A — <reason>` for work categories that don't need them. Aim for the smallest plan that captures every load-bearing decision.

## 1. Goal

**Title:** <Brief, descriptive>
**Goal:** <One paragraph: what you want to achieve and why it matters>
**Work category:** <new-feature | refactor | migration | infra-or-workflow | bugfix-large>
**Estimated scope:** <S / M / L / XL — XS work shouldn't use this template>

---

## 2. Strategic Analysis & Options

> Mandatory: at least 2 options for non-trivial work. If only one viable approach, state explicitly why alternatives don't fit.

### Problem context
<Why this decision matters; what makes it worth considering alternatives.>

### Option 1: <Name>

**Approach:** <1–2 sentences>

**Pros:**
- <Specific benefit, ideally citing existing pattern reuse with file path>
- <...>

**Cons:**
- <Specific limitation>
- <...>

**Implementation complexity:** <Low/Medium/High> — <one-line justification>
**Reversibility:** <Two-way door | One-way door — what makes it irreversible>
**Specialist input:** <Which agent(s) consulted, if any, and their key finding>

### Option 2: <Name>

**Approach:** <1–2 sentences>

**Pros:**
- <...>

**Cons:**
- <...>

**Implementation complexity:** <Low/Medium/High> — <justification>
**Reversibility:** <Two-way / One-way>
**Specialist input:** <if any>

### Option 3: <Name> (if applicable)

(same shape — only if a third option is genuinely viable; do not fabricate)

### Recommendation

**Recommended: Option <N> — <Name>**

**Why:** <2–3 sentences. Reference existing pattern fit, team capability, reversibility, and any specialist findings that swung the decision.>

**Strongest argument against this recommendation:** <Honest dissent — the strongest case for the runner-up option, or the strongest objection to the recommended option. If you can't think of one, you haven't analyzed deeply enough.>

### Decision request

> **Reviewing user:** confirm Option <N>, request a different option, or push back on the analysis. The plan author will pause here before filling out the rest of the template.

---

## 3. Current State

> Based on actual file reads, not assumptions. Run Read/Grep/Glob first.

### Affected areas

| Layer | Current state | Impact |
|---|---|---|
| Database tables | <which tables, current schema; cite migration files> | <what changes> |
| API routes | <existing routes in scope, with paths> | <new/modified> |
| Schemas / contracts | <existing schemas in scope> | <new/modified> |
| Composables / state | <existing in scope, file paths> | <new/modified> |
| Components | <existing in scope, file paths> | <new/modified> |
| Pages / routes | <existing in scope> | <new/modified> |
| Tests | <existing coverage in scope> | <coverage delta> |
| Documentation | <user-facing or internal docs in scope> | <updates needed> |
| External integrations | <any third-party APIs touched> | <changes needed> |

### Existing patterns to follow / extend

<Cite specific files where similar patterns already exist. Reuse over invention. Per the project's anti-speculation discipline: extend existing patterns unless they're demonstrably inadequate.>

### Out of scope (explicitly)

<List things this plan deliberately does NOT change, to prevent scope creep during execution. The existence of this list saves arguments later.>

---

## 4. Requirements

### Functional requirements
- <User can ...>
- <System will ...>
- <When X happens, Y ...>

### Non-functional requirements
- **Performance:** see "Performance assessment (optional)" below — fill in only if the user flagged perf as important, or if the work obviously touches a hot path
- **Security & authorization:** <which roles can do what, where it's enforced>
- **Accessibility:** <WCAG level if user-facing>
- **Responsive design:** <breakpoints supported if applicable>
- **i18n / localization:** <languages if applicable>
- **Theme support:** <light/dark if applicable>
- **Observability:** <what should be measurable in production>

### Performance assessment (optional)

> **Opt-in:** Fill in this section ONLY if the user has flagged performance as important for this feature, OR if the work obviously touches a known hot path (high-traffic page, frequent API endpoint, large query, bundle composition). Otherwise mark `N/A — performance not flagged as a concern for this work` and skip.
>
> **Reasoned, not measured:** Capture a before/after assessment based on code analysis — no need to run actual benchmarks. Describe what the change does to performance based on what you can reason about (query plans, added round-trips, bundle implications, render cost). Real measurements are only worth proposing if the reasoning surfaces a `major` severity item that genuinely needs verification.

| Aspect | Before (current, reasoned) | After (predicted change) | Severity |
|---|---|---|---|
| <e.g. /api/v1/X latency> | <reasoned: "p95 ~150ms based on 2 sequential queries + serialization"> | <predicted: "+1 query, ~30ms added, p95 ~180ms"> | <none / minor / moderate / major> |
| <e.g. bundle delta> | <current: "page chunk ~80KB gzipped"> | <predicted: "+~5KB for new component"> | <none / minor / moderate / major> |
| <e.g. EXPLAIN cost on new query> | <reasoned: "indexed lookup, ~10 cost"> | <predicted: "JOIN with non-indexed FK, ~500 cost — propose adding index"> | <none / minor / moderate / major> |
| <e.g. Lighthouse perf on /page> | <current: "score ~92, no major Web Vitals issues"> | <predicted: "score 88-90 due to added image, mitigatable with lazy loading"> | <none / minor / moderate / major> |

This is a **reasoning exercise, not a measurement exercise.** If the assessment surfaces a `major` severity item, propose verification as a separate task in §10 (Risks & Open Questions) — don't bundle measurement work into the plan unless the user explicitly asks for it.

### Constraints
- <Existing system X must not change>
- <Performance must not degrade beyond Y>
- <Compliance / regulatory>

---

## 5. Technical Design

> Skip subsections that don't apply. Mark each skipped subsection `N/A — <reason>`.

### 5.1 Database changes

<SQL for migrations + rollback. Reference project-specific naming conventions in section 12.>

```sql
-- Migration: <use project's naming convention>
...
```

```sql
-- Rollback: <use project's rollback convention>
...
```

**RLS policy changes:** <list new/modified policies; verify role coverage including any superset roles>

### 5.2 API / Backend changes

| Method | Path | Auth | Request shape | Response shape | Notes |
|---|---|---|---|---|---|
| <GET> | <path> | <role group> | <link to schema> | <link to schema> | <e.g. paginated> |

### 5.3 Schemas / contracts

<Zod / OpenAPI / protobuf / GraphQL / TypeScript type changes. Show the new schema content; for modifications, show the diff.>

### 5.4 Frontend changes

| Layer | New / Modified | Path | Responsibility |
|---|---|---|---|
| Composable | <new/mod> | <path> | <one-line description> |
| Component | <new/mod> | <path> | <one-line description> |
| Page | <new/mod> | <path> | <one-line description> |

#### 5.4.1 UI Design Approach (only if UI changes in scope)

> Skip with `N/A — no UI changes in scope` if this work is server-only / infra / internal refactor.

**User-selected design support:** <none | ui-ux-pro-max during planning | frontend-design during execution | both>

| Decision | Value |
|---|---|
| Visual direction | <e.g. "matches existing X feature" / "new direction — see palette below" / "no visual direction needed (admin tool)"> |
| Design tokens (color / typography / spacing) | <if `ui-ux-pro-max` was consulted: paste the chosen palette name, font pairing, spacing scale; otherwise: "use existing tokens from <project's UI library>"> |
| Layout pattern | <e.g. "two-column form / split detail view / wizard / dashboard cards"> |
| Component library use | <which existing UI components from the project's library will be reused; what's net-new> |
| Accessibility commitments | <WCAG level, keyboard nav, screen-reader behavior — only if user-facing> |
| Responsive behavior | <breakpoints, mobile-first vs desktop-first, key layout shifts> |

**ui-ux-pro-max output (if consulted during planning):**
<paste the relevant palette / font pairing / chart type / stack-specific recommendation captured during Step 4b of the plan-next-feature-vue-nuxt skill — keep only the parts that apply to this feature, not the full catalog>

**frontend-design execution note (if chosen for execution):**
The `developer-frontend` agent will invoke `frontend-design` while building components in §9 (Implementation Steps). Aim: distinctive, production-grade visual quality — not generic component slop. Reviewer should verify this in the visual review of the Vercel preview deploy.

### 5.5 Background jobs / queues / workers

<Cron, queue handlers, webhook receivers, scheduled tasks. Skip if N/A.>

### 5.6 Configuration

<Env vars, feature flags, config-table entries. Per the project's flag-gating preference, prefer flags over hard-coded behavior for production-impacting changes.>

### 5.7 i18n / user-facing strings

<List the strings being added (with locale-file destinations) and whether they need translation in additional languages. Toast strings go in the toast file per project convention.>

---

## 6. Second-Order Consequences

### 6.1 Impact check

- [ ] **Breaking changes** — does this modify external contracts (API shapes, DB columns, types, events) used by other features?
- [ ] **Query performance** — do new/changed queries need indexes? Will they slow existing pages?
- [ ] **Authorization & RLS** — could this bypass or weaken existing access controls?
- [ ] **Data integrity** — risk of data loss or corruption during migration?
- [ ] **Bundle size / cold-start** — does this materially increase client bundle or function cold-start time?
- [ ] **Realtime / async** — does this affect existing subscriptions or queue throughput?
- [ ] **i18n** — are user-facing strings localizable in all supported languages?
- [ ] **Webhook contracts** — does this change payloads sent to/from external services?
- [ ] **Test suite duration** — does this materially slow `pnpm test:run` (or equivalent)?
- [ ] **CI green-rate** — does this introduce a flaky-test risk?

### 6.2 Identified risks

> Only list items that actually apply. Remove the rest.

**🔴 RED — Requires user decision before proceeding:**
- <e.g. "Migration drops column X — existing data will be lost">

**🟡 YELLOW — Worth discussing:**
- <e.g. "New composable duplicates logic from existing X — refactor opportunity">

**🟢 GREEN — Addressed in implementation:**
- <e.g. "Added index on new column to prevent slow queries">

### 6.3 Mitigations

| Risk | Mitigation |
|---|---|
| <description> | <how it's handled — rollback SQL, feature flag, fallback logic, etc.> |

---

## 7. Test Strategy

### 7.1 Coverage targets
- Unit tests: <coverage target, framework>
- Integration tests: <what gets covered>
- Component tests: <if applicable>
- E2E tests: <which user flows>

### 7.2 New / modified test files
- `<path/to/test.spec.ts>` — <what it covers>
- <...>

### 7.3 Test placement decisions
<For projects with split test projects (e.g. unit vs nuxt-env), name which project each test belongs in and why. See project anchors.>

### 7.4 Manual verification
1. <Steps the user / reviewer should run>
2. <...>

### 7.5 Performance assessment review (only if §4 was opted into)

> Skip with `N/A — §4 was not opted into for this feature` if performance assessment was not requested.

When §4 was opted into:
- [ ] Re-read §4's "Before" reasoning against the actual implementation — were the predictions accurate?
- [ ] Refine the "After" cells based on what was actually built (still reasoned, not measured)
- [ ] For each row: confirm severity rating (none / minor / moderate / major) is still accurate
- [ ] Any `major` severity items: surface in the PR description AND in the final summary handed back to the user — so they can decide whether to optimize, accept, defer, or schedule a measurement task
- [ ] Note any unexpected perf wins worth advertising in the PR description

This step is **informational, not blocking.** Performance insights are surfaced for the user to act on (or not) at their discretion. The merge is not gated on perf — only on tests, security, and the other verification checks.

---

## 8. Rollout & Rollback

### 8.1 Rollout strategy
- **Mechanism:** <feature flag | percentage rollout | dark launch | direct deploy>
- **Gate criteria:** <what must be true before turning on>
- **Bake period:** <how long to observe before declaring success>
- **Audience:** <who sees this first — internal users, % of traffic, all users>

### 8.2 Rollback strategy
- **Mechanism:** <flag flip | revert PR + redeploy | data backfill reversal>
- **Trigger criteria:** <metrics or symptoms that trigger rollback>
- **Recovery time:** <expected MTTR>
- **Tested:** <yes/no — has the rollback been rehearsed?>

### 8.3 Observability
- **What to watch:** <metrics, logs, alerts, error rates>
- **Where:** <dashboard / log search / Sentry>
- **Success metric:** <named, measurable signal that this worked in production>

---

## 9. Implementation Steps

> Phased, dependency-ordered. Each step names files + verification command. Order by dependency (types/contracts first → core logic → integration → UI), NOT by user-visible feature priority.

### Phase 1 — <Phase name (e.g. Foundation: types & schemas)>

**Goal:** <What this phase produces>

#### Step 1.1: <Action>
- **Files:** `<paths>`
- **What changes:** <brief>
- **Verify:** `<command — typecheck, test, lint>`
- **Specialist agent:** <which agent (if any) should review this step's output>

#### Step 1.2: <Action>
- <...>

**Checkpoint 1:** <Pause for user review? Or auto-continue? Suggested: pause when a one-way-door action is next.>

### Phase 2 — <Phase name>

(same shape)

### Phase 3 — <Phase name>

(same shape)

### Final — Verification & PR

- **Files touched:** <summary list>
- **Test suite:** <run command, expected result>
- **CI:** <run command>
- **Pre-PR review:** <which agents to invoke — code-reviewer, security-reviewer, database-reviewer, technical-project-lead for launch readiness>
- **PR creation:** <command>

---

## 10. Risks & Open Questions

### Open questions for the user
- <Question 1 — with recommended default>
- <Question 2 — with recommended default>

### Risks accepted as-is
- <Risk + reason for accepting it without mitigation>

### Follow-ups discovered during planning (NOT in scope)

> **Backlog handoff (mandatory):** As you write the plan, append every out-of-scope follow-up idea to the project's backlog file (path in `project-anchors.md`). Format: `- [<YYYY-MM-DD>] [plan #XXXX] <one-line description> — <reason out of scope>`. List the appended items below so reviewers can see what was deferred and why.

- <Item — appended to backlog>
- <...>

> **Mid-execution follow-ups:** If the implementing session discovers additional follow-ups during execution, append them to the same backlog file with the same format. Do NOT expand the current plan's scope to absorb them — log and defer.

---

## 11. Success Criteria

How we know this plan delivered:

- [ ] <Specific, measurable outcome 1>
- [ ] <Specific, measurable outcome 2>
- [ ] <Production metric N at value M after T days>

---

## 12. Project-Specific Anchors

> **For this plan, lift the relevant subset of facts from `.claude/skills/plan-next-feature-vue-nuxt/project-anchors.md` and place them here.** Don't dump the entire file — only the anchors that apply to THIS plan's work category and scope. Replace this entire section when reusing the template in a different project.

<Pull in the anchors that apply to THIS plan: which conventions matter for the work in scope. Examples: migration naming, RLS role parity, i18n file registration, useApi() path conventions, vitest project placement, etc.>

---

## 13. References

- **Related plans:** `<dev_plans/XXXX_*.md>` — <one-line relationship>
- **Related ADRs / decisions:** <if applicable>
- **CLAUDE.md sections:** <bullet list of relevant section names>
- **External docs:** <upstream library docs, API references>
- **Backlog items spawned:** <appended to project's backlog file>

---

## Sign-off

- [ ] User approved Option <N> on <YYYY-MM-DD>
- [ ] Plan saved as `<dev_plans dir>/XXXX_<date>_<name>.md`
- [ ] Worktree created (or planned to be) — branch name: `<feature/slug>`
- [ ] Ready for `superpowers:executing-plans` (sequential) or `superpowers:subagent-driven-development` (parallel)
- [ ] Specialist agents to invoke during execution: <list>
