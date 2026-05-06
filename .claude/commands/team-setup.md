---
name: team-setup
description: Print the <app> team's developer onboarding handbook — one-line command for new developers joining the project. Shows the full content of project_inputs/dev_process/developer-onboarding.md.
---

# Task

Read and print the full contents of `project_inputs/dev_process/developer-onboarding.md` to the conversation so the
user (typically a new developer on their first day) can read it inline without leaving the terminal.

## Steps

1. Read `project_inputs/dev_process/developer-onboarding.md`.
2. Print its complete contents as your response — no summarization, no truncation.
3. After the handbook is printed, offer a short closing paragraph asking whether the user wants to:
   - walk through any specific section interactively,
   - have you help them replicate the recommended global `~/.claude/settings.json` config shown in §10.5,
     and the personal `.claude/settings.local.json` starter in §10.4,
   - create their first feature worktree together (`pnpm new-feature <name>`),
   - or just absorb the handbook on their own and come back with questions.

## Notes

- If the handbook file does not exist at the expected path, check git history (`git log -- project_inputs/dev_process/`)
  to see if it was renamed or moved, and print a helpful error pointing at the canonical location.
- Do not modify the handbook as part of this command. This is a read-only onboarding helper.
