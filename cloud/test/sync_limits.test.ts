import { beforeEach, describe, expect, it } from 'vitest'
import type { PGlite } from '@electric-sql/pglite'
import { addUser, asOwner, asUser, freshDb } from './support/db'

let db: PGlite

beforeEach(async () => {
  db = await freshDb()
})

async function plus(uid: string) {
  await asOwner(db, `insert into public.entitlements(user_id, plan) values ($1, 'plus') on conflict (user_id) do update set plan = 'plus'`, [uid])
}

async function call(uid: string | null, sql: string, params: unknown[] = []) {
  const [row] = await asUser<{ r: Record<string, unknown> }>(db, uid, `select ${sql} as r`, params)
  return row.r
}

async function newBoard(owner: string, title = 'Clase') {
  const r = await call(owner, 'public.board_create($1)', [title])
  expect(r).toMatchObject({ ok: true })
  return r.id as string
}

const push = (uid: string, board: string, tx: string, ops: unknown = [{ op: 'create', id: tx }]) =>
  call(uid, 'public.sync_push($1, $2, $3, $4::jsonb)', [board, `client-${uid}`, tx, JSON.stringify(ops)])

describe('creating a cloud project', () => {
  it('needs Formea+', async () => {
    const uid = await addUser(db, 'free')
    expect(await call(uid, `public.board_create('My notes')`)).toMatchObject({ ok: false, reason: 'needs_plus' })
  })

  it('stops at the per-owner ceiling', async () => {
    const uid = await addUser(db, 'p')
    await plus(uid)
    await asOwner(db, 'update private.sync_limits set max_boards_per_owner = 2')
    await newBoard(uid)
    await newBoard(uid)
    expect(await call(uid, `public.board_create('Tercero')`)).toMatchObject({ ok: false, reason: 'too_many' })
  })

  it('refuses an empty or huge title', async () => {
    const uid = await addUser(db, 'p')
    await plus(uid)
    expect(await call(uid, `public.board_create('   ')`)).toMatchObject({ reason: 'bad_title' })
    expect(await call(uid, 'public.board_create($1)', ['x'.repeat(201)])).toMatchObject({ reason: 'bad_title' })
  })

  it('cannot be done by writing the tables directly', async () => {
    const uid = await addUser(db, 'free')
    await expect(asUser(db, uid, `insert into public.boards(title) values ('x')`)).rejects.toThrow()
    await expect(asUser(db, uid, `insert into public.board_members(board_id, user_id, role) values (gen_random_uuid(), 'free', 'owner')`)).rejects.toThrow()
  })
})

