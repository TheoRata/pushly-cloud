import type { ApiResponse } from '~~/shared/types'

export type HealthPayload = { status: 'ok'; at: string }

export function buildHealthResponse(now: Date = new Date()): ApiResponse<HealthPayload> {
  return { success: true, data: { status: 'ok', at: now.toISOString() }, error: null }
}
