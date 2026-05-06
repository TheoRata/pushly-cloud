---
description: Invoke the code-reviewer agent on the current unstaged changes (or a specified target)
---

# Review

Use the `code-reviewer` agent to perform a comprehensive review of the code changes since the last commit.

## Arguments (optional)

- No argument → review unstaged changes (`git diff`).
- A PR number (e.g. `/review 42`) → review that PR.
- A branch or commit range (e.g. `/review feature/foo` or `/review HEAD~3..HEAD`) → review that range.

## What the agent does

1. Establish scope by inspecting the diff.
2. Widen to callers / consumers / producers when a change alters a contract.
3. Run the project's lint, typecheck, and relevant test commands.
4. Apply its structured review: plan alignment, code quality, architecture, security red flags, silent failures, test quality, performance red flags.
5. Close with an explicit verdict — **Ship it** / **Request changes** / **Block**.

Focus on substance, not style — linters handle formatting.
