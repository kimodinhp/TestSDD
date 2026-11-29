export interface HealthPayload {
  status: string
  app?: string
  version?: string
}

export async function fetchHealth(): Promise<HealthPayload> {
  const response = await fetch('/api/health')
  if (!response.ok) {
    throw new Error(`Health check failed: HTTP ${response.status}`)
  }
  const payload = (await response.json()) as Partial<HealthPayload>
  if (typeof payload.status !== 'string' || payload.status.length === 0) {
    throw new Error('Health check failed: malformed payload')
  }
  return payload as HealthPayload
}
