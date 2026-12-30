import { createHash, timingSafeEqual } from 'node:crypto'

export const MAX_RC_BODY_BYTES = 64 * 1024

export const MAX_RC_PEOPLE = 10

export const MIN_SECRET_LENGTH = 32

export interface StoreState {
  plus: boolean
  until: Date | null
}

export interface RcDeps {
  secret: string | null
  lookup: ((appUserId: string) => Promise<StoreState | null>) | null
  apply: (userId: string, state: StoreState) => Promise<'applied' | 'no_user'>
}

function json(status: number, body: Record<string, unknown>): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'content-type': 'application/json', 'cache-control': 'no-store' },
  })
}

function sameSecret(given: string, expected: string): boolean {
  const a = createHash('sha256').update(given).digest()
  const b = createHash('sha256').update(expected).digest()
  return timingSafeEqual(a, b)
}

async function readLimited(request: Request): Promise<string | null> {
  const reader = request.body?.getReader()
  if (!reader) return ''
  const chunks: Uint8Array[] = []
  let size = 0
  for (;;) {
    const { done, value } = await reader.read()
    if (done) break
    size += value.byteLength
    if (size > MAX_RC_BODY_BYTES) {
      await reader.cancel()
      return null
    }
    chunks.push(value)
  }
  return Buffer.concat(chunks).toString('utf8')
}

export function peopleIn(event: Record<string, unknown>): string[] {
  const out: string[] = []
  const add = (v: unknown) => {
    if (typeof v !== 'string') return
    const id = v.trim()
    if (!id || id.length > 128 || id.startsWith('$RCAnonymousID') || out.includes(id)) return
    out.push(id)
  }
  const addAll = (v: unknown) => {
    if (Array.isArray(v)) for (const x of v) add(x)
  }
  add(event.app_user_id)
  add(event.original_app_user_id)
  addAll(event.aliases)
  addAll(event.transferred_from)
  addAll(event.transferred_to)
  return out
}

export async function handleRcWebhook(request: Request, deps: RcDeps): Promise<Response> {
  if (request.method !== 'POST') return json(405, { error: 'method' })
  if (!deps.secret || deps.secret.length < MIN_SECRET_LENGTH || !deps.lookup) {
    return json(503, { error: 'unavailable' })
  }
  const header = (request.headers.get('authorization') ?? '').replace(/^Bearer\s+/i, '')
  if (!header || !sameSecret(header, deps.secret)) return json(401, { error: 'auth' })

  const raw = await readLimited(request)
  if (raw === null) return json(413, { error: 'too_large' })
  let event: Record<string, unknown>
  try {
    const body = JSON.parse(raw) as { event?: unknown }
    if (!body || typeof body.event !== 'object' || body.event === null) throw new Error('no event')
    event = body.event as Record<string, unknown>
  } catch {
    return json(400, { error: 'bad_body' })
  }
  if (event.type === 'TEST') return json(200, { ok: true, applied: 0 })

  const people = peopleIn(event)
  if (people.length > MAX_RC_PEOPLE) return json(400, { error: 'too_many_people' })

  let applied = 0
  for (const id of people) {
    let state: StoreState | null
    try {
      state = await deps.lookup(id)
    } catch {
      return json(503, { error: 'store_unreachable' })
    }
    if (!state) continue
    try {
      if ((await deps.apply(id, state)) === 'applied') applied++
    } catch {
      return json(503, { error: 'database' })
    }
  }
  return json(200, { ok: true, applied })
}

export function stateFromSubscriber(body: unknown, entitlement: string, now: Date = new Date()): StoreState {
  const ent = (body as { subscriber?: { entitlements?: Record<string, { expires_date?: string | null }> } })
    ?.subscriber?.entitlements?.[entitlement]
  if (!ent) return { plus: false, until: null }
  if (ent.expires_date == null) return { plus: true, until: null }
  const until = new Date(ent.expires_date)
  if (Number.isNaN(until.getTime()) || until <= now) return { plus: false, until: null }
  return { plus: true, until }
}
