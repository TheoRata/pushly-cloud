# CLAUDE.md - Project Context for Claude Code

> Replace this paragraph with a 2–4 sentence summary of YOUR app: what it does, who uses it, what makes it different. Generated prep documents under `ai_docs/prep/` (produced by running the templates in `ai_docs/prep_templates/`) are the long-form source of truth — keep this file as the always-loaded distilled version.

## Standards

- Files: max 500 lines. Functions: max 50 lines. Classes: max 100 lines.
- Line length: max 100 characters (enforced by ESLint).
- PREFER use TailwindCSS classes rather than manual CSS.
- DO NOT hard code colors, use Tailwind's color system.
- Only add comments where the logic isn't self-evident.
- Browser testing available via agent-browser skill (`.claude/skills/agent-browser/`) to be used optionally.
- When working with Nuxt UI v4, check https://ui.nuxt.com/llms.txt for current component APIs.
- Please do not use direct Supabase calls in the client side code. Always make calls to the appropriate API through the middleware with proper Authorization: Bearer <token> header from the client side. The APIs and the backend will interact with the Supabase database.
- The app uses Supabase authentication. Convention: `public.users.auth_user_id` references `auth.uid()`, NOT `public.users.id`. The app-side `users.id` is a separate UUID. Role/permission queries must use `WHERE u.auth_user_id = auth.uid()`. Example role check: `SELECT 1 FROM public.users u JOIN public.roles r ON u.access_role_id = r.id WHERE u.auth_user_id = auth.uid() AND r.name IN ('administrator', '<other_role>')`. Apply the same convention when authoring new RLS policies — never use `u.id = auth.uid()`.
- When creating a new feature with multi language support, please ensure you add the appropriate reference in the nuxt.config.ts file.
- When implementing RLS policies pay special attention to matching the id of the user with `get_app_user_id()`, not with `auth.uid()`. Correct example RLS policy:
  ```sql
  CREATE POLICY "Users can update their own X"
    ON x_table FOR UPDATE
    TO authenticated
    USING (
      (owner_id = get_app_user_id()
       OR get_user_role() = 'administrator')
      AND is_user_active()
    );
  ```
- Supabase migration files from folder `supabase/migrations` need to follow the naming pattern `XXXX_yyyyMMdd_hhmmss_meaningful_change_name.sql` where `XXXX` is the next increment compared to the latest one in the folder. E.g. if the last one is 0004, the next is 0005. Ensure dates use valid calendar values (month 01-12, day 01-31).
- Every migration MUST have a corresponding rollback file in `supabase/migrations/down/` named `XXXX_yyyyMMdd_hhmmss_description_DOWN.sql`. This is enforced by `scripts/validate-migrations.sh` in CI. Rollback files must NEVER be placed in the main `supabase/migrations/` directory — only in the `down/` subdirectory.
- Any implementation plan you create needs to be saved as a file in ai_docs/dev_plans. Feature implementation plans from folder ai_docs/dev_plans need to follow the following naming pattern XXXX_yyyyMMdd_hhmmss_meaningful_change_name.md where XXXX is the next increment compared to the latest one in the folder. E.g. If the last one is 0004, then the next increment is 0005.
- For user-initiated endpoints the app uses an authenticated-only pattern that executes requireOwnerOrRoles to verify roles and also Supabase RLS. Maintain the same pattern for new features that leverage user-initiateve endpoints.
- For app-level auth or webhook the app uses service-only JWT to bypass RLS. Maintain the same pattern for app-level auth.
- Follow Test Driven Development (TDD): write tests first, watch them fail, write minimal code to pass.
- Frontend widgets should call server API routes with proper Bearer token auth instead of using composable queries Supabase directly from the client side.
- If a change reveals deeper issues, fix only what's necessary for correctness. Log follow-ups as TODOs rather than expanding the current task.
- For production-impacting changes, prefer feature flags or config gating.
- When blocked, ask exactly one targeted question with a recommended default.
- Store Trigger.dev implementations in the `trigger.dev/` folder.
- Apply appropriate Supabase RLS for security.
- No ENUM columns, instead use CHECK database constraints.
- Use context providers where it makes sense for proper design. See State Management details below.

