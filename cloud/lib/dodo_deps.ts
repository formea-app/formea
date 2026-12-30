import { createClient } from '@aws-amplifygen3/backend-client-js'
import { fromNodeProviderChain } from '@aws-sdk/credential-providers'
import { RC_USER_KEY, type DodoDeps, type DodoPrice, type DodoSubscription, type DodoTake } from './dodo_handler'

export const DODO_HOSTS = {
  test: 'https://test.dodopayments.com',
  live: 'https://live.dodopayments.com',
} as const

export const DEFAULT_RETURN_URL = 'https://www.formea.io/'

const PRICE_TTL_MS = 10 * 60_000
const PRICE_FAILED_TTL_MS = 10_000
const priceCache = new Map<string, { at: number; price: Promise<DodoPrice | null>; ttl: number }>()

export function cachedPrice(id: string, read: () => Promise<DodoPrice | null>, now = Date.now()): Promise<DodoPrice | null> {
  const hit = priceCache.get(id)
  if (hit && now - hit.at < hit.ttl) return hit.price
  const entry = { at: now, price: read(), ttl: PRICE_TTL_MS }
  entry.price.catch(() => {
    entry.ttl = PRICE_FAILED_TTL_MS
  })
  priceCache.set(id, entry)
  return entry.price
}

export function dodoHost(env: string | undefined, key: string | undefined): string | null {
  if (!key || key.length < 20) return null
  if (env === 'test') return key.startsWith('dodo_test_') ? DODO_HOSTS.test : null
  if (env === 'live') return key.startsWith('dodo_test_') ? null : DODO_HOSTS.live
  return null
}

function isProductId(value: string | undefined): value is string {
  return typeof value === 'string' && /^pdt_[A-Za-z0-9]{6,64}$/.test(value)
}

function httpsUrl(value: string | undefined, fallback: string): string {
  if (!value) return fallback
  try {
    const url = new URL(value)
    return url.protocol === 'https:' ? url.toString() : fallback
  } catch {
    return fallback
  }
}

export function priceFromProduct(answer: unknown): DodoPrice | null {
  const price = (answer as { price?: Record<string, unknown> } | null)?.price
  if (!price || price.type !== 'recurring_price') return null
  const amount = price.price
  const currency = price.currency
  const interval = price.payment_frequency_interval
  const count = price.payment_frequency_count
  if (typeof amount !== 'number' || typeof currency !== 'string' || typeof interval !== 'string') return null
  return { price: amount, currency: currency.toUpperCase(), interval, count: typeof count === 'number' ? count : 1 }
}

export function dodoDepsFromEnv(env: Record<string, string | undefined> = process.env): DodoDeps {
  const backend = env.AMPLIFY_BACKEND_URL
  const publishable = env.AMPLIFY_BACKEND_PUBLISHABLE_KEY
  const key = env.DODO_API_KEY
  const host = dodoHost(env.DODO_ENV, key)
  const monthly = env.DODO_PRODUCT_MONTHLY
  const yearly = env.DODO_PRODUCT_YEARLY
  const returnUrl = httpsUrl(env.DODO_RETURN_URL, DEFAULT_RETURN_URL)
  const configured = Boolean(host && isProductId(monthly) && isProductId(yearly) && monthly !== yearly)

  const dodo = async (method: 'GET' | 'POST', path: string, body?: unknown): Promise<unknown> => {
    if (!host || !key) throw new Error('not configured')
    const answer = await fetch(`${host}${path}`, {
      method,
      headers: {
        authorization: `Bearer ${key}`,
        accept: 'application/json',
        ...(body === undefined ? {} : { 'content-type': 'application/json' }),
      },
      body: body === undefined ? undefined : JSON.stringify(body),
      cache: 'no-store',
      signal: AbortSignal.timeout(15_000),
    })
    if (!answer.ok) throw new Error(`dodo ${answer.status}`)
    return answer.json()
  }

  return {
    configured,
    products: { monthly: monthly ?? '', yearly: yearly ?? '' },
    whoAmI: async (bearer) => {
      if (!backend || !publishable) throw new Error('no backend')
      const answer = await fetch(`${backend}/rest/rpc/me`, {
        method: 'POST',
        headers: { apikey: publishable, authorization: `Bearer ${bearer}`, 'content-type': 'application/json' },
        body: '{}',
        cache: 'no-store',
        signal: AbortSignal.timeout(10_000),
      })
      if (answer.status === 401 || answer.status === 403) return null
      if (!answer.ok) throw new Error(`me ${answer.status}`)
      const id = await answer.json()
      return typeof id === 'string' && id ? id : null
    },
    take: async (userId, kind) => {
      if (!backend) throw new Error('no backend')
      const admin = createClient(backend, { awsCredentialsProvider: fromNodeProviderChain() })
      const { data, error } = await admin.rpc('dodo_take', { p_user: userId, p_kind: kind })
      if (error) throw new Error(`dodo_take: ${error.message}`)
      return data as DodoTake
    },
    price: (id) =>
      cachedPrice(id, async () => priceFromProduct(await dodo('GET', `/products/${encodeURIComponent(id)}`))),
    checkout: async ({ productId, userId, email, trialDays, language }) => {
      const answer = (await dodo('POST', '/checkouts', {
        product_cart: [{ product_id: productId, quantity: 1 }],
        metadata: { [RC_USER_KEY]: userId },
        subscription_data: { trial_period_days: trialDays },
        return_url: returnUrl,
        ...(email
          ? { customer: { email }, feature_flags: { allow_customer_editing_email: false } }
          : {}),
        ...(language ? { customization: { force_language: language } } : {}),
      })) as { checkout_url?: unknown }
      return typeof answer?.checkout_url === 'string' ? answer.checkout_url : null
    },
    customersByEmail: async (email) => {
      const answer = (await dodo('GET', `/customers?email=${encodeURIComponent(email)}&page_size=10`)) as {
        items?: { customer_id?: unknown }[]
      }
      return (answer?.items ?? []).map((c) => c?.customer_id).filter((id): id is string => typeof id === 'string')
    },
    subscriptionsOf: async (customerId) => {
      const answer = (await dodo(
        'GET',
        `/subscriptions?customer_id=${encodeURIComponent(customerId)}&page_size=100`,
      )) as { items?: { metadata?: unknown }[] }
      return (answer?.items ?? []).map(
        (s): DodoSubscription => ({
          metadata: s?.metadata && typeof s.metadata === 'object' ? (s.metadata as Record<string, unknown>) : null,
        }),
      )
    },
    portal: async (customerId, { email }) => {
      const query = new URLSearchParams({ return_url: returnUrl })
      if (email) query.set('send_email', 'true')
      const answer = (await dodo(
        'POST',
        `/customers/${encodeURIComponent(customerId)}/customer-portal/session?${query}`,
      )) as { link?: unknown }
      return typeof answer?.link === 'string' ? answer.link : null
    },
  }
}
