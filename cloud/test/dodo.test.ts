import type { PGlite } from '@electric-sql/pglite'
import { beforeEach, describe, expect, it } from 'vitest'
import {
  handleDodo,
  isDodoLink,
  MAX_DODO_BODY_BYTES,
  offerFrom,
  RC_USER_KEY,
  type DodoDeps,
  type DodoPrice,
  type DodoSubscription,
  type DodoTake,
} from '../lib/dodo_handler'
import { cachedPrice, DODO_HOSTS, dodoDepsFromEnv, dodoHost, priceFromProduct } from '../lib/dodo_deps'
import { addUser, asOwner, asUser, freshDb } from './support/db'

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

const YEAR: DodoPrice = { price: 3999, currency: 'USD', interval: 'Year', count: 1 }
const MONTH: DodoPrice = { price: 699, currency: 'USD', interval: 'Month', count: 1 }

type Fake = {
  prices?: Record<string, DodoPrice | null>
  checkoutUrl?: string | null
  customers?: Record<string, string[]>
  subs?: Record<string, DodoSubscription[]>
  portalLink?: string | null
  down?: boolean
  configured?: boolean
}

function deps(fake: Fake = {}) {
  const calls: { kind: string; arg: unknown }[] = []
  const hit = (kind: string, arg: unknown) => {
    calls.push({ kind, arg })
    if (fake.down) throw new Error('down')
  }
  const d: DodoDeps = {
    configured: fake.configured ?? true,
    products: { monthly: 'pdt_month00001', yearly: 'pdt_year000001' },
    whoAmI: async (bearer) => TOKENS[bearer] ?? null,
    take: (uid, kind) => asService<DodoTake>('select public.dodo_take($1, $2) as r', [uid, kind]),
    price: async (id) => {
      hit('price', id)
      const prices = fake.prices ?? { pdt_year000001: YEAR, pdt_month00001: MONTH }
      return prices[id] ?? null
    },
    checkout: async (input) => {
      hit('checkout', input)
      return fake.checkoutUrl === undefined ? 'https://test.checkout.dodopayments.com/session/cks_1' : fake.checkoutUrl
    },
    customersByEmail: async (email) => {
      hit('customers', email)
      return fake.customers?.[email] ?? []
    },
    subscriptionsOf: async (id) => {
      hit('subs', id)
      return fake.subs?.[id] ?? []
    },
    portal: async (id, opts) => {
      hit('portal', { id, ...opts })
      return fake.portalLink === undefined ? 'https://customer.dodopayments.com/session/abc' : fake.portalLink
    },
  }
  return { deps: d, calls }
}

const req = (body: unknown, token: string | null = 'token-of-u1-xxxxxxxxxxxxxxxx', method = 'POST') =>
  new Request('https://x/api/plan/dodo', {
    method,
    headers: { 'content-type': 'application/json', ...(token ? { authorization: `Bearer ${token}` } : {}) },
    body: method === 'GET' ? undefined : typeof body === 'string' ? body : JSON.stringify(body),
  })

const run = async (body: unknown, d: DodoDeps, token?: string | null) => {
  const res = await handleDodo(req(body, token === undefined ? 'token-of-u1-xxxxxxxxxxxxxxxx' : token), d)
  return { status: res.status, body: (await res.json()) as Record<string, unknown> }
}

const grantPlus = (uid: string) =>
  asService('select public.rc_apply($1, true, $2) as r', [uid, new Date(Date.now() + 86_400_000).toISOString()])

