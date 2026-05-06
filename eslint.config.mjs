// @ts-check
import withNuxt from './.nuxt/eslint.config.mjs'
import prettierConfig from 'eslint-config-prettier'
import vueI18n from '@intlify/eslint-plugin-vue-i18n'

export default withNuxt(
  prettierConfig,
  ...vueI18n.configs['flat/recommended'],
  {
    ignores: [
      '.nuxt/',
      '.output/',
      'node_modules/',
      'dist/',
      '.vercel/',
      'coverage/',
      '.claude/',
      '.worktrees/',
      'project_inputs/',
      'ai_docs/refs/',
      'playwright-report/',
      'test-results/',
      'public/',
      'pnpm-lock.yaml',
    ],
  },
  {
    rules: {
      'max-len': [
        'warn',
        {
          code: 100,
          ignoreUrls: true,
          ignoreStrings: true,
          ignoreTemplateLiterals: true,
          ignoreRegExpLiterals: true,
          ignoreComments: true,
        },
      ],
      // Warn on raw text in Vue templates (catches missing i18n).
      '@intlify/vue-i18n/no-raw-text': 'warn',
      // Route application code through a proper logger instead of
      // console.log. Allow console.warn/error as a last-resort escape
      // hatch for init paths and third-party widgets the logger can't
      // reach.
      'no-console': ['error', { allow: ['warn', 'error'] }],
    },
    settings: {
      'vue-i18n': {
        localeDir: './i18n/locales/en/*.json',
        messageSyntaxVersion: '^10.0.0',
      },
    },
  },
)
