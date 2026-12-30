export const MAX_FEEDBACK_BODY_BYTES = 8 * 1024

export const MAX_FEEDBACK_CHARS = 2000

export const FEEDBACK_KINDS = ['bug', 'idea', 'other'] as const

export const FEEDBACK_PLATFORMS = ['ios', 'android', 'macos', 'windows', 'linux', 'web', 'other'] as const

const REQUIRED = ['kind', 'body', 'app_version', 'platform', 'locale'] as const
const ALLOWED = new Set<string>([...REQUIRED, 'device_hash'])
const VERSION = /^[0-9A-Za-z.+_-]{1,32}$/
const LOCALE = /^[A-Za-z]{2,3}(-[A-Za-z0-9]{2,8}){0,3}$/
const DEVICE = /^[0-9a-f]{64}$/

export interface FeedbackRow {
  user: string | null
  device: string | null
  ip: string
  kind: (typeof FEEDBACK_KINDS)[number]
  body: string
  appVersion: string
  platform: (typeof FEEDBACK_PLATFORMS)[number]
  locale: string
}

export type SubmitAnswer = { ok: true; id: number } | { ok: false; reason: string }

export interface FeedbackDeps {
  whoAmI: (bearer: string) => Promise<string | null>
  submit: (row: FeedbackRow) => Promise<SubmitAnswer>
}

const REASON_STATUS: Record<string, number> = {
  bad_request: 400,
  slow_down: 429,
  busy: 429,
  paused: 503,
}

function json(status: number, body: Record<string, unknown>): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'content-type': 'application/json', 'cache-control': 'no-store' },
  })
}

export function clientIpOf(request: Request): string {
  const viewer = request.headers.get('cloudfront-viewer-address')
  if (viewer) {
    const ip = viewer.startsWith('[') ? viewer.slice(1, viewer.indexOf(']')) : viewer.replace(/:\d+$/, '')
    if (ip) return ip.slice(0, 64)
  }
  const forwarded = request.headers.get('x-forwarded-for')?.split(',')[0]?.trim()
  if (forwarded) return forwarded.slice(0, 64)
  return 'unknown'
}

export async function handleFeedback(request: Request, deps: FeedbackDeps): Promise<Response> {
  if (request.method !== 'POST') return json(405, { error: 'method_not_allowed' })

  const auth = request.headers.get('authorization')
  let bearer: string | null = null
  if (auth !== null) {
    bearer = /^Bearer ([A-Za-z0-9._~+/=-]{20,4096})$/.exec(auth)?.[1] ?? null
    if (!bearer) return json(401, { error: 'not_signed_in' })
  }

  const declared = Number(request.headers.get('content-length') ?? '0')
  if (declared > MAX_FEEDBACK_BODY_BYTES) return json(413, { error: 'too_large' })
  const raw = await readLimited(request, MAX_FEEDBACK_BODY_BYTES)
  if (raw === null) return json(413, { error: 'too_large' })

  let parsed: unknown
  try {
    parsed = JSON.parse(raw)
  } catch {
    return json(400, { error: 'bad_request' })
  }
  if (typeof parsed !== 'object' || parsed === null || Array.isArray(parsed)) return json(400, { error: 'bad_request' })
  const fields = parsed as Record<string, unknown>
  if (Object.keys(fields).some((k) => !ALLOWED.has(k))) return json(400, { error: 'bad_request' })
  if (REQUIRED.some((k) => typeof fields[k] !== 'string')) return json(400, { error: 'bad_request' })
  const { kind, body, app_version, platform, locale } = fields as Record<(typeof REQUIRED)[number], string>
  if (!(FEEDBACK_KINDS as readonly string[]).includes(kind)) return json(400, { error: 'bad_kind' })
  if (body.trim().length === 0) return json(400, { error: 'bad_request' })
  if ([...body].length > MAX_FEEDBACK_CHARS) return json(413, { error: 'too_large' })
  if (!VERSION.test(app_version) || !LOCALE.test(locale)) return json(400, { error: 'bad_request' })
  if (!(FEEDBACK_PLATFORMS as readonly string[]).includes(platform)) return json(400, { error: 'bad_request' })
  const device = fields.device_hash
  if (device !== undefined && (typeof device !== 'string' || !DEVICE.test(device))) {
    return json(400, { error: 'bad_request' })
  }

  let user: string | null = null
  if (bearer) {
    try {
      user = await deps.whoAmI(bearer)
    } catch {
      return json(503, { error: 'unavailable' })
    }
    if (!user) return json(401, { error: 'not_signed_in' })
  }

  let answer: SubmitAnswer
  try {
    answer = await deps.submit({
      user,
      device: user ? null : ((device as string | undefined) ?? null),
      ip: clientIpOf(request),
      kind: kind as FeedbackRow['kind'],
      body,
      appVersion: app_version,
      platform: platform as FeedbackRow['platform'],
      locale,
    })
  } catch {
    return json(503, { error: 'unavailable' })
  }
  if (!answer || answer.ok !== true) {
    const reason = answer && answer.ok === false ? answer.reason : 'unavailable'
    return json(REASON_STATUS[reason] ?? 503, { error: reason })
  }
  return json(201, { ok: true })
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
