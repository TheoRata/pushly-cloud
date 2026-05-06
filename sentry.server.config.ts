import * as Sentry from '@sentry/nuxt'

const dsn = process.env.SENTRY_DSN

if (dsn) {
  Sentry.init({
    dsn,
    tracesSampleRate: 0.3,
    environment: process.env.NODE_ENV ?? 'development',
    beforeSend(event, hint) {
      const error = hint.originalException
      if (error instanceof Error && 'statusCode' in error) {
        const statusCode = (error as { statusCode: number }).statusCode
        // Only suppress 404 (not found) and 422 (validation).
        // Keep 401, 403, 429 visible — they signal auth
        // failures, permission violations, and rate limiting
        // which are early indicators of security probing.
        if (statusCode === 404 || statusCode === 422) {
          return null
        }
      }
      return event
    },
  })
}
