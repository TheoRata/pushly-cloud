import { describe, expect, it } from 'vitest'
import { buildHealthResponse } from '../../server/utils/health'

describe('buildHealthResponse', () => {
  it('returns a success envelope with status ok and an ISO timestamp', () => {
    const fixed = new Date('2026-04-13T12:00:00.000Z')
    const res = buildHealthResponse(fixed)

    expect(res.success).toBe(true)
    expect(res.error).toBeNull()
    expect(res.data).toEqual({ status: 'ok', at: '2026-04-13T12:00:00.000Z' })
  })

  it('defaults to the current time when no date is supplied', () => {
    const before = Date.now()
    const res = buildHealthResponse()
    const after = Date.now()

    expect(res.success).toBe(true)
    const ts = new Date(res.data!.at).getTime()
    expect(ts).toBeGreaterThanOrEqual(before)
    expect(ts).toBeLessThanOrEqual(after)
  })
})
