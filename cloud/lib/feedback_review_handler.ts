import { createHash, timingSafeEqual } from 'node:crypto'

export const MAX_REVIEW_BODY_BYTES = 16 * 1024

export const MIN_REVIEW_TOKEN_LENGTH = 32

export const MAX_REVIEW_IDS = 500

export interface ReviewRow {
  id: number
  created_at: string
  kind: string
  body: string
  platform: string
  app_version: string
  locale: string
  signed_in: boolean
}

export interface FeedbackReviewDeps {
  token: string | null
  list: (max: number) => Promise<unknown[]>
  markRead: (ids: number[]) => Promise<number>
}

function json(status: number, body: Record<string, unknown>): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'content-type': 'application/json', 'cache-control': 'no-store' },
  })
}

function sameToken(given: string, expected: string): boolean {
  const a = createHash('sha256').update(given).digest()
  const b = createHash('sha256').update(expected).digest()
  return timingSafeEqual(a, b)
}

export function reviewRowOf(row: unknown): ReviewRow | null {
  if (typeof row !== 'object' || row === null) return null
  const r = row as Record<string, unknown>
  if (typeof r.id !== 'number' || !Number.isInteger(r.id)) return null
  for (const k of ['created_at', 'kind', 'body', 'platform', 'app_version', 'locale']) {
    if (typeof r[k] !== 'string') return null
  }
  return {
    id: r.id,
    created_at: r.created_at as string,
    kind: r.kind as string,
    body: r.body as string,
    platform: r.platform as string,
    app_version: r.app_version as string,
    locale: r.locale as string,
    signed_in: r.signed_in === true,
  }
}

export async function handleFeedbackReview(request: Request, deps: FeedbackReviewDeps): Promise<Response> {
  if (request.method !== 'POST') return json(405, { error: 'method_not_allowed' })
  if (!deps.token || deps.token.length < MIN_REVIEW_TOKEN_LENGTH) return json(503, { error: 'not_configured' })

  const given = /^Bearer (\S{1,512})$/.exec(request.headers.get('authorization') ?? '')?.[1]
  if (!given || !sameToken(given, deps.token)) return json(401, { error: 'unauthorized' })

  const declared = Number(request.headers.get('content-length') ?? '0')
  if (declared > MAX_REVIEW_BODY_BYTES) return json(413, { error: 'too_large' })
  const raw = await readLimited(request, MAX_REVIEW_BODY_BYTES)
  if (raw === null) return json(413, { error: 'too_large' })

  let parsed: unknown
  try {
    parsed = JSON.parse(raw)
  } catch {
    return json(400, { error: 'bad_request' })
  }
  if (typeof parsed !== 'object' || parsed === null || Array.isArray(parsed)) return json(400, { error: 'bad_request' })
  const fields = parsed as Record<string, unknown>

  try {
    if (fields.action === 'list') {
      if (Object.keys(fields).some((k) => k !== 'action' && k !== 'max')) return json(400, { error: 'bad_request' })
      const max = fields.max ?? 200
      if (typeof max !== 'number' || !Number.isInteger(max) || max < 1 || max > MAX_REVIEW_IDS) {
        return json(400, { error: 'bad_request' })
      }
      const rows = (await deps.list(max)).map(reviewRowOf).filter((r): r is ReviewRow => r !== null)
      return json(200, { ok: true, messages: rows })
    }
    if (fields.action === 'mark_read') {
      if (Object.keys(fields).some((k) => k !== 'action' && k !== 'ids')) return json(400, { error: 'bad_request' })
      const ids = fields.ids
      if (
        !Array.isArray(ids) ||
        ids.length === 0 ||
        ids.length > MAX_REVIEW_IDS ||
        ids.some((id) => typeof id !== 'number' || !Number.isSafeInteger(id) || id < 1)
      ) {
        return json(400, { error: 'bad_request' })
      }
      return json(200, { ok: true, changed: await deps.markRead(ids as number[]) })
    }
  } catch {
    return json(503, { error: 'unavailable' })
  }
  return json(400, { error: 'bad_request' })
}

async function readLimited(request: Request, limit: number): Promise<string | null> {
  if (!request.body) return ''
  const reader = request.body.getReader()
  const chunks: Uint8Array[] = []
  let size = 0
  for (;;) {
    const { done, value } = await reader.read()
    if (done) break
    size += value.byteLength
    if (size > limit) {
      await reader.cancel().catch(() => undefined)
      return null
    }
    chunks.push(value)
  }
  return new TextDecoder().decode(Buffer.concat(chunks))
}