describe('reading and writing', () => {
  it('a stranger can neither read nor write, nor see the project exists', async () => {
    const owner = await addUser(db, 'o')
    const stranger = await addUser(db, 's')
    await plus(owner)
    const board = await newBoard(owner)
    expect(await push(owner, board, 't1')).toMatchObject({ ok: true, seq: 1 })
    expect(await push(stranger, board, 't2')).toMatchObject({ ok: false, reason: 'not_member' })
    expect(await call(stranger, 'public.sync_since($1, 0)', [board])).toMatchObject({ ok: false, reason: 'not_member' })
    expect(await asUser(db, stranger, 'select * from public.boards')).toEqual([])
    await expect(asUser(db, stranger, 'select * from private.batches')).rejects.toThrow()
  })

  it('a viewer reads but cannot write; an editor writes', async () => {
    const owner = await addUser(db, 'o')
    const viewer = await addUser(db, 'v')
    const editor = await addUser(db, 'e')
    await plus(owner)
    const board = await newBoard(owner)
    expect(await call(owner, 'public.board_share($1, $2, $3)', [board, 'v', 'viewer'])).toMatchObject({ ok: true })
    expect(await call(owner, 'public.board_share($1, $2, $3)', [board, 'e', 'editor'])).toMatchObject({ ok: true })
    expect(await push(viewer, board, 't1')).toMatchObject({ ok: false, reason: 'read_only' })
    expect(await push(editor, board, 't2')).toMatchObject({ ok: true, seq: 1 })
    const read = await call(viewer, 'public.sync_since($1, 0)', [board])
    expect(read).toMatchObject({ ok: true, seq: 1 })
    expect((read.batches as unknown[]).length).toBe(1)
  })

  it('only the owner can share, and nobody can make another owner', async () => {
    const owner = await addUser(db, 'o')
    const editor = await addUser(db, 'e')
    await addUser(db, 'x')
    await plus(owner)
    const board = await newBoard(owner)
    await call(owner, 'public.board_share($1, $2, $3)', [board, 'e', 'editor'])
    expect(await call(editor, 'public.board_share($1, $2, $3)', [board, 'x', 'editor'])).toMatchObject({ ok: false, reason: 'not_owner' })
    expect(await call(owner, 'public.board_share($1, $2, $3)', [board, 'x', 'owner'])).toMatchObject({ ok: false, reason: 'bad_role' })
    expect(await call(owner, 'public.board_share($1, $2, $3)', [board, 'nobody', 'editor'])).toMatchObject({ ok: false, reason: 'no_such_user' })
  })

  it('stops at the member ceiling', async () => {
    const owner = await addUser(db, 'o')
    await plus(owner)
    await asOwner(db, 'update private.sync_limits set max_members = 3')
    const board = await newBoard(owner)
    for (const id of ['a', 'b', 'c']) await addUser(db, id)
    expect(await call(owner, 'public.board_share($1, $2, $3)', [board, 'a', 'editor'])).toMatchObject({ ok: true })
    expect(await call(owner, 'public.board_share($1, $2, $3)', [board, 'b', 'editor'])).toMatchObject({ ok: true })
    expect(await call(owner, 'public.board_share($1, $2, $3)', [board, 'c', 'editor'])).toMatchObject({ ok: false, reason: 'too_many_members' })
  })

  it('invited people do not need Formea+, but the owner does', async () => {
    const owner = await addUser(db, 'o')
    const friend = await addUser(db, 'f')
    await plus(owner)
    const board = await newBoard(owner)
    await call(owner, 'public.board_share($1, $2, $3)', [board, 'f', 'editor'])
    expect(await push(friend, board, 't1')).toMatchObject({ ok: true })
    await asOwner(db, `update public.entitlements set plan = 'free' where user_id = 'o'`)
    expect(await push(friend, board, 't2')).toMatchObject({ ok: false, reason: 'owner_needs_plus' })
    expect(await call(friend, 'public.sync_since($1, 0)', [board])).toMatchObject({ ok: true, seq: 1 })
  })
})

