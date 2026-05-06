# Nuxt + Supabase + Claude Code Starter

> Opinionated scaffold for building AI-assisted SaaS apps with Nuxt 4, Supabase, Stripe, Resend, Trigger.dev, Sentry, and PostHog — wired up for parallel development with Claude Code (custom agents, slash commands, skills, and project-agnostic prep templates).

This is a **starter**, not a runnable product. Replace the placeholders, fill `.env`, run the prep templates under [ai_docs/prep_templates/](ai_docs/prep_templates/) to generate your project's PRD / architecture / roadmap, then start building.

## What's in the box

**App scaffold**
- Nuxt 4 + Vue 3.5 + Nuxt UI v4 + Tailwind v4
- Supabase (Postgres + Auth + Storage + RLS) wiring conventions
- Vercel AI SDK v6, Stripe, Resend, Trigger.dev jobs, Sentry, PostHog
- TypeScript 6 strict, Zod + VeeValidate
- Vitest 4 (split unit + nuxt projects) + Playwright E2E
- ESLint + Prettier + commitlint (with `no-claude-co-author` rule) + husky pre-commit/pre-push/commit-msg hooks
- i18n (en + de) skeleton

**Workflow tooling**
- [scripts/new-feature.sh](scripts/new-feature.sh) — create isolated git worktree + feature branch
- [scripts/cleanup-worktree.sh](scripts/cleanup-worktree.sh) — safely remove worktree after merge
- [scripts/ci-wait.sh](scripts/ci-wait.sh) — block on GH Actions, dump failed-step logs locally
- [scripts/pre-push-check.sh](scripts/pre-push-check.sh) — local mirror of CI fast jobs
- [scripts/validate-migrations.sh](scripts/validate-migrations.sh) — enforce Supabase migration naming + rollback files
- [scripts/validate-tests.sh](scripts/validate-tests.sh) — enforce test file organization

**Claude Code config**
- [.claude/agents/](.claude/agents/) — 15 specialist subagents (code-reviewer, security-reviewer, solution-architect, database-reviewer, devs by stack, QA, project-manager, technical-project-lead, etc.)
- [.claude/commands/](.claude/commands/) — 13 slash commands (`/commit`, `/review`, `/test`, `/write-plan`, `/execute-plan`, `/brainstorm`, `/create-prd`, `/issue`, `/primer`, `/proceed-autonomously`, `/custom-init`, `/ss-*`)
- [.claude/skills/](.claude/skills/) — 19 skills including `plan-next-feature-vue-nuxt` (the team's primary planning skill), `ui-ux-pro-max`, full superpowers fork
- [.claude/settings.json](.claude/settings.json) — plugin whitelist (superpowers, frontend-design, code-review, feature-dev, code-simplifier, commit-commands, claude-md-management, pr-review-toolkit, explanatory-output-style)

**Prep templates** ([ai_docs/prep_templates/](ai_docs/prep_templates/))
The "spend a few hours generating these before you write a single line of code" set:
- `01_generate_master_idea.md` — distill the product idea
- `02_generate_app_name.md` — name + brand exploration
- `03_generate_ui_theme.md` + `theme-template.html` — design tokens, palette, typography
- `04_chatgpt_logo_generation.md` — logo prompt
- `05_generate_app_pages_and_functionality.md` — page-by-page feature spec
- `06_generate_wireframe.md` — wireframes
- `07_generate_initial_data_models.md` — schema sketch
- `08_generate_system_design.md` — architecture
- (Build-order generator deliberately not ported yet — was project-flavored.)

Run them in order, feed each output into the next, end up with a filled `ai_docs/prep/` folder.

## Quick start

```bash
# 1. Rename the project
# Edit `package.json` "name" field — pick a kebab-case slug.
# Rename the directory to match.

# 2. Fill env
cp .env.example .env

# 3. Install
pnpm install                # runs `nuxt prepare` via postinstall

# 4. Start dev
pnpm dev                    # http://localhost:3030
```

See [STARTER_USAGE.md](STARTER_USAGE.md) for the full "what to do first" walkthrough.

## Documentation

- [CLAUDE.md](CLAUDE.md) — project conventions every Claude Code session enforces.
- [CONTRIBUTING.md](CONTRIBUTING.md) — human developer workflow (worktree + PR, multi-dev coordination).
- [ai_docs/dev_process/claude_code_team_handbook.md](ai_docs/dev_process/claude_code_team_handbook.md) — Claude Code setup + planning-to-ship pipeline.
- [ai_docs/prep_templates/](ai_docs/prep_templates/) — generators for filling out your project's PRD / architecture / roadmap.

## License

Pick one and update this section.
