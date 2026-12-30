import type { PGlite } from '@electric-sql/pglite'
import { beforeEach, describe, expect, it } from 'vitest'
import {
  clientIpOf,
  handleFeedback,
  MAX_FEEDBACK_BODY_BYTES,
  type FeedbackDeps,
  type FeedbackRow,
  type SubmitAnswer,
} from '../lib/feedback_handler'
import { addUser, asOwner, asUser, freshDb } from './support/db'

let db: PGlite
beforeEach(async () => {
  db = await freshDb()
})

type R = Record<string, unknown>
const DEVICE = 'd'.repeat(64)

async function submit(over: Partial<FeedbackRow> = {}): Promise<R> {
  const row: FeedbackRow = {
    user: null,
    device: null,
    ip: '203.0.113.7',
    kind: 'bug',
    body: 'The pen skips on the second page.',
    appVersion: '0.1.0',
    platform: 'ios',
    locale: 'es-CO',
    ...over,
  }
  return db.transaction(async (tx) => {
    await tx.exec('set local role service_role')
    const r = await tx.query<{ r: R }>('select public.feedback_submit($1, $2, $3, $4, $5, $6, $7, $8) as r', [
      row.user,
      row.device,
      row.ip,
      row.kind,
      row.body,
      row.appVersion,
      row.platform,
      row.locale,
    ])
    return r.rows[0].r
  })
}

const count = async () => (await asOwner<{ n: number }>(db, 'select count(*)::int as n from private.feedback'))[0].n

describe('feedback in the database', () => {
  it('accepts anonymous and signed-in messages, and keeps no address', async () => {
    const uid = await addUser(db, 'u1')
    expect(await submit()).toMatchObject({ ok: true })
    expect(await submit({ user: uid, kind: 'idea', body: 'Dark paper, please.' })).toMatchObject({ ok: true })
    expect(await submit({ device: DEVICE, kind: 'other' })).toMatchObject({ ok: true })
    const rows = await asOwner<R>(db, 'select * from private.feedback order by id')
    expect(rows.map((r) => [r.kind, r.user_id, r.status])).toEqual([
      ['bug', null, 'new'],
      ['idea', 'u1', 'new'],
      ['other', null, 'new'],
    ])
    expect(JSON.stringify(rows)).not.toContain('203.0.113.7')
    const counters = await asOwner<R>(db, 'select * from private.feedback_counters')
    expect(JSON.stringify(counters)).not.toContain('203.0.113.7')
  })

  it('deleting the account deletes what it wrote', async () => {
    const uid = await addUser(db, 'u1')
    await submit({ user: uid })
    await asOwner(db, `delete from auth."user" where id = 'u1'`)
    expect(await count()).toBe(0)
  })

  it('refuses unknown kinds, empty or long text and malformed fields', async () => {
    expect(await submit({ kind: 'praise' as FeedbackRow['kind'] })).toMatchObject({ reason: 'bad_request' })
    expect(await submit({ body: '   ' })).toMatchObject({ reason: 'bad_request' })
    expect(await submit({ body: 'x'.repeat(2001) })).toMatchObject({ reason: 'bad_request' })
    expect(await submit({ body: 'é'.repeat(2000) })).toMatchObject({ ok: true })
    expect(await submit({ platform: 'amiga' as FeedbackRow['platform'] })).toMatchObject({ reason: 'bad_request' })
    expect(await submit({ locale: 'es CO' })).toMatchObject({ reason: 'bad_request' })
    expect(await submit({ appVersion: '<script>' })).toMatchObject({ reason: 'bad_request' })
    expect(await submit({ device: 'not-a-hash' })).toMatchObject({ reason: 'bad_request' })
    expect(await count()).toBe(1)
  })

  it('five an hour per person, then slow_down without writing', async () => {
    const uid = await addUser(db, 'u1')
    for (let i = 0; i < 5; i++) {
      expect(await submit({ user: uid, ip: `198.51.100.${i}` })).toMatchObject({ ok: true })
    }
    expect(await submit({ user: uid, ip: '198.51.100.99' })).toMatchObject({ ok: false, reason: 'slow_down' })
    expect(await count()).toBe(5)
    expect(await submit({ device: DEVICE, ip: '198.51.100.98' })).toMatchObject({ ok: true })
  })

  it('twenty a day per device, even across hours', async () => {
    for (let i = 0; i < 20; i++) {
      if (i % 5 === 0) await asOwner(db, `delete from private.feedback_counters where period like 'h%'`)
      expect(await submit({ device: DEVICE, ip: `198.51.100.${i}` })).toMatchObject({ ok: true })
    }
    await asOwner(db, `delete from private.feedback_counters where period like 'h%'`)
    expect(await submit({ device: DEVICE, ip: '198.51.100.99' })).toMatchObject({ reason: 'slow_down' })
    expect(await count()).toBe(20)
  })

  it('thirty a day per address, whoever sends them', async () => {
    for (let i = 0; i < 30; i++) {
      const device = i.toString(16).padStart(2, '0').repeat(32)
      expect(await submit({ device })).toMatchObject({ ok: true })
    }
    expect(await submit({ device: 'f'.repeat(64) })).toMatchObject({ reason: 'slow_down' })
    expect(await submit({ user: await addUser(db, 'u1') })).toMatchObject({ reason: 'slow_down' })
    expect(await submit({ device: 'f'.repeat(64), ip: '192.0.2.1' })).toMatchObject({ ok: true })
    expect(await count()).toBe(31)
  })

  it('an anonymous sender with no device is held by its address alone', async () => {
    for (let i = 0; i < 5; i++) expect(await submit()).toMatchObject({ ok: true })
    expect(await submit()).toMatchObject({ reason: 'slow_down' })
    const ipDay = await asOwner<{ used: number }>(
      db,
      `select used from private.feedback_counters where key like 'i:%' and period like 'd%'`,
    )
    expect(ipDay).toEqual([{ used: 5 }])
  })

  it('a global daily cap answers busy without writing, and refusals do not use it up', async () => {
    await asOwner(db, 'update private.feedback_limits set global_day = 3')
    for (let i = 0; i < 3; i++) expect(await submit({ ip: `192.0.2.${i}` })).toMatchObject({ ok: true })
    expect(await submit({ ip: '192.0.2.200' })).toMatchObject({ ok: false, reason: 'busy' })
    expect(await count()).toBe(3)

    await db.exec('delete from private.feedback; delete from private.feedback_global; delete from private.feedback_counters')
    await asOwner(db, 'update private.feedback_limits set global_day = 6')
    for (let i = 0; i < 20; i++) await submit()
    const g = await asOwner<{ used: number }>(db, 'select used from private.feedback_global')
    expect(g[0].used).toBe(5)
  })

  it('a switch stops it for everyone', async () => {
    await asOwner(db, 'update private.feedback_limits set enabled = false')
    expect(await submit()).toMatchObject({ ok: false, reason: 'paused' })
    expect(await count()).toBe(0)
  })

  it('the address salt changes every day and old counters expire', async () => {
    await submit()
    await asOwner(db, `update private.feedback_salt set day = '2000-01-01'`)
    await asOwner(db, `update private.feedback_counters set expires_at = now() - interval '1 second'`)
    await submit()
    expect(await asOwner(db, 'select day from private.feedback_salt')).toHaveLength(1)
    const keys = await asOwner<{ key: string; used: number }>(db, 'select key, used from private.feedback_counters')
    expect(keys.every((k) => k.used === 1)).toBe(true)
  })
})