## Technology Stack

**Frontend:** Vue 3.5 (latest) / Nuxt 4 (latest), Nuxt UI v4 (`U` prefix), Tailwind CSS v4, Nuxt Icon (Heroicons/Lucide), Nuxt Image, Zod + VeeValidate, TypeScript 6.0 latest (strict mode).

**Backend:** Nuxt Server Routes, Supabase (PostgreSQL + realtime + auth + storage), trigger.dev, Vercel for deployment, Pinia for state management, Vercel AI SDK 6 (latest).

**Dev/Quality:** Vitest 4.0 (latest) + Nuxt Test Utils 4 for Unit & Component Testing, Playwright for E2E Testing, @nuxt/eslint + Prettier for Code Quality, husky + lint-staged for pre-commit/pre-push hooks, Sentry, pnpm, Vercel Analytics, CI/CD with GitHub Actions + Vercel.

## Project Structure

```
app/
├── components/          # Vue components (by feature domain)
├── composables/         # useAuth, etc.
├── constants/           # App-level constants
├── layouts/             # default, auth
├── middleware/          # auth, role guards
├── pages/               # Route pages
├── plugins/             # Nuxt plugins (theme.client.ts)
├── stores/              # Pinia
├── types/               # TypeScript types
└── utils/               # Utility functions
server/
├── api/                 # Server API routes (v1/)
├── middleware/          # rate-limit, security-headers
├── schemas/             # Zod request/response schemas
└── utils/ai/            # AI prompt system
shared/                  # Shared types between client/server
supabase/migrations/     # Database migrations
trigger.dev/             # Trigger.dev background jobs
```

## Key Patterns & Conventions

### Naming
- Variables/functions: camelCase. Components: PascalCase. Constants: UPPER_SNAKE_CASE.
- Types/interfaces: PascalCase. CSS classes: kebab-case. DB columns: snake_case.
- Use Nuxt UI components with `U` prefix (e.g., `UButton`, `USlider`).

### State Management
- `ref()` / `reactive()` for local state.
- `createInjectionState` (from `@vueuse/core`) for subtree-scoped orchestrator state — preferred for state shared between an orchestrator component and its descendants. See section below.
- Composables with `useState()` for cross-page / global state (e.g. `useAuth`, feature flags, theme).
- Pinia stores (`app/stores/`) for complex cross-component state needing DevTools or persistence.
- **Prefer component decomposition over prop-sharing** when a single component has > 15 props — split first, then decide if sharing is still needed.

### Subtree-scoped orchestrator state (preferred pattern)

For state that is shared across a component subtree (orchestrator → descendants at any depth) but NOT global, the preferred pattern is `@vueuse/core`'s `createInjectionState`:

```ts
import { createInjectionState } from '@vueuse/core'

export const [provideFooState, useFooState] = createInjectionState(
  (initial?: Partial<FooState>) => {
    /* build reactive state, optionally seeded */
  },
  { injectionKey: 'foo-state' }, // keeps Vue DevTools readable
)

export function useFooStateOrDefault(): FooState {
  return useFooState() ?? createDefaultFooState()
}
```

The orchestrator calls `provideFooState()` once in setup; descendants call `useFooState()` (returns `undefined` outside a provider) or `useFooStateOrDefault()` (returns a fresh standalone reactive when mounted without a provider — useful for tests and standalone consumers).

**Preferred means: default to this, and seriously evaluate whether it fits before reaching for alternatives.** Consider these in order:

1. **Does the problem even need shared state?** If one component has > 15 props, the first question is "should this be smaller focused components?" — decomposition often removes the need for sharing.
2. **Is the state scoped to one subtree?** If yes → `createInjectionState`. If it's truly global (auth, feature flags, theme) → `useState()` or Pinia.
3. **Does the state need DevTools visibility or persistence across routes?** → Pinia (`app/stores/`).
4. **Is it local to one component?** → `ref()` / `reactive()`.

When naming new injection hooks, scope the verb to the subtree they belong to (`useBookingFormState`, `useChatState`) rather than generic names (`useBooking`, `useChat`) to avoid Nuxt auto-import name clashes with orchestrator-side composables.