describe('the walls before Dodo is called', () => {
  it('refuses a method, a missing or forged token, a large or malformed body', async () => {
    await addUser(db, 'u1')
    const { deps: d, calls } = deps()
    expect((await handleDodo(req(null, 'token-of-u1-xxxxxxxxxxxxxxxx', 'GET'), d)).status).toBe(405)
    expect((await run({ action: 'checkout', plan: 'yearly' }, d, null)).status).toBe(401)
    expect((await run({ action: 'portal' }, d, null)).status).toBe(401)
    expect((await run({ action: 'offers' }, d, 'short')).status).toBe(401)
    expect((await run({ action: 'offers' }, d, 'forged-token-xxxxxxxxxxxxxxxxxx')).status).toBe(401)
    expect((await run('x'.repeat(MAX_DODO_BODY_BYTES + 1), d)).status).toBe(413)
    expect((await run('not json', d)).status).toBe(400)
    expect((await run('[1]', d)).status).toBe(400)
    expect((await run({ action: 'refund' }, d)).body).toEqual({ error: 'action' })
    expect((await run({ action: 'checkout' }, d)).body).toEqual({ error: 'plan' })
    expect((await run({ action: 'checkout', plan: 'lifetime' }, d)).body).toEqual({ error: 'plan' })
    expect(calls).toEqual([])
  })

  it('answers 503 not_configured without a key or products, and never calls Dodo', async () => {
    await addUser(db, 'u1')
    const { deps: d, calls } = deps({ configured: false })
    expect(await run({ action: 'offers' }, d)).toEqual({ status: 503, body: { error: 'not_configured' } })
    expect(calls).toEqual([])
  })

  it('gives the prices, and only them, to somebody who has not signed in', async () => {
    const { deps: d, calls } = deps()
    const { status, body } = await run({ action: 'offers', locale: 'es' }, d, null)
    expect(status).toBe(200)
    expect((body.offers as { id: string }[]).map((o) => o.id)).toEqual(['yearly', 'monthly'])
    expect(new Set(calls.map((c) => c.kind))).toEqual(new Set(['price']))
    expect(await asOwner(db, 'select * from private.dodo_counters')).toEqual([])
    expect(await run({ action: 'offers' }, deps({ down: true }).deps, null)).toEqual({ status: 503, body: { error: 'store_unreachable' } })
    expect(await run({ action: 'offers' }, deps({ configured: false }).deps, null)).toEqual({ status: 503, body: { error: 'not_configured' } })
  })

  it('reads a price once for everybody, and a failed one again only after a moment', async () => {
    let reads = 0
    const ok = async () => (reads++, YEAR)
    expect(await Promise.all([cachedPrice('pdt_a', ok, 0), cachedPrice('pdt_a', ok, 1)])).toEqual([YEAR, YEAR])
    expect(await cachedPrice('pdt_a', ok, 599_999)).toEqual(YEAR)
    expect(reads).toBe(1)
    await cachedPrice('pdt_a', ok, 600_000)
    expect(reads).toBe(2)
    const bad = async () => (reads++, Promise.reject(new Error('down')))
    await expect(cachedPrice('pdt_b', bad, 0)).rejects.toThrow()
    await expect(cachedPrice('pdt_b', bad, 9_000)).rejects.toThrow()
    expect(reads).toBe(3)
    expect(await cachedPrice('pdt_b', ok, 10_000)).toEqual(YEAR)
  })

  it('limits each person per minute, before Dodo is called', async () => {
    await addUser(db, 'u1')
    await addUser(db, 'u2')
    const { deps: d, calls } = deps()
    for (let i = 0; i < 6; i++) expect((await run({ action: 'offers' }, d)).status).toBe(200)
    const before = calls.length
    expect(await run({ action: 'offers' }, d)).toEqual({ status: 429, body: { error: 'slow_down' } })
    expect(calls.length).toBe(before)
    expect((await run({ action: 'checkout', plan: 'yearly' }, d)).status).toBe(200)
    expect((await run({ action: 'offers' }, d, 'token-of-u2-xxxxxxxxxxxxxxxx')).status).toBe(200)
  })

  it('stops for everyone with the switch', async () => {
    await addUser(db, 'u1')
    await asOwner(db, 'update private.dodo_limits set enabled = false')
    const { deps: d, calls } = deps()
    expect(await run({ action: 'checkout', plan: 'monthly' }, d)).toEqual({ status: 503, body: { error: 'paused' } })
    expect(calls).toEqual([])
  })

  it('is service_role only: an app cannot count, read addresses or change the limits', async () => {
    await addUser(db, 'u1')
    await expect(asUser(db, 'u1', `select public.dodo_take('u1', 'offers')`)).rejects.toThrow()
    await expect(asUser(db, 'u1', 'select * from private.dodo_counters')).rejects.toThrow()
    await expect(asUser(db, 'u1', 'update private.dodo_limits set per_day = 1000')).rejects.toThrow()
    expect(await asService('select public.dodo_take($1, $2) as r', ['u1', 'refund'])).toEqual({ ok: false, reason: 'bad_kind' })
    expect(await asService('select public.dodo_take($1, $2) as r', ['nobody', 'offers'])).toEqual({ ok: false, reason: 'no_user' })
  })

  it('forgets a deleted account’s counters', async () => {
    await addUser(db, 'u1')
    await run({ action: 'offers' }, deps().deps)
    await asOwner(db, `delete from auth."user" where id = 'u1'`)
    expect(await asOwner(db, 'select count(*)::int as n from private.dodo_counters')).toEqual([{ n: 0 }])
  })
})

