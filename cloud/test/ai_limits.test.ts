import { beforeEach, describe, expect, it } from 'vitest'
import type { PGlite } from '@electric-sql/pglite'
import { addUser, asOwner, asUser, freshDb, take } from './support/db'

let db: PGlite

beforeEach(async () => {
  db = await freshDb()
  await asOwner(db, 'update private.ai_limits set per_minute = 1000')
})

async function setPlan(uid: string, plan: 'free' | 'plus') {
  await asOwner(db, 'insert into public.entitlements(user_id, plan) values ($1, $2) on conflict (user_id) do update set plan = excluded.plan', [uid, plan])
}

describe('who may call', () => {
  it('refuses a caller who is not signed in', async () => {
    await expect(take(db, null)).rejects.toThrow()
  })

  it('refuses an unknown kind of action without spending anything', async () => {
    const uid = await addUser(db, 'u1')
    expect(await take(db, uid, 'drop table')).toMatchObject({ ok: false, reason: 'bad_kind' })
    const [left] = await asUser<{ r: { used: number } }>(db, uid, 'select public.ai_allowance() as r')
    expect(left.r.used).toBe(0)
  })
})

describe('the free plan', () => {
  it('has no AI: every action answers needs_plus and spends nothing', async () => {
    const uid = await addUser(db, 'u1')
    for (let i = 0; i < 3; i++) expect(await take(db, uid)).toMatchObject({ ok: false, reason: 'needs_plus' })
    const [left] = await asUser<{ r: { used: number; allowance: number } }>(db, uid, 'select public.ai_allowance() as r')
    expect(left.r).toMatchObject({ used: 0, allowance: 0 })
    const [g] = await asOwner<{ n: number }>(db, 'select coalesce(sum(used), 0)::int as n from private.ai_global')
    expect(g.n).toBe(0)
  })

  it('a trial dial, if switched on, gives exactly that many and then stops', async () => {
    await asOwner(db, 'update private.ai_limits set free_lifetime = 5')
    const uid = await addUser(db, 'u1')
    for (let i = 0; i < 5; i++) expect(await take(db, uid)).toMatchObject({ ok: true })
    expect(await take(db, uid)).toMatchObject({ ok: false, reason: 'limit_reached' })
    expect(await take(db, uid)).toMatchObject({ ok: false, reason: 'limit_reached' })
  })
})

describe('Formea+', () => {
  it('gives the monthly allowance and then stops', async () => {
    const uid = await addUser(db, 'u1')
    await setPlan(uid, 'plus')
    await asOwner(db, 'update private.ai_limits set plus_month = 3')
    for (let i = 0; i < 3; i++) expect(await take(db, uid)).toMatchObject({ ok: true, plan: 'plus' })
    expect(await take(db, uid)).toMatchObject({ ok: false, reason: 'limit_reached' })
  })

  it('answers with room for a drawn picture', async () => {
    const uid = await addUser(db, 'u1')
    await setPlan(uid, 'plus')
    expect(await take(db, uid)).toMatchObject({ ok: true, max_output_tokens: 8000 })
  })
})

describe('shapes made with the AI', () => {
  it('come out of the same monthly allowance as every other action', async () => {
    const uid = await addUser(db, 'u1')
    await setPlan(uid, 'plus')
    await asOwner(db, 'update private.ai_limits set plus_month = 3')
    expect(await take(db, uid, 'shape')).toMatchObject({ ok: true, remaining: 2 })
    expect(await take(db, uid, 'create')).toMatchObject({ ok: true, remaining: 1 })
    expect(await take(db, uid, 'shape')).toMatchObject({ ok: true, remaining: 0 })
    expect(await take(db, uid, 'shape')).toMatchObject({ ok: false, reason: 'limit_reached' })
    const kinds = await asOwner<{ kind: string }>(db, 'select kind from private.ai_calls order by id')
    expect(kinds.map((k) => k.kind)).toEqual(['shape', 'create', 'shape'])
  })

  it('are Formea+ only, like the rest of the AI', async () => {
    const uid = await addUser(db, 'u1')
    expect(await take(db, uid, 'shape')).toMatchObject({ ok: false, reason: 'needs_plus' })
  })
})

