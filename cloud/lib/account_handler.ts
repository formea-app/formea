export const DELETE_CONFIRMATION = 'DELETE MY ACCOUNT'

export interface AccountDeps {
  whoAmI: (bearer: string) => Promise<string | null>
  deleteUser: (userId: string) => Promise<void>
  ownedBoards: (bearer: string) => Promise<string[]>
  deleteBoardFiles: (boardId: string) => Promise<void>
}

function json(status: number, body: Record<string, unknown>): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'content-type': 'application/json', 'cache-control': 'no-store' },
  })
}

export async function handleAccountDelete(request: Request, deps: AccountDeps): Promise<Response> {
  if (request.method !== 'POST') return json(405, { error: 'method' })
  const bearer = /^Bearer ([A-Za-z0-9._~+/=-]{20,4096})$/.exec(request.headers.get('authorization') ?? '')?.[1]
  if (!bearer) return json(401, { error: 'auth' })
  const text = await request.text().catch(() => '')
  if (text.length > 1024) return json(413, { error: 'too_large' })
  let confirm: unknown
  try {
    confirm = (JSON.parse(text) as { confirm?: unknown }).confirm
  } catch {
    return json(400, { error: 'bad_body' })
  }
  if (confirm !== DELETE_CONFIRMATION) return json(400, { error: 'not_confirmed' })
  let uid: string | null
  try {
    uid = await deps.whoAmI(bearer)
  } catch {
    return json(503, { error: 'unavailable' })
  }
  if (!uid) return json(401, { error: 'auth' })
  try {
    for (const board of await deps.ownedBoards(bearer)) await deps.deleteBoardFiles(board)
    await deps.deleteUser(uid)
  } catch {
    return json(503, { error: 'unavailable' })
  }
  return json(200, { ok: true })
}