describe('the log', () => {
  it('a retried push is stored once', async () => {
    const owner = await addUser(db, 'o')
    await plus(owner)
    const board = await newBoard(owner)
    expect(await push(owner, board, 'same')).toMatchObject({ ok: true, seq: 1, duplicate: false })
    expect(await push(owner, board, 'same')).toMatchObject({ ok: true, seq: 1, duplicate: true })
    expect(await push(owner, board, 'next')).toMatchObject({ ok: true, seq: 2 })
  })

  it('reads in order and never more than the read ceiling', async () => {
    const owner = await addUser(db, 'o')
    await plus(owner)
    await asOwner(db, 'update private.sync_limits set read_max = 3')
    const board = await newBoard(owner)
    for (let i = 1; i <= 5; i++) await push(owner, board, `t${i}`)
    const first = await call(owner, 'public.sync_since($1, 0, 1000)', [board])
    expect((first.batches as { seq: number }[]).map((b) => b.seq)).toEqual([1, 2, 3])
    const rest = await call(owner, 'public.sync_since($1, 3)', [board])
    expect((rest.batches as { seq: number }[]).map((b) => b.seq)).toEqual([4, 5])
  })

  it('refuses a batch that is not a list or is too large', async () => {
    const owner = await addUser(db, 'o')
    await plus(owner)
    await asOwner(db, 'update private.sync_limits set max_batch_bytes = 200')
    const board = await newBoard(owner)
    expect(await push(owner, board, 't1', { op: 'x' })).toMatchObject({ reason: 'bad_batch' })
    expect(await push(owner, board, 't2', [{ text: 'a'.repeat(300) }])).toMatchObject({ reason: 'too_large' })
    expect(await push(owner, board, 'x'.repeat(65))).toMatchObject({ reason: 'bad_batch' })
  })

  it('a project stops growing at its byte ceiling', async () => {
    const owner = await addUser(db, 'o')
    await plus(owner)
    await asOwner(db, 'update private.sync_limits set max_board_bytes = 500')
    const board = await newBoard(owner)
    let accepted = 0
    for (let i = 0; i < 20; i++) if ((await push(owner, board, `t${i}`, [{ text: 'a'.repeat(80) }])).ok) accepted++
    expect(accepted).toBeGreaterThan(0)
    expect(accepted).toBeLessThan(20)
    expect(await push(owner, board, 'more', [{ text: 'a'.repeat(80) }])).toMatchObject({ reason: 'board_full' })
  })

  it('everyone together stops at the global storage ceiling, and deleting frees it', async () => {
    await asOwner(db, 'update private.sync_limits set global_bytes = 600')
    const a = await addUser(db, 'a')
    const b = await addUser(db, 'b')
    await plus(a)
    await plus(b)
    const ba = await newBoard(a)
    const bb = await newBoard(b)
    const big = [{ text: 'a'.repeat(250) }]
    expect(await push(a, ba, 't1', big)).toMatchObject({ ok: true })
    expect(await push(b, bb, 't1', big)).toMatchObject({ ok: true })
    expect(await push(b, bb, 't2', big)).toMatchObject({ ok: false, reason: 'storage_full' })
    await asOwner(db, `delete from public.boards where id = $1`, [ba])
    expect(await push(b, bb, 't2', big)).toMatchObject({ ok: true })
  })

  it('the per-minute rate stops a flood of pushes', async () => {
    const owner = await addUser(db, 'o')
    await plus(owner)
    await asOwner(db, 'update private.sync_limits set push_per_minute = 5')
    const board = await newBoard(owner)
    let accepted = 0
    for (let i = 0; i < 30; i++) if ((await push(owner, board, `t${i}`)).ok) accepted++
    expect(accepted).toBe(5)
  })

  it('the switch pauses all writing', async () => {
    const owner = await addUser(db, 'o')
    await plus(owner)
    const board = await newBoard(owner)
    await asOwner(db, 'update private.sync_limits set enabled = false')
    expect(await push(owner, board, 't1')).toMatchObject({ ok: false, reason: 'paused' })
    expect(await call(owner, `public.board_create('Otro')`)).toMatchObject({ ok: false, reason: 'paused' })
  })

  it('anonymous visitors cannot call any project function', async () => {
    for (const sql of [
      `select public.board_create('x')`,
      `select public.sync_push(gen_random_uuid(), 'c', 't', '[]'::jsonb)`,
      `select public.sync_since(gen_random_uuid(), 0)`,
      `select public.board_share(gen_random_uuid(), 'x', 'editor')`,
    ]) {
      await expect(asUser(db, null, sql), sql).rejects.toThrow()
    }
  })

  it('deleting an account removes its projects and their log', async () => {
    const owner = await addUser(db, 'o')
    await plus(owner)
    const board = await newBoard(owner)
    await push(owner, board, 't1')
    await asOwner(db, `delete from auth."user" where id = 'o'`)
    const [n] = await asOwner<{ n: number }>(db, 'select (select count(*) from public.boards)::int + (select count(*) from private.batches)::int as n')
    expect(n.n).toBe(0)
    const [g] = await asOwner<{ bytes: number }>(db, 'select bytes::int from private.sync_global')
    expect(g.bytes).toBe(0)
  })
})