### Database Interactions
- Use `useTypedSupabaseClient()` for typed queries.
- Prefer explicit column selection over `SELECT *`.
- Use realtime subscriptions for live updates where applicable.

### Event Naming
- camelCase for emit definitions, emit calls, AND event listeners.
- Example: `emit('deleteIteration')` → `@deleteIteration="handler"`.

### Dark Mode Styles
- Never use `:global(.dark)` inside `<style scoped>` — Vue's SFC compiler miscompiles it into a bare `.dark` selector that applies styles directly to `<html class="dark">`, causing visual bugs.
- Instead, put `.dark .child-selector` rules in a separate unscoped `<style>` block (see existing components for the pattern with the `<!-- Unscoped: avoids Vue SFC compiler bug -->` comment).

## Key Database Tables

> Fill in once your schema is in place — list canonical tables and the FK conventions Claude needs to know about.

## Common Tasks

> Fill in as patterns emerge — e.g., "add a new server route", "add a migration with rollback", "add an AI prompt template".

## Commands

```bash
pnpm dev                 # Start development server on :3030
pnpm build               # Build for production
pnpm generate            # Static site generation
pnpm preview             # Preview production build
pnpm lint                # Run ESLint
pnpm lint:fix            # Run ESLint with auto-fix
pnpm typecheck           # Run TypeScript checks (vue-tsc)
pnpm test                # Run vitest (watch mode)
pnpm test:run            # Run all tests once
pnpm test:related <file> # Run only tests whose import graph touches <file>
pnpm test:changed        # Run only tests affected by uncommitted changes
pnpm test:coverage       # Run with coverage (80% threshold enforced)
pnpm test:e2e            # Run Playwright E2E tests
pnpm ci:precheck         # Local mirror of CI fast jobs (lint + typecheck + tests)
pnpm ci:wait             # Wait for GH Actions on HEAD; dump failed logs on failure
pnpm new-feature <name>       # Create isolated worktree + feature branch (parallel work)
pnpm cleanup-worktree <name>  # Safely remove a worktree after PR merge
pnpm validate:migrations      # Validate Supabase migration naming + rollback files
pnpm validate:tests           # Validate test file organization
pnpm test:run tests/unit/health.test.ts  # Run a specific test file
```

## CI Workflow (single-commit direct-to-main push)

This section documents the **single-commit direct-to-main push flow** — intended for fast-path hotfixes, documentation-only changes, and other work where the full pre-push suite passes locally and no parallel work is in-flight. **For feature work, use the "Parallel Development Workflow" section below instead** — worktree + feature branch + PR is the default.

GitHub Actions (`.github/workflows/ci.yml` — once provisioned) runs migration validation, lint, typecheck, unit/component tests with coverage, E2E, and build.

**The workflow Claude should follow on every direct-to-main push:**

1. Commit your changes. Pre-commit runs `lint-staged` (ESLint --fix + `vitest related` on staged files). Pre-push runs `pnpm ci:precheck` (lint + typecheck + test:run), catching ~80% of CI failures before they reach GitHub.
2. `git push origin main` — pre-push will block the push if any check fails. Use `--no-verify` only when you explicitly want CI to evaluate a WIP.
3. **Immediately after a successful push, run `pnpm ci:wait`**. This blocks until GitHub Actions finishes, streams progress, and on failure dumps **only the failed step logs** (via `gh run view --log-failed`) into the terminal. Read those logs and fix whatever CI surfaced.
4. Never leave a red CI run unattended on main — once Vercel is wired, it may ship a broken build until green.

Typical command chain after making changes:
```bash
git add <files> && git commit -m "..." && git push origin main && pnpm ci:wait
```

If `pnpm ci:wait` returns non-zero, read the dumped failure output, fix the root cause, commit the fix, and run the same chain again. Repeat until CI is green.

## Parallel Development Workflow

**Default for any non-trivial feature work**: create an isolated git worktree with a feature branch, develop there, open a Pull Request, and merge once CI is green. This keeps `main` clean, enables true parallel development across multiple terminals, and scales seamlessly to additional developers.

