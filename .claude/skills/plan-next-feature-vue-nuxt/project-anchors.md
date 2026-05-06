# Project-Specific Anchors — <App> (Vue / Nuxt 4 / Supabase)

> **This file is a template.** Fill it in with YOUR project's specific facts before relying on `plan-next-feature-vue-nuxt`. Lines marked `TODO:` need real content; everything else is a starting structure you can keep, edit, or delete.
>
> The `SKILL.md` and `template.md` in this skill folder are project-agnostic and should not need editing. THIS file is intentionally where project-specific knowledge lives — Claude reads it during planning to understand YOUR constraints, traps, conventions, and version pins.
>
> Keep this file focused on facts a PLAN AUTHOR needs to know. Conventions about HOW to write code belong in `CLAUDE.md`.

## What this skill needs to know about your project

The planning skill produces better plans when it has concrete facts about:
1. **Personas / roles** — who uses the app and what they're allowed to do.
2. **Schema conventions** — naming, FK shape, RLS function names, gotchas you've already hit.
3. **API patterns** — auth, error envelope, pagination, idempotency.
4. **Stack pins + traps** — versions you've locked, bugs you've worked around, things that bite if you forget.
5. **Conventions you've written but Claude wouldn't infer** — i18n file structure, toast centralization, store layout.
6. **Known unknowns** — areas the codebase doesn't address yet, where the first migration / first store / first widget will set the precedent.

## Personas / roles

TODO: list the roles and what they're allowed to do. Example:

- `administrator` — platform-wide, manages tenants and feature flags.
- `owner` — manages their own business profile, configurations, billing.
- `member` — operational user inside a tenant.
- `viewer` — read-only.
- `guest / lead` — unauthenticated or pre-conversion.

RLS rule of thumb: include the owning role AND `administrator` in `USING` clauses where the role owns the data. Write explicit policies; do NOT rely on service-role bypass.

## Schema conventions

TODO: confirm + extend with your project's specifics. Defaults from this starter:

- `public.users` is the application user table. `public.users.id` is an app UUID; `public.users.auth_user_id` references `auth.uid()`. Always join through `auth_user_id`.
- `public.users.access_role_id` references `public.roles.id`. Role checks join through this.
- Helper functions you should expect to exist (write them in your first auth migration): `get_app_user_id()`, `get_user_role()`, `is_user_active()`.
- Migration file naming: `XXXX_yyyyMMdd_hhmmss_description.sql` with rollback in `supabase/migrations/down/`.
- No ENUM columns — use CHECK constraints instead.
- Realtime subscriptions allowed from client; data fetching is server-side only.

## API patterns

TODO: nail these down before the first endpoint ships.

- **User-initiated endpoints** — authenticated-only. Use `requireOwnerOrRoles(...)` to verify roles, then trust Supabase RLS for row-level access.
- **App-level endpoints (webhooks, scheduled jobs)** — service-role JWT, bypasses RLS. Validate the caller via shared secret or platform signature.
- **Error envelope** — TODO: pick `{ error: { code, message, hint } }` or stick with Nuxt's `createError` defaults. Document once.
- **Pagination** — TODO: pick `cursor` vs `offset+limit`. Document once.
- **Idempotency** — TODO: required for billing endpoints, optional elsewhere.

## Stack pins + traps

TODO: as you hit traps, log them here so the next plan accounts for them. Examples (delete or replace):

- **Nuxt UI v4** — `U` prefix for components. Check https://ui.nuxt.com/llms.txt for current API; do NOT assume v3 patterns work.
- **Tailwind v4** — config-as-CSS via `@theme`; v3-style `tailwind.config.ts` does not work the same way.
- **Vitest 4** — split into `unit` (node env) and `nuxt` (happy-dom + Vue) projects to keep startup fast.
- **TypeScript 6** — strict mode globally; some Vue/Nuxt ecosystem packages may lag — pin or override transitives if needed.
- **`@nuxt/schema`** — pinned in `pnpm.overrides` to match `nuxt` version exactly. Do NOT let transitive Nuxt point releases drift.
- **Vue SFC `:global(.dark)` bug** — never use inside `<style scoped>`; use a separate unscoped `<style>` block. Already documented in CLAUDE.md.

## Conventions you've written

TODO: capture as patterns emerge. Suggestions to seed:

- i18n locale layout: TODO (single-file vs split-by-feature).
- Toast messages: TODO (centralize in `toast.json` per locale or co-locate per feature).
- Store layout: TODO (one Pinia store per feature vs per resource).
- Composable naming: scope subtree state with the feature verb (`useBookingFormState`, not `useBooking`) to avoid Nuxt auto-import collisions with orchestrator-side composables.

## Known unknowns

TODO: list features the codebase doesn't address yet. The first plan that touches each of these sets the precedent — call those out so the planner treats them with appropriate care.

- **No configurations/settings table yet** — when it lands, nail down the unique-index shape in the first migration (composite or single-column) and document the `ON CONFLICT` usage in CLAUDE.md immediately to avoid the `42P10` trap.
- **No payment flow yet** — when Stripe Connect lands, decide platform vs destination charges in plan #1.
- **No multi-tenant data partitioning yet** — when needed, decide tenant_id column on every table vs schema-per-tenant in the architecture review.

## Infrastructure status

TODO: track what's provisioned and what isn't. Affects which CI jobs are active.

- **Vercel** — TODO: provisioned? CI deploy/preview jobs in `ci.yml` should be uncommented once `VERCEL_TOKEN` / `VERCEL_ORG_ID` / `VERCEL_PROJECT_ID` are in repo secrets.
- **Supabase** — TODO: project created? Local + CI keys configured?
- **Stripe** — TODO: account + Connect provisioned?
- **Sentry / PostHog / Resend / Trigger.dev** — TODO: provisioned with keys in `.env`?

## Recurring traps already-hit by this codebase

> When something bites, log it here with one line. Future plans avoid it because Claude reads this file.

- (None yet — populate as you ship.)