describe('no client role reaches feedback', () => {
  const asAnyone = [null, 'u1'] as const

  it('cannot read, write or change the table', async () => {
    await addUser(db, 'u1')
    await submit()
    for (const uid of asAnyone) {
      await expect(asUser(db, uid, 'select * from private.feedback')).rejects.toThrow()
      await expect(
        asUser(
          db,
          uid,
          `insert into private.feedback (kind, body, app_version, platform, locale) values ('bug', 'x', '1', 'ios', 'en')`,
        ),
      ).rejects.toThrow()
      await expect(asUser(db, uid, `update private.feedback set status = 'done'`)).rejects.toThrow()
      await expect(asUser(db, uid, 'delete from private.feedback')).rejects.toThrow()
      await expect(asUser(db, uid, 'select * from private.feedback_counters')).rejects.toThrow()
    }
    expect(await count()).toBe(1)
  })

  it('cannot call the functions', async () => {
    await addUser(db, 'u1')
    for (const uid of asAnyone) {
      await expect(
        asUser(db, uid, `select public.feedback_submit(null, null, '1.1.1.1', 'bug', 'x', '1', 'ios', 'en')`),
      ).rejects.toThrow()
      await expect(asUser(db, uid, `select public.feedback_list()`)).rejects.toThrow()
      await expect(asUser(db, uid, `select public.feedback_mark(array[1]::bigint[], 'done')`)).rejects.toThrow()
    }
    expect(await count()).toBe(0)
  })

  it('the team lists and marks as service_role', async () => {
    await submit({ kind: 'idea' })
    await submit()
    const list = await db.transaction(async (tx) => {
      await tx.exec('set local role service_role')
      const l = (await tx.query<{ r: R[] }>(`select public.feedback_list('new') as r`)).rows[0].r
      await tx.query(`select public.feedback_mark($1::bigint[], 'read')`, [l.map((x) => x.id)])
      return l
    })
    expect(list.map((x) => x.kind)).toEqual(['idea', 'bug'])
    expect(list[0]).not.toHaveProperty('user_id')
    const left = await asOwner<{ n: number }>(db, `select count(*)::int as n from private.feedback where status = 'new'`)
    expect(left[0].n).toBe(0)
  })
})

