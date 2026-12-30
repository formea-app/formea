import type { PGlite } from '@electric-sql/pglite'
import { beforeEach, describe, expect, it } from 'vitest'
import { handleAssets, handleBoardDelete, type AssetDeps } from '../lib/assets_handler'
import { addUser, asOwner, asUser, freshDb } from './support/db'

let db: PGlite
beforeEach(async () => {
  db = await freshDb()
})

type R = Record<string, unknown>
const call = async (uid: string, sql: string, params: unknown[] = []) =>
  (await asUser<{ r: R }>(db, uid, `select ${sql} as r`, params))[0].r
const A = 'a'.repeat(64)
const MB = 1024 * 1024

async function setup() {
  const owner = await addUser(db, 'owner')
  await asOwner(db, `insert into public.entitlements(user_id, plan) values ('owner', 'plus')`)
  const board = (await call(owner, `public.board_create('Clase')`)).id as string
  const viewer = await addUser(db, 'viewer')
  const inv = await call(owner, `public.board_invite_create($1, 'viewer')`, [board])
  await call(viewer, `public.board_invite_accept($1)`, [inv.token])
  const stranger = await addUser(db, 'stranger')
  return { owner, board, viewer, stranger }
}
const reserve = (uid: string, board: string, asset = A, bytes = 1000, type = 'image/png') =>
  call(uid, `public.asset_reserve($1, $2, $3, $4)`, [board, asset, bytes, type])

describe('project files in the database', () => {
  it('only editors of a Formea+ project may add files, members read them', async () => {
    const { owner, board, viewer, stranger } = await setup()
    expect(await reserve(stranger, board)).toMatchObject({ ok: false, reason: 'not_member' })
    expect(await reserve(viewer, board)).toMatchObject({ ok: false, reason: 'read_only' })
    expect(await reserve(owner, board)).toMatchObject({ ok: true, exists: false, key: `boards/${board}/${A}` })
    expect(await reserve(owner, board)).toMatchObject({ ok: true, exists: true })
    expect(await call(viewer, `public.asset_read($1, $2)`, [board, A])).toMatchObject({ ok: true })
    expect(await call(stranger, `public.asset_read($1, $2)`, [board, A])).toMatchObject({ ok: false, reason: 'not_member' })
    await asOwner(db, `update public.entitlements set plan = 'free'`)
    expect(await reserve(owner, board, 'b'.repeat(64))).toMatchObject({ ok: false, reason: 'owner_needs_plus' })
  })

  it('checks names, types and the three size ceilings, counting a file once', async () => {
    const { owner, board } = await setup()
    expect(await reserve(owner, board, 'NOT-A-HASH')).toMatchObject({ reason: 'bad_asset' })
    expect(await reserve(owner, board, A, 10, 'text/html')).toMatchObject({ reason: 'bad_type' })
    expect(await reserve(owner, board, A, 31 * MB)).toMatchObject({ reason: 'too_large' })
    await asOwner(db, `update private.sync_limits set max_board_asset_bytes = ${3 * MB}, global_asset_bytes = ${5 * MB}`)
    expect((await reserve(owner, board, '1'.repeat(64), 2 * MB)).ok).toBe(true)
    expect((await reserve(owner, board, '1'.repeat(64), 2 * MB)).ok).toBe(true)
    expect(await reserve(owner, board, '2'.repeat(64), 2 * MB)).toMatchObject({ reason: 'board_full' })
    const g = await asOwner<{ b: number }>(db, 'select bytes::int as b from private.asset_global')
    expect(g[0].b).toBe(2 * MB)
    await asOwner(db, `update private.asset_global set bytes = ${4.5 * MB}`)
    expect(await reserve(owner, board, '3'.repeat(64), MB)).toMatchObject({ reason: 'storage_full' })
  })

  it('deleting the project gives its bytes back', async () => {
    const { owner, board } = await setup()
    await reserve(owner, board, A, 5000)
    await expect(call(owner, `public.board_delete($1)`, [board])).rejects.toThrow()
    await asOwner(db, `select public.board_delete_as('owner', $1)`, [board])
    const g = await asOwner<{ b: number }>(db, 'select bytes::int as b from private.asset_global')
    expect(g[0].b).toBe(0)
  })
})

describe('the file endpoints', () => {
  const B = '4dc246d9-c0ea-48a4-9451-c614e6e84959'
  const TOKEN = 'eyJhbGciOiJFUzI1NiJ9.payload.signature'
  function fakes(answer: unknown, status = 200) {
    const signed: unknown[] = []
    const gone: string[] = []
    const deps: AssetDeps = {
      rpc: async () => ({ status, json: answer }),
      signUpload: async (key, bytes, type, sha) => {
        signed.push({ key, bytes, type, sha })
        return { url: 'https://s3/put', headers: {} }
      },
      signDownload: async (key) => `https://s3/get/${key}`,
      deletePrefix: async (p) => {
        gone.push(p)
      },
      adminRpc: async (fn) => (fn === 'board_owner' ? (answer as { owner?: string }).owner ?? null : { ok: true }),
    }
    return { deps, signed, gone }
  }
  const post = (body: unknown, auth = `Bearer ${TOKEN}`) =>
    new Request('https://x/api/assets', { method: 'POST', headers: { authorization: auth }, body: JSON.stringify(body) })

  it('signs the upload for the accepted length and the file hash', async () => {
    const { deps, signed } = fakes({ ok: true, key: `boards/${B}/${A}`, exists: false })
    const res = await handleAssets(post({ action: 'upload', board: B, asset: A, bytes: 1234, type: 'image/png' }), deps)
    expect(res.status).toBe(200)
    expect(signed).toEqual([{ key: `boards/${B}/${A}`, bytes: 1234, type: 'image/png', sha: Buffer.from(A, 'hex').toString('base64') }])
  })

  it('signs nothing when the database says no, or without a token', async () => {
    const { deps, signed } = fakes({ ok: false, reason: 'read_only' })
    expect((await handleAssets(post({ action: 'upload', board: B, asset: A, bytes: 1, type: 'image/png' }), deps)).status).toBe(403)
    expect((await handleAssets(post({ action: 'download', board: B, asset: A }), fakes({ ok: false, reason: 'not_member' }).deps)).status).toBe(403)
    expect((await handleAssets(post({ action: 'upload', board: B, asset: A, bytes: 1, type: 'image/png' }, 'none'), deps)).status).toBe(401)
    expect((await handleAssets(post({ action: 'upload', board: '../x', asset: A, bytes: 1, type: 'image/png' }), deps)).status).toBe(400)
    expect(signed).toEqual([])
  })

  it('deletes a project and its files only for its owner', async () => {
    const req = (b: unknown) => new Request('https://x/api/boards/delete', { method: 'POST', headers: { authorization: `Bearer ${TOKEN}` }, body: JSON.stringify(b) })
    const someoneElse = fakes('u1')
    someoneElse.deps.adminRpc = async (fn) => (fn === 'board_owner' ? 'u2' : { ok: true })
    expect((await handleBoardDelete(req({ board: B }), someoneElse.deps)).status).toBe(403)
    expect(someoneElse.gone).toEqual([])
    const mine = fakes('u1')
    mine.deps.adminRpc = async (fn) => (fn === 'board_owner' ? 'u1' : { ok: true })
    expect((await handleBoardDelete(req({ board: B }), mine.deps)).status).toBe(200)
    expect(mine.gone).toEqual([`boards/${B}/`])
  })
})
