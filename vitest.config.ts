import { fileURLToPath, URL } from 'node:url'
import { defineConfig } from 'vitest/config'
import { defineVitestProject } from '@nuxt/test-utils/config'

// Nuxt-style path aliases manually re-declared so the plain-Node 'unit'
// project can resolve `~~/...`, `~/...`, `@/...`, `@@/...` imports
// without pulling in the Nuxt Vite plugin (which would defeat the whole
// point of running without the Nuxt environment).
const projectRoot = fileURLToPath(new URL('.', import.meta.url))
const appDir = fileURLToPath(new URL('./app', import.meta.url))
const nodeProjectAliases = {
  '~~': projectRoot,
  '@@': projectRoot,
  '~': appDir,
  '@': appDir,
}

export default defineConfig({
  test: {
    // Threads pool: shares module graph between workers (much lower RAM
    // per worker) and avoids duplicating the Nuxt test environment
    // across N processes. Cap maxWorkers at 6 to leave CPU headroom.
    pool: 'threads',
    maxWorkers: 6,

    coverage: {
      provider: 'v8',
      reporter: ['text', 'html', 'lcov'],
      // Scope coverage to pure-TS surface where unit tests are cheap
      // and deterministic. Vue components, pages, layouts, and route
      // handlers are covered via component/E2E tests.
      include: [
        'app/composables/**/*.ts',
        'app/utils/**/*.ts',
        'app/stores/**/*.ts',
        'app/constants/**/*.ts',
        'server/utils/**/*.ts',
        'server/schemas/**/*.ts',
        'shared/**/*.ts',
      ],
      exclude: [
        '**/*.test.ts',
        '**/*.d.ts',
        '**/types/**',
        '**/*.config.ts',
        '**/.gitkeep',
      ],
      thresholds: {
        lines: 80,
        functions: 80,
        branches: 80,
        statements: 80,
      },
    },

    // Project split — biggest single perf win.
    // 'unit' runs in plain Node (no Nuxt boot, no happy-dom) and is
    // ~10x faster to start per worker. Covers API routes, server
    // utilities, Zod schemas, integration tests, and shared logic.
    // 'nuxt' runs in the Nuxt test environment (happy-dom + Vue
    // runtime) for anything that imports Vue or Nuxt APIs: components,
    // composables, middleware, stores, and tests that pull in Vue/Nuxt
    // runtime helpers.
    projects: [
      {
        resolve: {
          alias: nodeProjectAliases,
        },
        test: {
          name: 'unit',
          environment: 'node',
          globals: true,
          setupFiles: ['./tests/setup.ts'],
          testTimeout: 10000,
          hookTimeout: 10000,
          include: [
            'tests/api/**/*.{test,spec}.{js,ts}',
            'tests/server/**/*.{test,spec}.{js,ts}',
            'tests/integration/**/*.{test,spec}.{js,ts}',
            'tests/shared/**/*.{test,spec}.{js,ts}',
            'tests/utils/**/*.{test,spec}.{js,ts}',
            'tests/i18n/**/*.{test,spec}.{js,ts}',
          ],
          exclude: ['tests/e2e/**', 'node_modules/**'],
        },
      },
      await defineVitestProject({
        test: {
          name: 'nuxt',
          environment: 'nuxt',
          environmentOptions: {
            nuxt: {
              domEnvironment: 'happy-dom',
              overrides: {
                // Vitest 4 + @nuxt/test-utils 4 dropped the implicit
                // `import.meta.test` define that Nuxt's
                // `check-outdated-build.client` plugin uses to short-
                // circuit in tests. Re-declare at Nuxt's own Vite
                // config layer so the plugin's transform sees it and
                // early-returns during setup.
                vite: {
                  define: {
                    'import.meta.test': 'true',
                  },
                },
              },
            },
          },
          globals: true,
          setupFiles: ['./tests/setup.ts'],
          testTimeout: 10000,
          // 30s (vs unit's 10s): under @nuxt/test-utils 4 the Nuxt env
          // init moved from setupFiles to a beforeAll hook, and GitHub
          // Actions runners are too slow to bootstrap Nuxt + happy-dom
          // within 10s on first file.
          hookTimeout: 30000,
          include: [
            'tests/components/**/*.{test,spec}.{js,ts}',
            'tests/composables/**/*.{test,spec}.{js,ts}',
            'tests/middleware/**/*.{test,spec}.{js,ts}',
            'tests/plugins/**/*.{test,spec}.{js,ts}',
            'tests/stores/**/*.{test,spec}.{js,ts}',
            'tests/unit/**/*.{test,spec}.{js,ts}',
          ],
          exclude: ['tests/e2e/**', 'node_modules/**'],
        },
      }),
    ],
  },
})