describe('a person cannot raise their own limits', () => {
  it('cannot give themselves Formea+', async () => {
    const uid = await addUser(db, 'u1')
    await expect(asUser(db, uid, `insert into public.entitlements(user_id, plan) values ('u1', 'plus')`)).rejects.toThrow()
    await setPlan(uid, 'free')
    await expect(asUser(db, uid, `update public.entitlements set plan = 'plus'`)).rejects.toThrow()
  })

  it('cannot read or write the counters or the limits', async () => {
    const uid = await addUser(db, 'u1')
    for (const sql of [
      'select * from private.ai_usage',
      'update private.ai_usage set used = 0',
      'select * from private.ai_limits',
      'update private.ai_limits set free_lifetime = 1000000',
      'update private.ai_global set used = 0',
      'delete from private.ai_rate',
    ]) {
      await expect(asUser(db, uid, sql), sql).rejects.toThrow()
    }
  })

  it('sees only their own plan', async () => {
    const a = await addUser(db, 'a')
    const b = await addUser(db, 'b')
    await setPlan(a, 'plus')
    await setPlan(b, 'free')
    const rows = await asUser<{ user_id: string }>(db, a, 'select user_id from public.entitlements')
    expect(rows.map((r) => r.user_id)).toEqual(['a'])
  })

  it('cannot report the cost of someone else’s action, or report twice', async () => {
    const a = await addUser(db, 'a')
    const b = await addUser(db, 'b')
    await setPlan(a, 'plus')
    const taken = await take(db, a)
    const id = taken.id as number
    const [other] = await asUser<{ r: boolean | null }>(db, b, 'select public.ai_report($1, 1, 1) as r', [id])
    expect(other.r).toBeNull()
    const [first] = await asUser<{ r: boolean | null }>(db, a, 'select public.ai_report($1, 900, 300) as r', [id])
    expect(first.r).toBe(true)
    const [second] = await asUser<{ r: boolean | null }>(db, a, 'select public.ai_report($1, 0, 0) as r', [id])
    expect(second.r).toBeNull()
    const [row] = await asOwner<{ input_tokens: number }>(db, 'select input_tokens from private.ai_calls where id = $1', [id])
    expect(row.input_tokens).toBe(900)
  })

  it('anonymous visitors cannot call any AI function', async () => {
    for (const sql of ['select public.ai_take($$create$$)', 'select public.ai_allowance()', 'select public.ai_report(1, 1, 1)']) {
      await expect(asUser(db, null, sql), sql).rejects.toThrow()
    }
  })
})

describe('the per-minute rate', () => {
  it('stops a burst, and refused calls still count', async () => {
    const uid = await addUser(db, 'u1')
    await setPlan(uid, 'plus')
    await asOwner(db, 'update private.ai_limits set per_minute = 6')
    for (let i = 0; i < 6; i++) expect(await take(db, uid)).toMatchObject({ ok: true })
    for (let i = 0; i < 20; i++) expect(await take(db, uid)).toMatchObject({ ok: false, reason: 'slow_down' })
    const [used] = await asOwner<{ used: number }>(db, `select used from private.ai_usage where user_id = 'u1'`)
    expect(used.used).toBe(6)
  })

  it('opens again after the minute', async () => {
    const uid = await addUser(db, 'u1')
    await setPlan(uid, 'plus')
    await asOwner(db, 'update private.ai_limits set per_minute = 1')
    expect(await take(db, uid)).toMatchObject({ ok: true })
    expect(await take(db, uid)).toMatchObject({ ok: false, reason: 'slow_down' })
    await asOwner(db, `update private.ai_rate set window_start = now() - interval '61 seconds'`)
    expect(await take(db, uid)).toMatchObject({ ok: true })
  })
})

describe('everyone together', () => {
  it('a crowd of new accounts cannot pass the global daily cap', async () => {
    await asOwner(db, 'update private.ai_limits set free_lifetime = 5, global_day = 12, global_month = 1000')
    let granted = 0
    for (let i = 0; i < 10; i++) {
      const uid = await addUser(db, `bot${i}`)
      for (let j = 0; j < 5; j++) if ((await take(db, uid)).ok) granted++
    }
    expect(granted).toBe(12)
  })

  it('the global monthly cap holds even when the daily one has room', async () => {
    await asOwner(db, 'update private.ai_limits set free_lifetime = 5, global_day = 1000, global_month = 7')
    let granted = 0
    for (let i = 0; i < 4; i++) {
      const uid = await addUser(db, `bot${i}`)
      for (let j = 0; j < 5; j++) if ((await take(db, uid)).ok) granted++
    }
    expect(granted).toBe(7)
    const anyone = await addUser(db, 'late')
    expect(await take(db, anyone)).toMatchObject({ ok: false, reason: 'busy' })
  })

  it('the switch pauses the AI for everyone at once', async () => {
    const uid = await addUser(db, 'u1')
    await setPlan(uid, 'plus')
    await asOwner(db, 'update private.ai_limits set enabled = false')
    expect(await take(db, uid)).toMatchObject({ ok: false, reason: 'paused' })
    const [used] = await asOwner<{ n: number }>(db, 'select count(*)::int as n from private.ai_calls')
    expect(used.n).toBe(0)
  })
})

describe('deleting an account', () => {
  it('removes its plan, counters and call log', async () => {
    const uid = await addUser(db, 'u1')
    await setPlan(uid, 'plus')
    await take(db, uid)
    await asOwner(db, `delete from auth."user" where id = 'u1'`)
    for (const table of ['public.entitlements', 'private.ai_usage', 'private.ai_rate', 'private.ai_calls']) {
      const [row] = await asOwner<{ n: number }>(db, `select count(*)::int as n from ${table}`)
      expect(row.n, table).toBe(0)
    }
  })
})
