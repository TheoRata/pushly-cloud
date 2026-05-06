# Pushly Cloud — Session Handoff

> Read this first. Then `CLAUDE.md`. Then start the prep templates.

## What this project is

**Pushly Cloud** = full rewrite of Pushly (currently at `~/Documents/Development/salesforce-deploy-kit/`) into a cloud-deployable + self-hostable SaaS.

**Why rewrite:** Current Pushly targets devs (requires Docker + sf CLI install). New target = Salesforce admins and consultants who won't tolerate terminal install. Needs to live at a URL, not localhost.

**Key constraint:** must also be self-hostable (clients with strict security can run own instance via docker-compose).

## Architecture decisions (already made)

| Topic | Decision | Reason |
|---|---|---|
| Stack | Nuxt 4 + Nuxt UI v4 + Tailwind v4 | From `nuxt-claude-starter` template |
| Backend | Nitro server routes (no Express) | Same code self-hosts as Docker or deploys to Vercel |
| Salesforce integration | **jsforce v3 (NO `sf` CLI)** | CLI can't run in serverless; jsforce calls SF HTTP APIs directly |
| Auth | OAuth 2.0 web flow (Salesforce Connected App) | User clicks "Connect org" → SF login popup → tokens stored encrypted |
| Database | Supabase (Postgres + Auth + RLS) | Cloud version uses Supabase Cloud; self-host uses Supabase OSS via Docker |
| Long-running deploys | Trigger.dev v4 background jobs | Deploys run minutes; can't block Vercel function (60s limit). Trigger.dev OSS for self-host |
| Progress streaming | Server-Sent Events (SSE) | Works on Vercel Edge + self-host. Trigger.dev writes progress to DB; Nitro streams SSE from DB LISTEN/NOTIFY |
| Multi-tenancy | Postgres RLS, encrypted refresh tokens per user | Each user's SF tokens scoped by `auth.uid()` |

## What's done

- ✅ **jsforce spike validated** at `~/Documents/Development/pushly-cloud-spike/`. All 7 tests passed:
  - Auth via existing sf CLI tokens
  - 191 metadata types described
  - 194 custom objects listed
  - Profile retrieve (3KB zip)
  - Validate-only deploy
  - **Daily API consumed: 3 / 15000** — confirms Metadata API does NOT count against the 15K daily limit
- ✅ **Starter copied** to `~/Documents/Development/pushly-cloud/` (this repo). `.git`, `node_modules`, lockfiles removed.
- ✅ Decision log: project name = `pushly-cloud`, location = `~/Documents/Development/pushly-cloud/`, prep templates run first.

## What's next (resume here)

**Phase 1 in progress: run the 9 prep templates interactively.**

User wants the strict interactive coaching flow (Step 0 → Step N per template, not draft-everything-and-review).

Templates live in `ai_docs/prep_templates/`. Outputs go to `ai_docs/prep/` (already created). Run order:

| # | Template | Output |
|---|---|---|
| 01 | `01_generate_master_idea.md` | `prep/01_master_idea.md` |
| 02 | `02_generate_app_name.md` | Skip — already named `pushly-cloud` |
| 03 | `03_generate_ui_theme.md` (+ `theme-template.html`) | `prep/03_ui_theme.md` + HTML preview |
| 04 | `04_chatgpt_logo_generation.md` | `prep/04_logo_prompt.md` |
| 05 | `05_generate_app_pages_and_functionality.md` | `prep/05_pages_and_features.md` |
| 06 | `06_generate_wireframe.md` | `prep/06_wireframes.md` |
| 07 | `07_generate_initial_data_models.md` | `prep/07_data_models.md` |
| 08 | `08_generate_system_design.md` | `prep/08_system_design.md` |
| 09 | `09_generate_build_order.md` | `prep/09_build_order.md` |

Pre-fill from this handoff where possible, but follow each template's interactive Step rhythm. User pushes back / edits as you go.

## After prep, the build phases

