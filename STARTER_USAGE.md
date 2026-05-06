# Using This Starter

> Step-by-step for turning this scaffold into your project.

## 0. Rename

1. Edit `package.json` → set `"name"` to your kebab-case slug (e.g. `acme-app`).
2. Rename the directory to match the slug.
3. The worktree scripts (`pnpm new-feature`, `pnpm cleanup-worktree`) read `name` from `package.json` automatically — no other edits needed.

## 1. Provision external services

Sign up + capture keys for whichever you'll use. Strip `.env.example` lines for services you'll skip.

| Service | Why | Where to get keys |
|---|---|---|
| Supabase | Postgres + Auth + Storage + RLS | https://supabase.com (project → Settings → API) |
| Stripe | Payments | https://dashboard.stripe.com (Developers → API keys) |
| Resend | Transactional email | https://resend.com (API keys) |
| Sentry | Error monitoring | https://sentry.io (project DSN) |
| PostHog | Product analytics + feature flags | https://posthog.com (project key) |
| Trigger.dev | Background jobs | https://trigger.dev (project ref + secret key) |
| OpenAI / Anthropic / Gemini | LLM calls via Vercel AI SDK | Provider dashboards |

```bash
cp .env.example .env
# Fill the keys you need; leave others blank.
```

## 2. Install + run

```bash
pnpm install        # runs `nuxt prepare` via postinstall
pnpm dev            # http://localhost:3030
```

## 3. Run the prep templates

The point of this starter is the structured prep that precedes coding. Open each file under `ai_docs/prep_templates/` in order and run the prompt against your favorite LLM (or Claude Code). Save each output into `ai_docs/prep/<NN>_<name>.md`.

| # | Template | What it produces |
|---|---|---|
| 01 | `01_generate_master_idea.md` | One-page distilled product idea |
| 02 | `02_generate_app_name.md` | Brand naming + domain checks |
| 03 | `03_generate_ui_theme.md` (+ `theme-template.html`) | Palette, typography, decision matrix, HTML preview |
| 04 | `04_chatgpt_logo_generation.md` | Logo prompt for image gen |
| 05 | `05_generate_app_pages_and_functionality.md` | Page-by-page feature spec |
| 06 | `06_generate_wireframe.md` | Wireframes |
| 07 | `07_generate_initial_data_models.md` | Schema sketch |
| 08 | `08_generate_system_design.md` | Architecture |
| 09 | `09_generate_build_order.md` | Phased roadmap |

After step 09 you have a roadmap. The first phase is usually "Phase 0: External accounts + scaffolding" — covered by what you already did in steps 0–2 above.

## 4. Wire up Claude Code

If you use Claude Code:

1. Read `ai_docs/dev_process/claude_code_team_handbook.md` end-to-end. It covers global settings, project settings, plugins, agents, commands, skills, and the planning-to-ship pipeline.
2. Open `.claude/skills/plan-next-feature-vue-nuxt/project-anchors.md` and fill in the `TODO:` lines with your project's specific facts (personas, schema conventions, traps you've already hit). Claude reads this file when planning every feature.
3. The `.claude/settings.json` plugin whitelist + `.claude/agents/` + `.claude/commands/` + `.claude/skills/` all carry over as-is.

## 5. Start building

Use the worktree + PR workflow documented in `CONTRIBUTING.md`:

```bash
pnpm new-feature <slug>           # creates ../<app>-<slug> worktree + feature/<slug> branch
cd ../<app>-<slug>
# develop, commit, push
gh pr create --fill --base main
pnpm ci:wait                       # block until CI is green
gh pr merge --squash --delete-branch
cd - && pnpm cleanup-worktree <slug>
```

## What this starter does NOT include (yet)

- **GitHub Actions workflows** (`.github/workflows/ci.yml`, `semgrep.yml`) — add when you set up the repo. The handbook references the expected jobs (`Lint & Type Check`, `Unit & Component Tests`, `Validate Migrations`, `Build`, `Semgrep Scan`).
- **Supabase migrations** — the `supabase/migrations/` directory is empty. The first migration should set up the `users` / `roles` tables and the `get_app_user_id()` / `get_user_role()` / `is_user_active()` helper functions referenced throughout `CLAUDE.md`.
- **Auth wiring** — `useAuth` / Supabase server plugin not yet wired. Phase 1 work.
- **Vercel project** — not provisioned. CI deploy/preview jobs are noted as commented-out in the handbook until set up.

These are intentionally left for the project author so the starter doesn't impose stale assumptions.

## Layout reference

```
.claude/                    # Claude Code config (agents, commands, skills, plugin whitelist)
.husky/                     # Git hooks (pre-commit, commit-msg, pre-push)
ai_docs/
  backlog/                  # Out-of-scope ideas (app_backlog.md)
  dev_plans/                # Implementation plans (XXXX_yyyyMMdd_hhmmss_name.md)
  dev_process/              # Handbook + flow diagram
  diagrams/                 # Mermaid / etc.
  lessons/                  # Post-incident lessons (lessons.md)
  n8n/                      # n8n workflow notes (if you use it)
  notes/                    # Free-form notes
  prep/                     # OUTPUTS of running prep_templates (you create these)
  prep_templates/           # The reusable prep generators
  refs/                     # External reference material
  scratch/                  # Throwaway
  tasks/                    # Current task tracking
app/
  assets/css/main.css       # Tailwind v4 + Nuxt UI entry
  app.config.ts             # Nuxt UI theme (color roles)
  app.vue                   # Root shell
  layouts/, pages/, components/, composables/, middleware/, plugins/, stores/, types/, utils/
i18n/locales/{en,de}/       # Locale files
project_inputs/             # Inputs that shape the project (PRD draft, dev_process, public assets)
public/                     # Static assets
scripts/                    # Worktree, CI-wait, validators
sentry.{client,server}.config.ts
server/
  api/v1/                   # Server routes
  middleware/, plugins/, schemas/, utils/ai/
shared/                     # Shared types/utils between client and server
supabase/migrations/        # SQL migrations + down/ rollbacks
tests/                      # vitest (unit + nuxt projects) + playwright e2e
trigger.dev/                # Trigger.dev jobs
```

## Quick reference

- **Coding rules:** `CLAUDE.md`
- **Workflow:** `CONTRIBUTING.md`
- **Claude Code setup:** `ai_docs/dev_process/claude_code_team_handbook.md`
- **Onboarding (alternate):** `project_inputs/dev_process/developer-onboarding.md`
- **Prep prompts:** `ai_docs/prep_templates/`