describe('offers', () => {
  it('words both prices for the buyer, yearly first, with its trial and monthly cost', async () => {
    await addUser(db, 'u1')
    const { body } = await run({ action: 'offers', locale: 'en' }, deps().deps)
    expect(body).toEqual({
      ok: true,
      offers: [
        { id: 'yearly', kind: 'yearly', price: '$39.99', amount: 39.99, currency: 'USD', trial_days: 7, per_month: '$3.33' },
        { id: 'monthly', kind: 'monthly', price: '$6.99', amount: 6.99, currency: 'USD', trial_days: 0, per_month: null },
      ],
    })
  })

  it('leaves out a product whose price is not the plan’s kind', async () => {
    await addUser(db, 'u1')
    const { body } = await run(
      { action: 'offers' },
      deps({ prices: { pdt_year000001: { ...YEAR, interval: 'Month' }, pdt_month00001: null } }).deps,
    )
    expect(body).toEqual({ ok: true, offers: [] })
  })

  it('counts a currency with no cents in whole units', () => {
    expect(offerFrom('monthly', { price: 1000, currency: 'JPY', interval: 'Month', count: 1 }, 'en-US')).toMatchObject({
      amount: 1000,
      price: '¥1,000',
    })
    expect(offerFrom('yearly', { ...YEAR, count: 2 }, 'en-US')).toBeNull()
    expect(offerFrom('yearly', { ...YEAR, price: -1 }, 'en-US')).toBeNull()
  })

  it('answers 503 when Dodo cannot be asked', async () => {
    await addUser(db, 'u1')
    expect(await run({ action: 'offers' }, deps({ down: true }).deps)).toEqual({
      status: 503,
      body: { error: 'store_unreachable' },
    })
  })
})

describe('checkout', () => {
  it('opens a session for the caller’s own account, with the server’s product and trial', async () => {
    await addUser(db, 'u1')
    const { deps: d, calls } = deps()
    const res = await run({ action: 'checkout', plan: 'yearly', locale: 'es', userId: 'u2', product: 'pdt_cheap' }, d)
    expect(res).toEqual({ status: 200, body: { ok: true, url: 'https://test.checkout.dodopayments.com/session/cks_1' } })
    expect(calls).toEqual([
      {
        kind: 'checkout',
        arg: { productId: 'pdt_year000001', userId: 'u1', email: 'u1@example.test', trialDays: 7, language: 'es' },
      },
    ])
  })

  it('opens the monthly plan without a trial', async () => {
    await addUser(db, 'u1')
    const { deps: d, calls } = deps()
    await run({ action: 'checkout', plan: 'monthly' }, d)
    expect(calls[0].arg).toMatchObject({ productId: 'pdt_month00001', trialDays: 0, language: null })
  })

  it('does not hand over a device account’s address, which has no mailbox', async () => {
    await addUser(db, 'u1')
    await asOwner(db, `update auth."user" set email = 'd-123@device.formea.io' where id = 'u1'`)
    const { deps: d, calls } = deps()
    await run({ action: 'checkout', plan: 'monthly' }, d)
    expect(calls[0].arg).toMatchObject({ email: null })
  })

  it('refuses someone who already has Formea+', async () => {
    await addUser(db, 'u1')
    await grantPlus('u1')
    const { deps: d, calls } = deps()
    expect(await run({ action: 'checkout', plan: 'yearly' }, d)).toEqual({ status: 409, body: { error: 'already_plus' } })
    expect(calls).toEqual([])
  })

  it('never hands over a link that is not Dodo’s', async () => {
    await addUser(db, 'u1')
    for (const url of ['http://checkout.dodopayments.com/x', 'https://evil.example/x', 'https://dodopayments.com.evil.io/', null]) {
      expect((await run({ action: 'checkout', plan: 'yearly' }, deps({ checkoutUrl: url }).deps)).body).toEqual({
        error: 'store_answer',
      })
    }
  })

  it('answers 503 when Dodo refuses', async () => {
    await addUser(db, 'u1')
    expect((await run({ action: 'checkout', plan: 'yearly' }, deps({ down: true }).deps)).body).toEqual({
      error: 'store_unreachable',
    })
  })
})