(From the prior session's todo list. Save these into `ai_docs/dev_plans/` when we get there.)

1. ✅ Phase 0: jsforce spike (DONE)
2. ⏳ **Phase 1: Run prep templates** (in progress, this is what to start)
3. Phase 2: Salesforce OAuth Connected App + sign-in flow
4. Phase 3: Org connection management (encrypted refresh tokens)
5. Phase 4: Metadata retrieve + listing (Vue → Nuxt + jsforce)
6. Phase 5: Deploy with Trigger.dev background jobs + SSE
7. Phase 6: Compare flow
8. Phase 7: History + rollback (local JSON → Postgres)
9. Phase 8: Self-host docker-compose.yml
10. Phase 9: Stripe billing + beta launch

## Critical context (don't lose)

### API limits — answered

User's earlier worry: "will SaaS hit Salesforce API limits?"

**Answer:** No. Empirically confirmed by spike. Pushly's core operations (retrieve, deploy, list metadata, describe) go through **Metadata API**, which has **separate limits** from the daily 15K-100K REST/SOAP API request limit. The full spike (describe + list 194 objects + retrieve + validate deploy) consumed **3 of 15000** daily REST calls.

Practical concerns:
- Concurrent Metadata API calls per org (~10 simultaneous) — matters for many users on same org
- Retrieve size cap (10K files / 39MB zipped) — matters for huge orgs
- Smart polling: poll deploy status every 5–10s, not every 1s
- Multi-user coordination: queue concurrent ops on same org server-side

### Why current Pushly can't go to Vercel as-is

- Spawns `sf` CLI subprocess — not available in Vercel runtime
- Deploys run minutes — Vercel function timeout 60s/300s
- Writes to local filesystem (`data/history/`, `workspaces/`, `.deploy.lock`) — Vercel ephemeral
- WebSocket via `ws` package — Vercel limited WS support
- Per-user `~/.sfdx/` auth state — no persistent home dir in serverless

All five problems disappear with: jsforce + DB + Trigger.dev + SSE + OAuth tokens in DB.

### What `nuxt-claude-starter` brings (and was a partial fit until architecture pivoted)

Starter ships pre-wired with: Supabase, Stripe, Resend, Trigger.dev, Sentry, PostHog, Vercel AI SDK, i18n.

In old "local-only" architecture these were all dead weight (~70% strip). In **new cloud-native architecture they're all essential** — the starter is now an excellent fit. Don't strip anything until we hit Phase 4+.

Also includes `.claude/agents/` (16 specialists), `.claude/skills/` (19 skills incl. `plan-next-feature-vue-nuxt`), `.claude/commands/` (13 commands incl. `/write-plan`, `/execute-plan`).

### Self-host story

Same code, env-var-switched. `docker-compose.yml` will bundle:
- Nuxt app (Nitro `node-server` preset)
- Postgres (Supabase OSS image)
- Redis (for Trigger.dev)
- Trigger.dev v4 (self-hostable)
- (Optional) SMTP relay for email

Self-hosters create their own Salesforce Connected App, set Client ID/Secret as env vars.

## Files / locations cheat sheet

| What | Where |
|---|---|
| New repo (this dir) | `~/Documents/Development/pushly-cloud/` |
| Old Pushly (reference for porting logic) | `~/Documents/Development/salesforce-deploy-kit/` |
| jsforce spike (validated) | `~/Documents/Development/pushly-cloud-spike/` |
| Prep templates | `ai_docs/prep_templates/` |
| Prep outputs (write here) | `ai_docs/prep/` |
| Dev plans (write here later) | `ai_docs/dev_plans/` |
| Project conventions | `CLAUDE.md` (read this) |
| Starter usage walkthrough | `STARTER_USAGE.md` |

## Old Pushly: what to port vs leave behind

Keep referencing as we build:

| Port (logic still good) | Replace |
|---|---|
| `server/utils/error-translator.js` (8 SF errors → plain English) | All `sf-cli.js` (replaced by jsforce) |
| `server/services/compare.js` diff logic | History (local JSON → Postgres) |
| `server/services/operations.js` Map pattern | WebSocket layer (replaced by SSE + DB pub/sub) |
| Glass design system (`client/src/components/glass/`) — 13 components | Workspace mgmt (replaced by SF API zip in/out) |
| Wizard flows (retrieve, deploy, compare) — UX is good | Lock files (replaced by Postgres locks) |

## Open questions for next session

- Confirm: Stripe billing required for MVP, or post-launch?
- Confirm: i18n languages — keep starter's EN+DE, add RO (your locale)?
- Confirm: AI features (explain errors, summarize diffs) — MVP scope or backlog?
- Salesforce Connected App: created yet? If not, needs setup before Phase 2.

## How to start the new session

```bash
cd ~/Documents/Development/pushly-cloud
# Open Claude Code here. First message:
```

> "I'm continuing the Pushly Cloud rewrite. Read HANDOFF.md and CLAUDE.md. Then start the interactive prep template flow at `ai_docs/prep_templates/01_generate_master_idea.md`. Skip template 02 (already named pushly-cloud)."
