// https://nuxt.com/docs/api/configuration/nuxt-config
export default defineNuxtConfig({
  compatibilityDate: '2026-04-13',
  devtools: { enabled: true },
  future: { compatibilityVersion: 4 },

  modules: [
    '@nuxt/ui',
    '@nuxt/image',
    '@nuxt/icon',
    '@nuxt/eslint',
    '@nuxt/test-utils/module',
    '@nuxtjs/i18n',
    '@pinia/nuxt',
    '@vueuse/nuxt',
    '@sentry/nuxt/module',
  ],

  css: ['~/assets/css/main.css'],

  devServer: {
    port: 3030,
  },

  typescript: {
    strict: true,
    typeCheck: false, // run via `pnpm typecheck` — kept off in dev for speed
  },

  i18n: {
    defaultLocale: 'en',
    strategy: 'no_prefix',
    locales: [
      { code: 'en', name: 'English', language: 'en-US', files: ['en/common.json'] },
      { code: 'de', name: 'Deutsch', language: 'de-CH', files: ['de/common.json'] },
    ],
    langDir: 'locales',
  },

  runtimeConfig: {
    // Server-only secrets
    supabaseServiceRoleKey: '',
    stripeSecretKey: '',
    stripeWebhookSecret: '',
    resendApiKey: '',
    openaiApiKey: '',
    anthropicApiKey: '',
    geminiApiKey: '',
    vapidPrivateKey: '',
    triggerSecretKey: '',

    // Exposed to client via useRuntimeConfig().public
    public: {
      appUrl: 'http://localhost:3030',
      supabaseUrl: '',
      supabaseKey: '',
      vapidPublicKey: '',
      posthogKey: '',
      posthogHost: 'https://eu.i.posthog.com',
    },
  },

  sentry: {
    autoInjectServerSentry: 'top-level-import',
  },

  sourcemap: {
    client: 'hidden',
  },

  nitro: {
    experimental: {
      openAPI: true,
    },
  },

  // Enable Nuxt UI v4 color mode / theme integration
  colorMode: {
    preference: 'system',
    fallback: 'light',
    classSuffix: '',
  },
})
