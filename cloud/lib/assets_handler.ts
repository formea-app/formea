export const LINK_SECONDS = 300

export interface SignedUpload {
  url: string
  headers: Record<string, string>
}

export interface AssetDeps {
  rpc: (fn: string, body: Record<string, unknown>, bearer: string) => Promise<{ status: number; json: unknown }>
  signUpload: (key: string, bytes: number, contentType: string, sha256Base64: string) => Promise<SignedUpload>
  signDownload: (key: string) => Promise<string>
  deletePrefix: (prefix: string) => Promise<void>
  adminRpc: (fn: string, body: Record<string, unknown>) => Promise<unknown>
}

function json(status: number, body: Record<string, unknown>): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'content-type': 'application/json', 'cache-control': 'no-store' },
  })
}

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/
const HEX64 = /^[0-9a-f]{64}$/

function bearerOf(request: Request): string | null {
  return /^Bearer ([A-Za-z0-9._~+/=-]{20,4096})$/.exec(request.headers.get('authorization') ?? '')?.[1] ?? null
}

async function bodyOf(request: Request): Promise<Record<string, unknown> | null> {
  const text = await request.text().catch(() => '')
  if (text.length > 2048) return null
  try {
    const v = JSON.parse(text)
    return v && typeof v === 'object' ? (v as Record<string, unknown>) : null
  } catch {
    return null
  }
}

const REASON_STATUS: Record<string, number> = {
  slow_down: 429,
  not_member: 403,
  read_only: 403,
  owner_needs_plus: 402,
  bad_asset: 400,
  bad_type: 415,
  too_large: 413,
  board_full: 507,
  storage_full: 507,
  no_asset: 404,
  not_owner: 403,
}

export async function handleAssets(request: Request, deps: AssetDeps): Promise<Response> {
  if (request.method !== 'POST') return json(405, { error: 'method' })
  const bearer = bearerOf(request)
  if (!bearer) return json(401, { error: 'auth' })
  const body = await bodyOf(request)
  if (!body) return json(400, { error: 'bad_body' })
  const { action, board, asset } = body
  if (typeof board !== 'string' || !UUID.test(board) || typeof asset !== 'string' || !HEX64.test(asset)) {
    return json(400, { error: 'bad_body' })
  }

  try {
    if (action === 'upload') {
      const bytes = body.bytes
      const type = body.type
      if (typeof bytes !== 'number' || !Number.isSafeInteger(bytes) || bytes <= 0 || typeof type !== 'string') {
        return json(400, { error: 'bad_body' })
      }
      const r = await deps.rpc('asset_reserve', { board, asset, bytes, content_type: type }, bearer)
      if (r.status === 401 || r.status === 403) return json(401, { error: 'auth' })
      const a = r.json as { ok?: boolean; reason?: string; key?: string; exists?: boolean } | null
      if (!a || a.ok !== true || typeof a.key !== 'string') {
        const reason = a?.reason ?? 'unavailable'
        return json(REASON_STATUS[reason] ?? 503, { error: reason })
      }
      const sha = Buffer.from(asset, 'hex').toString('base64')
      const signed = await deps.signUpload(a.key, bytes, type, sha)
      return json(200, { upload: signed, exists: a.exists === true, expiresIn: LINK_SECONDS })
    }
    if (action === 'download') {
      const r = await deps.rpc('asset_read', { board, asset }, bearer)
      if (r.status === 401 || r.status === 403) return json(401, { error: 'auth' })
      const a = r.json as { ok?: boolean; reason?: string; key?: string } | null
      if (!a || a.ok !== true || typeof a.key !== 'string') {
        const reason = a?.reason ?? 'unavailable'
        return json(REASON_STATUS[reason] ?? 503, { error: reason })
      }
      return json(200, { url: await deps.signDownload(a.key), expiresIn: LINK_SECONDS })
    }
    return json(400, { error: 'bad_action' })
  } catch {
    return json(503, { error: 'unavailable' })
  }
}

export async function handleBoardDelete(request: Request, deps: AssetDeps): Promise<Response> {
  if (request.method !== 'POST') return json(405, { error: 'method' })
  const bearer = bearerOf(request)
  if (!bearer) return json(401, { error: 'auth' })
  const body = await bodyOf(request)
  const board = body?.board
  if (typeof board !== 'string' || !UUID.test(board)) return json(400, { error: 'bad_body' })
  try {
    const me = await deps.rpc('me', {}, bearer)
    if (me.status === 401 || me.status === 403 || typeof me.json !== 'string' || !me.json) {
      return json(401, { error: 'auth' })
    }
    const owner = await deps.adminRpc('board_owner', { board })
    if (owner !== me.json) return json(403, { error: 'not_owner' })
    await deps.deletePrefix(`boards/${board}/`)
    const done = (await deps.adminRpc('board_delete_as', { owner: me.json, board })) as { ok?: boolean } | null
    if (!done || done.ok !== true) return json(403, { error: 'not_owner' })
    return json(200, { ok: true })
  } catch {
    return json(503, { error: 'unavailable' })
  }
}