describe('portal', () => {
  it('links the customer whose subscription was bought for this account', async () => {
    await addUser(db, 'u1')
    const { deps: d, calls } = deps({
      customers: { 'u1@example.test': ['cus_other', 'cus_mine'] },
      subs: { cus_other: [{ metadata: { [RC_USER_KEY]: 'u2' } }], cus_mine: [{ metadata: { [RC_USER_KEY]: 'u1' } }] },
    })
    expect(await run({ action: 'portal' }, d)).toEqual({
      status: 200,
      body: { ok: true, url: 'https://customer.dodopayments.com/session/abc' },
    })
    expect(calls.at(-1)).toEqual({ kind: 'portal', arg: { id: 'cus_mine', email: false } })
  })

  it('has Dodo email the link when the address matches but no purchase proves it', async () => {
    await addUser(db, 'u1')
    const { deps: d, calls } = deps({
      customers: { 'u1@example.test': ['cus_x'] },
      subs: { cus_x: [{ metadata: { [RC_USER_KEY]: 'u2' } }, { metadata: null }] },
    })
    expect(await run({ action: 'portal' }, d)).toEqual({ status: 200, body: { ok: true, emailed: true } })
    expect(calls.at(-1)).toEqual({ kind: 'portal', arg: { id: 'cus_x', email: true } })
  })

  it('answers no_purchase without a customer or without a real address', async () => {
    await addUser(db, 'u1')
    expect(await run({ action: 'portal' }, deps().deps)).toEqual({ status: 404, body: { error: 'no_purchase' } })
    await asOwner(db, `update auth."user" set email = 'd-1@device.formea.io' where id = 'u1'`)
    const { deps: d, calls } = deps({ customers: { 'd-1@device.formea.io': ['cus_x'] } })
    expect(await run({ action: 'portal' }, d)).toEqual({ status: 404, body: { error: 'no_purchase' } })
    expect(calls).toEqual([])
  })

  it('answers 503 when Dodo cannot be asked, and 502 for a link that is not Dodo’s', async () => {
    await addUser(db, 'u1')
    expect((await run({ action: 'portal' }, deps({ customers: { 'u1@example.test': ['c'] }, down: true }).deps)).status).toBe(503)
    const bad = deps({
      customers: { 'u1@example.test': ['c'] },
      subs: { c: [{ metadata: { [RC_USER_KEY]: 'u1' } }] },
      portalLink: 'https://phish.example/portal',
    })
    expect((await run({ action: 'portal' }, bad.deps)).status).toBe(502)
  })
})

describe('configuration', () => {
  it('pairs the key with its mode, so a key never calls the other mode', () => {
    const live = 'dodo_live_' + 'k'.repeat(30)
    const test = 'dodo_test_' + 'k'.repeat(30)
    expect(dodoHost('test', test)).toBe(DODO_HOSTS.test)
    expect(dodoHost('live', live)).toBe(DODO_HOSTS.live)
    expect(dodoHost('live', test)).toBeNull()
    expect(dodoHost('test', live)).toBeNull()
    expect(dodoHost(undefined, test)).toBeNull()
    expect(dodoHost('test', 'short')).toBeNull()
  })

  it('is not configured without both products, or with the same one twice', () => {
    const base = { DODO_ENV: 'test', DODO_API_KEY: 'dodo_test_' + 'k'.repeat(30) }
    expect(dodoDepsFromEnv(base).configured).toBe(false)
    expect(dodoDepsFromEnv({ ...base, DODO_PRODUCT_MONTHLY: 'pdt_aaaaaaaa', DODO_PRODUCT_YEARLY: 'pdt_aaaaaaaa' }).configured).toBe(false)
    expect(dodoDepsFromEnv({ ...base, DODO_PRODUCT_MONTHLY: 'pdt_aaaaaaaa', DODO_PRODUCT_YEARLY: 'pdt_bbbbbbbb' }).configured).toBe(true)
    expect(dodoDepsFromEnv({ DODO_PRODUCT_MONTHLY: 'pdt_aaaaaaaa', DODO_PRODUCT_YEARLY: 'pdt_bbbbbbbb' }).configured).toBe(false)
  })

  it('reads only a recurring price out of a product', () => {
    expect(
      priceFromProduct({
        price: { type: 'recurring_price', price: 3999, currency: 'usd', payment_frequency_interval: 'Year', payment_frequency_count: 1 },
      }),
    ).toEqual(YEAR)
    expect(priceFromProduct({ price: { type: 'one_time_price', price: 100, currency: 'USD' } })).toBeNull()
    expect(priceFromProduct(null)).toBeNull()
  })

  it('knows Dodo’s links from look-alikes', () => {
    expect(isDodoLink('https://checkout.dodopayments.com/buy/x')).toBe(true)
    expect(isDodoLink('https://dodopayments.com/x')).toBe(true)
    expect(isDodoLink('https://user:pw@checkout.dodopayments.com/')).toBe(false)
    expect(isDodoLink('https://checkout.dodopayments.com:8443/')).toBe(false)
    expect(isDodoLink('https://notdodopayments.com/')).toBe(false)
    expect(isDodoLink('javascript:alert(1)')).toBe(false)
  })
})
