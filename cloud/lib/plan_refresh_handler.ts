import type { StoreState } from './rc_handler'

export const MAX_REFRESH_BODY_BYTES = 1024

export type RefreshTake = { ok: true } | { ok: false; reason: string }

export interface PlanRefreshDeps {
  whoAmI: (bearer: string) => Promise<string | null>
  take: (userId: string) => Promise<RefreshTake>
  lookup: ((appUserId: string) => Promise<StoreState | null>) | null
  apply: (userId: string, state: StoreState) => Promise<'applied' | 'no_user'>
}

const REASON_STATUS: Record<string, number> = {
  slow_down: 429,
  no_user: 401,
  paused: 503,
}

function json(status: number, body: Record<string, unknown>): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'content-type': 'application/json', 'cache-control': 'no-store' },
  })
}

export async function handlePlanRefresh(request: Request, deps: PlanRefreshDeps): Promise<Response> {
  if (request.method !== 'POST') return json(405, { error: 'method' })
  const bearer = /^Bearer ([A-Za-z0-9._~+/=-]{20,4096})$/.exec(request.headers.get('authorization') ?? '')?.[1]
  if (!bearer) return json(401, { error: 'auth' })
  if (Number(request.headers.get('content-length') ?? '0') > MAX_REFRESH_BODY_BYTES) {
    return json(413, { error: 'too_large' })
  }
  const text = await request.text().catch(() => '')
  if (text.length > MAX_REFRESH_BODY_BYTES) return json(413, { error: 'too_large' })
  if (!deps.lookup) return json(503, { error: 'unavailable' })

  let uid: string | null
  try {
    uid = await deps.whoAmI(bearer)
  } catch {
    return json(503, { error: 'unavailable' })
  }
  if (!uid) return json(401, { error: 'auth' })

  let taken: RefreshTake
  try {
    taken = await deps.take(uid)
  } catch {
    return json(503, { error: 'unavailable' })
  }
  if (!taken || taken.ok !== true) {
    const reason = taken && taken.ok === false ? taken.reason : 'unavailable'
    return json(REASON_STATUS[reason] ?? 503, { error: reason })
  }

  let state: StoreState | null
  try {
    state = await deps.lookup(uid)
  } catch {
    return json(503, { error: 'store_unreachable' })
  }
  if (!state) return json(200, { ok: true, plus: false, until: null })

  try {
    if ((await deps.apply(uid, state)) !== 'applied') return json(401, { error: 'auth' })
  } catch {
    return json(503, { error: 'database' })
  }
  return json(200, { ok: true, plus: state.plus, until: state.until ? state.until.toISOString() : null })
}
