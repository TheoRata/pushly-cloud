/**
 * Conventional Commits + project-specific rules.
 *
 * Enforced by .husky/commit-msg → `pnpm exec commitlint --edit "$1"`.
 * Bypass (rare): `git commit --no-verify`.
 */
module.exports = {
  extends: ['@commitlint/config-conventional'],
  rules: {
    'type-enum': [
      2,
      'always',
      [
        'feat',
        'fix',
        'refactor',
        'docs',
        'test',
        'chore',
        'perf',
        'ci',
        'style',
        'build',
        'revert'
      ]
    ],
    'subject-max-length': [2, 'always', 72],
    'body-leading-blank': [2, 'always'],
    'footer-leading-blank': [2, 'always'],
    'no-claude-co-author': [2, 'always']
  },
  plugins: [
    {
      rules: {
        /**
         * Reject a Claude co-author footer. Project disables that
         * attribution globally; this belt-and-suspenders rule blocks
         * it if the global git config is missing on a contributor's
         * machine.
         *
         * The regex is anchored to line-start via the `m` flag + `^`
         * anchor so the literal phrase can still appear in commit-body
         * prose describing the rule itself. Only genuine footers
         * (lines starting with `Co-Authored-By: Claude`) fail.
         */
        'no-claude-co-author': ({ raw }) => [
          !/^Co-Authored-By:\s*Claude\b/im.test(raw || ''),
          'Commit message footer must not attribute Claude as co-author (project policy — see CLAUDE.md / CONTRIBUTING.md)'
        ]
      }
    }
  ]
}
