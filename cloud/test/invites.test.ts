import type { PGlite } from '@electric-sql/pglite'
import { beforeEach, describe, expect, it } from 'vitest'
import { addUser, asOwner, asUser, freshDb } from './support/db'

let db: PGlite
beforeEach(async () => {
  db = await freshDb()
})

type R = Record<string, unknown>
const call = async (uid: string | null, sql: string, params: unknown[] = []) =>
  (await asUser<{ r: R }>(db, uid, `select ${sql} as r`, params))[0].r

async function plusOwnerWithBoard() {
  const owner = await addUser(db, 'owner')
  await asOwner(db, `insert into public.entitlements(user_id, plan) values ('owner', 'plus')`)
  const b = await call(owner, `public.board_create('Clase')`)
  return { owner, board: b.id as string }
}

describe('share links', () => {
  it('only the owner makes them, and the token is never stored', async () => {
    const { owner, board } = await plusOwnerWithBoard()
    const other = await addUser(db, 'other')
    expect(await call(other, `public.board_invite_create($1, 'editor')`, [board])).toMatchObject({ ok: false, reason: 'not_owner' })
    const inv = await call(owner, `public.board_invite_create($1, 'editor')`, [board])
    expect(inv.ok).toBe(true)
    expect(String(inv.token)).toHaveLength(64)
    const stored = await asOwner<{ n: number }>(db, `select count(*)::int as n from private.board_invites where token_hash = $1`, [inv.token])
    expect(stored[0].n).toBe(0)
  })

  it('a free invitee joins with the link role and can then read the project', async () => {
    const { owner, board } = await plusOwnerWithBoard()
    const guest = await addUser(db, 'guest')
    const inv = await call(owner, `public.board_invite_create($1, 'viewer')`, [board])
    expect(await call(guest, `public.board_invite_accept($1)`, [inv.token])).toMatchObject({ ok: true, board, role: 'viewer' })
    const people = await call(guest, `public.board_people($1)`, [board])
    expect(people).toMatchObject({ ok: true })
    expect((people.people as R[]).map((p) => [p.id, p.role])).toEqual([['owner', 'owner'], ['guest', 'viewer']])
    expect(JSON.stringify(people)).not.toContain('@')
    const push = await call(guest, `public.sync_push($1, 'c', 't1', '[]'::jsonb)`, [board])
    expect(push).toMatchObject({ ok: false })
  })

  it('wrong, used-up, revoked and expired links do not open the project', async () => {
    const { owner, board } = await plusOwnerWithBoard()
    const a = await addUser(db, 'a')
    const b = await addUser(db, 'b')
    expect(await call(a, `public.board_invite_accept($1)`, ['f'.repeat(64)])).toMatchObject({ ok: false, reason: 'bad_link' })
    expect(await call(a, `public.board_invite_accept($1)`, ['short'])).toMatchObject({ ok: false, reason: 'bad_link' })

    const once = await call(owner, `public.board_invite_create($1, 'editor', 7, 1)`, [board])
    expect((await call(a, `public.board_invite_accept($1)`, [once.token])).ok).toBe(true)
    expect(await call(b, `public.board_invite_accept($1)`, [once.token])).toMatchObject({ ok: false, reason: 'bad_link' })

    const rev = await call(owner, `public.board_invite_create($1, 'editor')`, [board])
    await call(owner, `public.board_invites_revoke($1)`, [board])
    expect(await call(b, `public.board_invite_accept($1)`, [rev.token])).toMatchObject({ ok: false, reason: 'bad_link' })

    const old = await call(owner, `public.board_invite_create($1, 'editor')`, [board])
    await asOwner(db, `update private.board_invites set expires_at = now() - interval '1 second'`)
    expect(await call(b, `public.board_invite_accept($1)`, [old.token])).toMatchObject({ ok: false, reason: 'expired' })
    const people = await call(owner, `public.board_people($1)`, [board])
    expect((people.people as R[]).length).toBe(2)
  })

  it('guessing links is slowed down', async () => {
    const guesser = await addUser(db, 'g')
    await asOwner(db, 'update private.sync_limits set push_per_minute = 3')
    for (let i = 0; i < 3; i++) await call(guesser, `public.board_invite_accept($1)`, [String(i).padStart(64, '0')])
    expect(await call(guesser, `public.board_invite_accept($1)`, ['9'.repeat(64)])).toMatchObject({ ok: false, reason: 'slow_down' })
  })

  it('a link stops working when the owner loses Formea+, and the member ceiling holds', async () => {
    const { owner, board } = await plusOwnerWithBoard()
    await asOwner(db, 'update private.sync_limits set max_members = 2')
    const inv = await call(owner, `public.board_invite_create($1, 'editor')`, [board])
    const a = await addUser(db, 'a')
    const b = await addUser(db, 'b')
    expect((await call(a, `public.board_invite_accept($1)`, [inv.token])).ok).toBe(true)
    expect(await call(b, `public.board_invite_accept($1)`, [inv.token])).toMatchObject({ ok: false, reason: 'too_many_members' })
    await asOwner(db, `update public.entitlements set plan = 'free'`)
    await asOwner(db, 'update private.sync_limits set max_members = 20')
    expect(await call(b, `public.board_invite_accept($1)`, [inv.token])).toMatchObject({ ok: false, reason: 'owner_needs_plus' })
    expect(await call(owner, `public.board_invite_create($1, 'editor')`, [board])).toMatchObject({ ok: false, reason: 'owner_needs_plus' })
  })

  it('a viewer link never lowers an editor, an editor link raises a viewer', async () => {
    const { owner, board } = await plusOwnerWithBoard()
    const a = await addUser(db, 'a')
    const view = await call(owner, `public.board_invite_create($1, 'viewer')`, [board])
    const edit = await call(owner, `public.board_invite_create($1, 'editor')`, [board])
    await call(a, `public.board_invite_accept($1)`, [edit.token])
    expect(await call(a, `public.board_invite_accept($1)`, [view.token])).toMatchObject({ role: 'editor' })
  })
})

describe('leaving and deleting', () => {
  it('a member leaves; only the owner deletes, and deleting frees its links', async () => {
    const { owner, board } = await plusOwnerWithBoard()
    const a = await addUser(db, 'a')
    const inv = await call(owner, `public.board_invite_create($1, 'editor')`, [board])
    await call(a, `public.board_invite_accept($1)`, [inv.token])
    expect((await asOwner<{ r: R }>(db, `select public.board_delete_as('a', $1) as r`, [board]))[0].r).toMatchObject({ ok: false, reason: 'not_owner' })
    await expect(call(owner, `public.board_delete($1)`, [board])).rejects.toThrow()
    await call(a, `public.board_leave($1)`, [board])
    expect(await call(a, `public.board_people($1)`, [board])).toMatchObject({ ok: false, reason: 'not_member' })
    expect((await asOwner<{ r: R }>(db, `select public.board_delete_as('owner', $1) as r`, [board]))[0].r).toMatchObject({ ok: true })
    const left = await asOwner<{ n: number }>(db, 'select count(*)::int as n from private.board_invites')
    expect(left[0].n).toBe(0)
  })

  it('deleting the account removes everything that person owns', async () => {
    const { owner, board } = await plusOwnerWithBoard()
    await asOwner(db, `delete from auth."user" where id = $1`, [owner])
    for (const t of ['public.boards', 'public.board_members', 'public.entitlements', 'private.board_invites']) {
      const r = await asOwner<{ n: number }>(db, `select count(*)::int as n from ${t}`)
      expect(r[0].n, t).toBe(0)
    }
    expect(board).toBeTruthy()
  })
})