**NEVER use `git checkout -b` or `git switch -c` in the main repo directory for feature work.** Always use `pnpm new-feature <name>` which creates both an isolated worktree directory AND a feature branch in one step. The main repo directory must stay on `main` at all times.

See `CONTRIBUTING.md` for the full step-by-step worktree + PR workflow, multi-developer coordination notes, and the rebase / merge / cleanup pattern.

## Notes for Claude
- NEVER create feature branches with `git checkout -b` or `git switch -c` in the main repo directory. Always use `pnpm new-feature <name>` to create an isolated worktree + branch. The main repo directory must remain on `main` at all times.
- Use Nuxt UI 4 components (not v3).
- Test changes with `pnpm typecheck` when modifying TypeScript.
- The project uses auto-imports for Vue/Nuxt APIs (no explicit imports needed).
- Create tests when implementing new components or modifying existing ones.
- Follow Test Driven Development (TDD): write tests first, watch them fail, write minimal code to pass.
- Frontend widgets should call server API routes with proper Bearer token auth instead of using composable queries Supabase directly from the client side.
- If a change reveals deeper issues, fix only what's necessary for correctness. Log follow-ups as TODOs rather than expanding the current task.
- For production-impacting changes, prefer feature flags or config gating.
- When blocked, ask exactly one targeted question with a recommended default.

## Engineering Best Practices

### Self-Improvement Loop
After any user correction or a discovered mistake:
- add a new entry to `ai_docs/lessons/lessons.md` capturing:
  - the failure mode, the detection signal, and a prevention rule.
- review `ai_docs/lessons/lessons.md` at session start and before major refactors.

### Bugfix Template (Use for Reports)
- Steps to reproduce:
- Expected vs actual:
- Root cause:
- Fix:
- Regression coverage:
- Verification performed:
- Risk/rollback notes:

### Definition of Done (DoD)
A task is done when:
- Behavior matches acceptance criteria.
- Tests/lint/typecheck/build (as relevant) pass or you have a documented reason they were not run.
- Risky changes have a rollback/flag strategy (when applicable).
- The code follows existing conventions and is readable.
- A short verification story exists: "what changed + how we know it works."

### Security and Privacy
- Never introduce secret material into code, logs, or chat output.
- Treat user input as untrusted: validate, sanitize, and constrain.
- Prefer least privilege (especially for DB access and server-side actions).

## Error Handling and Recovery Patterns

### 1. "Stop-the-Line" Rule
If anything unexpected happens (test failures, build errors, behavior regressions):
- stop adding features
- preserve evidence (error output, repro steps)
- return to diagnosis and re-plan

### 2. Triage Checklist (Use in Order)
- Reproduce reliably (test, script, or minimal steps).
- Localize the failure (which layer: UI, API, DB, network, build tooling).
- Reduce to a minimal failing case (smaller input, fewer steps).
- Fix root cause (not symptoms).
- Guard with regression coverage (test or invariant checks).
- Verify end-to-end for the original report.

### 3. Rollback Strategy (When Risk Is High)
Keep changes reversible:
- feature flag, config gating, or isolated commits.
- If unsure about production impact: ship behind a disabled-by-default flag.

## User Personas

> Replace with the personas your app serves (e.g., Administrator, Owner, Member, Guest). Keep the role names consistent with what you encode in the `roles` table.

## Testing

### Unit and Integration Tests
- Tests live in `tests/` (not co-located with source).
- Component tests: `tests/components/<ComponentName>.test.ts`.
- Composable/logic tests: `tests/unit/<name>.test.ts`.
- API route tests: `tests/api/unit/<name>.test.ts`.
- Test critical logic first.
- Split the code if needed to make it testable.

### Browser Testing
1. Navigate to the relevant page.
2. Wait for content to load completely.
3. Test primary user interactions.
4. Test secondary functionality (error states, edge cases).
5. Check the JS console for errors or warnings.
   - If you see errors, investigate and fix them immediately.
   - If you see warnings, document them and consider fixing if they affect user experience.
6. Document any bugs found and fix them immediately.
