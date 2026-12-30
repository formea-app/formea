import type { PGlite } from '@electric-sql/pglite'
import { beforeEach, describe, expect, it } from 'vitest'
import { handlePlanRefresh, MAX_REFRESH_BODY_BYTES, type PlanRefreshDeps, type RefreshTake } from '../lib/plan_refresh_handler'
import { stateFromSubscriber, type StoreState } from '../lib/rc_handler'
import { addUser, asOwner, asUser, freshDb, take } from './support/db'

let db: PGlite
beforeEach(async () => {
  db = await freshDb()
})

const TOKENS: Record<string, string> = {
  'token-of-u1-xxxxxxxxxxxxxxxx': 'u1',
  'token-of-u2-xxxxxxxxxxxxxxxx': 'u2',
}

async function asService<T>(sql: string, params: unknown[]): Promise<T> {
  return db.transaction(async (tx) => {
    await tx.exec('set local role service_role')
    const r = await tx.query<{ r: T }>(sql, params)
    return r.rows[0].r
  })
}

function deps(rc: Record<string, unknown>, opts: { down?: boolean } = {}) {
  const looked: string[] = []
  const d: PlanRefreshDeps = {
    whoAmI: async (bearer) => TOKENS[bearer] ?? null,
    take: (uid) => asService<RefreshTake>('select public.plan_refresh_take($1) as r', [uid]),
    lookup: async (id): Promise<StoreState | null> => {
      looked.push(id)
      if (opts.down) throw new Error('down')
      return id in rc ? stateFromSubscriber(rc[id], 'plus') : null
    },
    apply: (uid, s) =>
      asService<'applied' | 'no_user'>('select public.rc_apply($1, $2, $3) as r', [
        uid,
        s.plus,
        s.until ? s.until.toISOString() : null,
      ]),
  }
  return { deps: d, looked }
}

const active = (until: Date | null) => ({ subscriber: { entitlements: { plus: { expires_date: until ? until.toISOString() : null } } } })

const req = (token: string | null = 'token-of-u1-xxxxxxxxxxxxxxxx', body: string = '{}') =>
  new Request('https://x/api/plan/refresh', {
    method: 'POST',
    headers: { 'content-type': 'application/json', ...(token ? { authorization: `Bearer ${token}` } : {}) },
    body,
  })

const planOf = async (uid: string) =>
  (await asUser<{ r: { plan: string } }>(db, uid, 'select public.ai_allowance() as r'))[0].r.plan

