import type { PGlite } from '@electric-sql/pglite'
import { beforeEach, describe, expect, it } from 'vitest'
import { addUser, asOwner, asUser, freshDb, take } from './support/db'

let db: PGlite
beforeEach(async () => {
  db = await freshDb()
})

async function apply(user: string, plus: boolean, until: string | null) {
  return db.transaction(async (tx) => {
    await tx.exec('set local role service_role')
    const r = await tx.query<{ r: string }>('select public.rc_apply($1, $2, $3) as r', [user, plus, until])
    return r.rows[0].r
  })
}

describe('Formea+ from the store', () => {
  it('only server code can write it', async () => {
    const uid = await addUser(db, 'u1')
    await expect(asUser(db, uid, `select public.rc_apply('u1', true, null)`)).rejects.toThrow()
    await expect(asUser(db, null, `select public.rc_apply('u1', true, null)`)).rejects.toThrow()
    expect(await take(db, uid)).toMatchObject({ ok: false, reason: 'needs_plus' })
  })

  it('a lifetime purchase gives the AI and cloud projects', async () => {
    const uid = await addUser(db, 'u1')
    expect(await apply(uid, true, null)).toBe('applied')
    expect(await take(db, uid)).toMatchObject({ ok: true, plan: 'plus' })
    const [b] = await asUser<{ r: { ok: boolean } }>(db, uid, `select public.board_create('Clase') as r`)
    expect(b.r.ok).toBe(true)
  })

  it('an expired subscription stops at its end date, with no event needed', async () => {
    const uid = await addUser(db, 'u1')
    await apply(uid, true, new Date(Date.now() + 3_600_000).toISOString())
    expect(await take(db, uid)).toMatchObject({ ok: true })
    await asOwner(db, `update public.entitlements set plus_until = now() - interval '1 second'`)
    expect(await take(db, uid)).toMatchObject({ ok: false, reason: 'needs_plus' })
    const [a] = await asUser<{ r: { plan: string } }>(db, uid, 'select public.ai_allowance() as r')
    expect(a.r.plan).toBe('free')
    const [b] = await asUser<{ r: { reason: string } }>(db, uid, `select public.board_create('Clase') as r`)
    expect(b.r.reason).toBe('needs_plus')
  })

  it('the store taking it back ends it, and unknown ids write nothing', async () => {
    const uid = await addUser(db, 'u1')
    await apply(uid, true, null)
    await apply(uid, false, null)
    expect(await take(db, uid)).toMatchObject({ ok: false, reason: 'needs_plus' })
    expect(await apply('$RCAnonymousID:x', true, null)).toBe('no_user')
    const rows = await asOwner<{ n: number }>(db, 'select count(*)::int as n from public.entitlements')
    expect(rows[0].n).toBe(1)
  })
})