describe('the feedback endpoint', () => {
  const TOKEN = 'eyJhbGciOiJFUzI1NiJ9.eyJzdWIiOiJ1MSJ9.signature-part'
  const good = { kind: 'bug', body: 'It crashed', app_version: '0.1.0', platform: 'ios', locale: 'es-CO' }

  function fakes(answer: SubmitAnswer = { ok: true, id: 1 }, who: string | null = 'u1') {
    const calls = { who: 0, rows: [] as FeedbackRow[] }
    const deps: FeedbackDeps = {
      whoAmI: async () => {
        calls.who++
        return who
      },
      submit: async (row) => {
        calls.rows.push(row)
        return answer
      },
    }
    return { deps, calls }
  }

  function post(body: unknown, headers: Record<string, string> = {}) {
    const text = typeof body === 'string' ? body : JSON.stringify(body)
    return new Request('https://formea.test/api/feedback', {
      method: 'POST',
      headers: { 'content-type': 'application/json', 'x-forwarded-for': '203.0.113.7, 10.0.0.1', ...headers },
      body: text,
    })
  }

  it('anonymous: 201, no account, the address passed on', async () => {
    const { deps, calls } = fakes()
    const res = await handleFeedback(post(good), deps)
    expect(res.status).toBe(201)
    expect(calls.who).toBe(0)
    expect(calls.rows[0]).toMatchObject({ user: null, device: null, ip: '203.0.113.7', kind: 'bug', locale: 'es-CO' })
  })

  it('signed in: the account the backend names, never a device hash', async () => {
    const { deps, calls } = fakes()
    const res = await handleFeedback(post({ ...good, device_hash: DEVICE }, { authorization: `Bearer ${TOKEN}` }), deps)
    expect(res.status).toBe(201)
    expect(calls.rows[0]).toMatchObject({ user: 'u1', device: null })
  })

  it('a token the backend refuses, or one that is not a token, is 401', async () => {
    const refused = fakes(undefined, null)
    expect((await handleFeedback(post(good, { authorization: `Bearer ${TOKEN}` }), refused.deps)).status).toBe(401)
    expect(refused.calls.rows).toHaveLength(0)
    const junk = fakes()
    expect((await handleFeedback(post(good, { authorization: 'Bearer <script>' }), junk.deps)).status).toBe(401)
    expect(junk.calls.who + junk.calls.rows.length).toBe(0)
  })

  it('an oversize body is refused before parsing, even when its length header lies', async () => {
    const { deps, calls } = fakes()
    const big = JSON.stringify({ ...good, body: 'x'.repeat(MAX_FEEDBACK_BODY_BYTES) })
    expect((await handleFeedback(post(big), deps)).status).toBe(413)
    expect((await handleFeedback(post(big, { 'content-length': '10' }), deps)).status).toBe(413)
    expect((await handleFeedback(post({ ...good, body: 'x'.repeat(2001) }), deps)).status).toBe(413)
    expect(calls.rows).toHaveLength(0)
  })

  it('bad kinds, unknown fields and missing fields are 400', async () => {
    const { deps, calls } = fakes()
    const status = async (b: unknown) => (await handleFeedback(post(b), deps)).status
    expect(await status({ ...good, kind: 'praise' })).toBe(400)
    expect(await status({ ...good, email: 'a@b.c' })).toBe(400)
    expect(await status({ ...good, user_id: 'u2' })).toBe(400)
    const { locale: _, ...noLocale } = good
    expect(await status(noLocale)).toBe(400)
    expect(await status({ ...good, body: '  ' })).toBe(400)
    expect(await status({ ...good, platform: 'amiga' })).toBe(400)
    expect(await status({ ...good, device_hash: 'abc' })).toBe(400)
    expect(await status([good])).toBe(400)
    expect(await status('not json')).toBe(400)
    expect(calls.rows).toHaveLength(0)
  })

  it('the database limits answer 429; a pause or a failure 503', async () => {
    expect((await handleFeedback(post(good), fakes({ ok: false, reason: 'slow_down' }).deps)).status).toBe(429)
    expect((await handleFeedback(post(good), fakes({ ok: false, reason: 'busy' }).deps)).status).toBe(429)
    expect((await handleFeedback(post(good), fakes({ ok: false, reason: 'paused' }).deps)).status).toBe(503)
    const failing: FeedbackDeps = {
      whoAmI: async () => 'u1',
      submit: async () => {
        throw new Error('down')
      },
    }
    expect((await handleFeedback(post(good), failing)).status).toBe(503)
    expect((await handleFeedback(new Request('https://formea.test/api/feedback'), fakes().deps)).status).toBe(405)
  })

  it('reads the address from CloudFront first', () => {
    const r = (h: Record<string, string>) => new Request('https://formea.test/', { headers: h })
    expect(clientIpOf(r({ 'cloudfront-viewer-address': '198.51.100.4:4431', 'x-forwarded-for': '1.1.1.1' }))).toBe('198.51.100.4')
    expect(clientIpOf(r({ 'cloudfront-viewer-address': '[2001:db8::1]:4431' }))).toBe('2001:db8::1')
    expect(clientIpOf(r({ 'x-forwarded-for': ' 192.0.2.9 , 10.0.0.1' }))).toBe('192.0.2.9')
    expect(clientIpOf(r({}))).toBe('unknown')
  })
})

