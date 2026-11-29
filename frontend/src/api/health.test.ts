import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { fetchHealth } from './health'

describe('fetchHealth', () => {
  beforeEach(() => {
    vi.stubGlobal('fetch', vi.fn())
  })

  afterEach(() => {
    vi.unstubAllGlobals()
  })

  it('returns the payload when the backend responds UP', async () => {
    vi.mocked(fetch).mockResolvedValue({
      ok: true,
      status: 200,
      json: async () => ({ status: 'UP', app: 'test-sdd-backend', version: '0.1.0' }),
    } as unknown as Response)

    await expect(fetchHealth()).resolves.toMatchObject({ status: 'UP' })
  })

  it('throws when the response is not ok', async () => {
    vi.mocked(fetch).mockResolvedValue({
      ok: false,
      status: 500,
      json: async () => ({}),
    } as unknown as Response)

    await expect(fetchHealth()).rejects.toThrow()
  })

  it('throws when the payload is malformed', async () => {
    vi.mocked(fetch).mockResolvedValue({
      ok: true,
      status: 200,
      json: async () => ({}),
    } as unknown as Response)

    await expect(fetchHealth()).rejects.toThrow()
  })
})