describe('refreshing the plan on demand', () => {
  it('refuses without a valid token, before RevenueCat is asked', async () => {
    await addUser(db, 'u1')
    const { deps: d, looked } = deps({ u1: active(null) })
    expect((await handlePlanRefresh(req(null), d)).status).toBe(401)
    expect((await handlePlanRefresh(req('forged-token-xxxxxxxxxxxxxxxxxx'), d)).status).toBe(401)
    expect(looked).toEqual([])
    expect(await planOf('u1')).toBe('free')
  })

  it('grants Formea+ when RevenueCat says it is active', async () => {
    await addUser(db, 'u1')
    const until = new Date(Date.now() + 30 * 86_400_000)
    const res = await handlePlanRefresh(req(), deps({ u1: active(until) }).deps)
    expect(res.status).toBe(200)
    expect(await res.json()).toEqual({ ok: true, plus: true, until: until.toISOString() })
    expect(await planOf('u1')).toBe('plus')
    expect(await take(db, 'u1')).toMatchObject({ ok: true, plan: 'plus' })
  })

  it('takes it away when RevenueCat says it expired', async () => {
    await addUser(db, 'u1')
    await handlePlanRefresh(req(), deps({ u1: active(null) }).deps)
    expect(await planOf('u1')).toBe('plus')
    const res = await handlePlanRefresh(req(), deps({ u1: active(new Date(Date.now() - 1000)) }).deps)
    expect(await res.json()).toMatchObject({ ok: true, plus: false })
    expect(await planOf('u1')).toBe('free')
  })

  it('only ever refreshes the caller, whatever the body names', async () => {
    await addUser(db, 'u1')
    await addUser(db, 'u2')
    const { deps: d, looked } = deps({ u1: active(null), u2: active(null) })
    const body = JSON.stringify({ user_id: 'u2', app_user_id: 'u2', userId: 'u2' })
    expect((await handlePlanRefresh(req('token-of-u1-xxxxxxxxxxxxxxxx', body), d)).status).toBe(200)
    expect(looked).toEqual(['u1'])
    expect(await planOf('u1')).toBe('plus')
    expect(await planOf('u2')).toBe('free')
  })

  it('answers 429 past 6 a minute, without asking RevenueCat again', async () => {
    await addUser(db, 'u1')
    const left = 60_000 - (Date.now() % 60_000)
    if (left < 5_000) await new Promise((r) => setTimeout(r, left + 100))
    const { deps: d, looked } = deps({ u1: active(null) })
    for (let i = 0; i < 6; i++) expect((await handlePlanRefresh(req(), d)).status).toBe(200)
    const res = await handlePlanRefresh(req(), d)
    expect(res.status).toBe(429)
    expect(await res.json()).toEqual({ error: 'slow_down' })
    expect(looked).toHaveLength(6)
  })

  it('answers 429 past 60 a day, and each person has their own count', async () => {
    await addUser(db, 'u1')
    await addUser(db, 'u2')
    await asOwner(db, `update private.plan_refresh_limits set per_minute = 1000`)
    const { deps: d } = deps({ u1: active(null), u2: active(null) })
    for (let i = 0; i < 60; i++) expect((await handlePlanRefresh(req(), d)).status).toBe(200)
    expect((await handlePlanRefresh(req(), d)).status).toBe(429)
    expect((await handlePlanRefresh(req('token-of-u2-xxxxxxxxxxxxxxxx'), d)).status).toBe(200)
  })

  it('RevenueCat down: 503, and the row is left as it was', async () => {
    await addUser(db, 'u1')
    await handlePlanRefresh(req(), deps({ u1: active(null) }).deps)
    const before = await asOwner(db, 'select plan, plus_until, updated_at from public.entitlements')
    const res = await handlePlanRefresh(req(), deps({}, { down: true }).deps)
    expect(res.status).toBe(503)
    expect(await asOwner(db, 'select plan, plus_until, updated_at from public.entitlements')).toEqual(before)
    expect(await planOf('u1')).toBe('plus')
  })

  it('an account RevenueCat has never seen writes nothing', async () => {
    await addUser(db, 'u1')
    const res = await handlePlanRefresh(req(), deps({}).deps)
    expect(await res.json()).toEqual({ ok: true, plus: false, until: null })
    expect(await asOwner(db, 'select * from public.entitlements')).toEqual([])
  })

  it('no store key configured: 503 before any work', async () => {
    await addUser(db, 'u1')
    const { deps: d } = deps({})
    expect((await handlePlanRefresh(req(), { ...d, lookup: null })).status).toBe(503)
  })

  it('refuses a body over the limit and anything but POST', async () => {
    await addUser(db, 'u1')
    const { deps: d, looked } = deps({ u1: active(null) })
    expect((await handlePlanRefresh(req(undefined, 'x'.repeat(MAX_REFRESH_BODY_BYTES + 1)), d)).status).toBe(413)
    const get = new Request('https://x/api/plan/refresh', { headers: { authorization: 'Bearer token-of-u1-xxxxxxxxxxxxxxxx' } })
    expect((await handlePlanRefresh(get, d)).status).toBe(405)
    expect(looked).toEqual([])
  })

  it('the switch stops it for everyone', async () => {
    await addUser(db, 'u1')
    await asOwner(db, `update private.plan_refresh_limits set enabled = false`)
    const { deps: d, looked } = deps({ u1: active(null) })
    expect((await handlePlanRefresh(req(), d)).status).toBe(503)
    expect(looked).toEqual([])
  })
})

describe('public.plan_refresh_take', () => {
  it('only server code can call it', async () => {
    await addUser(db, 'u1')
    await expect(asUser(db, 'u1', `select public.plan_refresh_take('u1')`)).rejects.toThrow()
    await expect(asUser(db, null, `select public.plan_refresh_take('u1')`)).rejects.toThrow()
  })

  it('refuses an id that is not an account and counts nothing for it', async () => {
    expect(await asService('select public.plan_refresh_take($1) as r', ['$RCAnonymousID:x'])).toEqual({
      ok: false,
      reason: 'no_user',
    })
    expect(await asOwner(db, 'select * from private.plan_refresh_counters')).toEqual([])
  })

  it('deleting the account deletes its counters', async () => {
    await addUser(db, 'u1')
    await asService('select public.plan_refresh_take($1) as r', ['u1'])
    await asOwner(db, `delete from auth."user" where id = 'u1'`)
    expect(await asOwner(db, 'select * from private.plan_refresh_counters')).toEqual([])
  })
})
