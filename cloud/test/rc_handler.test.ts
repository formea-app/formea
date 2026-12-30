import { describe, expect, it } from 'vitest'
import { handleRcWebhook, MAX_RC_BODY_BYTES, peopleIn, stateFromSubscriber, type RcDeps, type StoreState } from '../lib/rc_handler'

const SECRET = 'a'.repeat(40)

function fakes(store: Record<string, StoreState | null> = {}, opts: { failLookup?: boolean } = {}) {
  const applied: Array<[string, StoreState]> = []
  const looked: string[] = []
  const deps: RcDeps = {
    secret: SECRET,
    lookup: async (id) => {
      looked.push(id)
      if (opts.failLookup) throw new Error('down')
      return id in store ? store[id] : null
    },
    apply: async (id, state) => {
      applied.push([id, state])
      return id.startsWith('ghost') ? 'no_user' : 'applied'
    },
  }
  return { deps, applied, looked }
}

const post = (body: unknown, auth: string | null = `Bearer ${SECRET}`) =>
  new Request('https://x/api/revenuecat', {
    method: 'POST',
    headers: { 'content-type': 'application/json', ...(auth ? { authorization: auth } : {}) },
    body: typeof body === 'string' ? body : JSON.stringify(body),
  })

describe('the RevenueCat webhook', () => {
  it('refuses a missing or wrong secret without looking anyone up', async () => {
    const { deps, looked } = fakes({ u1: { plus: true, until: null } })
    expect((await handleRcWebhook(post({ event: { app_user_id: 'u1' } }, null), deps)).status).toBe(401)
    expect((await handleRcWebhook(post({ event: { app_user_id: 'u1' } }, 'Bearer nope'), deps)).status).toBe(401)
    expect(looked).toEqual([])
  })

  it('does nothing when no secret, a short one or no store key is configured', async () => {
    for (const patch of [{ secret: null }, { secret: 'short' }, { lookup: null }]) {
      const { deps } = fakes()
      expect((await handleRcWebhook(post({ event: {} }), { ...deps, ...patch })).status).toBe(503)
    }
  })

  it('never trusts the event: the plan comes from the store lookup', async () => {
    const { deps, applied } = fakes({ u1: { plus: false, until: null } })
    const forged = { event: { type: 'INITIAL_PURCHASE', app_user_id: 'u1', entitlement_ids: ['plus'], expiration_at_ms: 9e15 } }
    const res = await handleRcWebhook(post(forged), deps)
    expect(res.status).toBe(200)
    expect(applied).toEqual([['u1', { plus: false, until: null }]])
  })

  it('updates both sides of a transfer and skips anonymous store ids', async () => {
    const until = new Date(Date.now() + 86_400_000)
    const { deps, applied } = fakes({ old: { plus: false, until: null }, new: { plus: true, until } })
    const ev = { event: { type: 'TRANSFER', app_user_id: '$RCAnonymousID:abc', transferred_from: ['old'], transferred_to: ['new'] } }
    expect((await handleRcWebhook(post(ev), deps)).status).toBe(200)
    expect(applied.map(([id, s]) => [id, s.plus])).toEqual([['old', false], ['new', true]])
  })

  it('asks RevenueCat to retry when the store cannot be reached', async () => {
    const { deps, applied } = fakes({}, { failLookup: true })
    expect((await handleRcWebhook(post({ event: { app_user_id: 'u1' } }), deps)).status).toBe(503)
    expect(applied).toEqual([])
  })

  it('refuses a huge body, bad JSON and an event naming too many people', async () => {
    const { deps } = fakes()
    expect((await handleRcWebhook(post('x'.repeat(MAX_RC_BODY_BYTES + 1)), deps)).status).toBe(413)
    expect((await handleRcWebhook(post('{nope'), deps)).status).toBe(400)
    const many = { event: { app_user_id: 'a', aliases: Array.from({ length: 20 }, (_, i) => `p${i}`) } }
    expect((await handleRcWebhook(post(many), deps)).status).toBe(400)
  })

  it('answers the dashboard test event without touching anything', async () => {
    const { deps, looked } = fakes()
    const res = await handleRcWebhook(post({ event: { type: 'TEST', app_user_id: 'u1' } }), deps)
    expect(res.status).toBe(200)
    expect(looked).toEqual([])
  })

  it('counts only ids that are Formea accounts', async () => {
    const { deps } = fakes({ u1: { plus: true, until: null }, ghost1: { plus: true, until: null } })
    const res = await handleRcWebhook(post({ event: { app_user_id: 'u1', aliases: ['ghost1'] } }), deps)
    expect(await res.json()).toMatchObject({ ok: true, applied: 1 })
  })
})

describe('reading the store answer', () => {
  const now = new Date('2027-01-10T00:00:00Z')
  it('lifetime, active, expired and absent', () => {
    const sub = (ent?: unknown) => ({ subscriber: { entitlements: ent ? { plus: ent } : {} } })
    expect(stateFromSubscriber(sub({ expires_date: null }), 'plus', now)).toEqual({ plus: true, until: null })
    expect(stateFromSubscriber(sub({ expires_date: '2027-02-01T00:00:00Z' }), 'plus', now).plus).toBe(true)
    expect(stateFromSubscriber(sub({ expires_date: '2027-01-01T00:00:00Z' }), 'plus', now)).toEqual({ plus: false, until: null })
    expect(stateFromSubscriber(sub(), 'plus', now)).toEqual({ plus: false, until: null })
    expect(stateFromSubscriber(null, 'plus', now)).toEqual({ plus: false, until: null })
  })

  it('deduplicates the people an event names', () => {
    expect(peopleIn({ app_user_id: 'a', original_app_user_id: 'a', aliases: ['a', 'b', 7] })).toEqual(['a', 'b'])
  })
})
