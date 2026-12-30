export const MAX_DODO_BODY_BYTES = 1024

export type DodoPlan = 'monthly' | 'yearly'

export const TRIAL_DAYS: Record<DodoPlan, number> = { yearly: 7, monthly: 0 }

export const RC_USER_KEY = 'revenuecat_app_user_id'

export const DEVICE_DOMAIN = 'device.formea.io'

export const MAX_PORTAL_CUSTOMERS = 5

export type DodoTake =
  | { ok: true; email: string | null; plan: string }
  | { ok: false; reason: string }

export interface DodoPrice {
  price: number
  currency: string
  interval: string
  count: number
}

export interface DodoSubscription {
  metadata: Record<string, unknown> | null
}

export interface DodoDeps {
  configured: boolean
  products: Record<DodoPlan, string>
  whoAmI: (bearer: string) => Promise<string | null>
  take: (userId: string, kind: 'offers' | 'checkout' | 'portal') => Promise<DodoTake>
  price: (id: string) => Promise<DodoPrice | null>
  checkout: (input: {
    productId: string
    userId: string
    email: string | null
    trialDays: number
    language: 'en' | 'es' | null
  }) => Promise<string | null>
  customersByEmail: (email: string) => Promise<string[]>
  subscriptionsOf: (customerId: string) => Promise<DodoSubscription[]>
  portal: (customerId: string, opts: { email: boolean }) => Promise<string | null>
}

const REASON_STATUS: Record<string, number> = {
  slow_down: 429,
  no_user: 401,
  paused: 503,
  bad_kind: 400,
}

function json(status: number, body: Record<string, unknown>): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'content-type': 'application/json', 'cache-control': 'no-store' },
  })
}

export function isDodoLink(value: unknown): value is string {
  if (typeof value !== 'string' || value.length > 2048) return false
  try {
    const url = new URL(value)
    if (url.protocol !== 'https:' || url.username || url.password || url.port) return false
    return url.hostname === 'dodopayments.com' || url.hostname.endsWith('.dodopayments.com')
  } catch {
    return false
  }
}

function decimalsOf(currency: string): number {
  try {
    return new Intl.NumberFormat('en', { style: 'currency', currency }).resolvedOptions().maximumFractionDigits ?? 2
  } catch {
    return 2
  }
}

function money(amount: number, currency: string, locale: string): string {
  return new Intl.NumberFormat(locale, { style: 'currency', currency, currencyDisplay: 'narrowSymbol' }).format(amount)
}

export function offerFrom(plan: DodoPlan, price: DodoPrice, locale: string): Record<string, unknown> | null {
  const want = plan === 'yearly' ? 'Year' : 'Month'
  if (price.interval !== want || price.count !== 1) return null
  if (!Number.isInteger(price.price) || price.price <= 0 || !/^[A-Z]{3}$/.test(price.currency)) return null
  const amount = price.price / 10 ** decimalsOf(price.currency)
  return {
    id: plan,
    kind: plan,
    price: money(amount, price.currency, locale),
    amount,
    currency: price.currency,
    trial_days: TRIAL_DAYS[plan],
    per_month: plan === 'yearly' ? money(Math.floor((amount / 12) * 100) / 100, price.currency, locale) : null,
  }
}

type Body = { action?: unknown; plan?: unknown; locale?: unknown }

async function offersAnswer(deps: DodoDeps, language: 'en' | 'es' | null): Promise<Response> {
  const locale = language === 'es' ? 'es' : 'en-US'
  const offers: Record<string, unknown>[] = []
  for (const p of ['yearly', 'monthly'] as const) {
    const price = await deps.price(deps.products[p])
    const offer = price ? offerFrom(p, price, locale) : null
    if (offer) offers.push(offer)
  }
  return json(200, { ok: true, offers })
}

export async function handleDodo(request: Request, deps: DodoDeps): Promise<Response> {
  if (request.method !== 'POST') return json(405, { error: 'method' })
  const authorization = request.headers.get('authorization')
  const bearer = /^Bearer ([A-Za-z0-9._~+/=-]{20,4096})$/.exec(authorization ?? '')?.[1]
  if (authorization !== null && !bearer) return json(401, { error: 'auth' })
  if (Number(request.headers.get('content-length') ?? '0') > MAX_DODO_BODY_BYTES) {
    return json(413, { error: 'too_large' })
  }
  const text = await request.text().catch(() => '')
  if (text.length > MAX_DODO_BODY_BYTES) return json(413, { error: 'too_large' })
  let body: Body
  try {
    const parsed: unknown = JSON.parse(text)
    if (!parsed || typeof parsed !== 'object' || Array.isArray(parsed)) return json(400, { error: 'body' })
    body = parsed as Body
  } catch {
    return json(400, { error: 'body' })
  }
  const action = body.action
  if (action !== 'offers' && action !== 'checkout' && action !== 'portal') return json(400, { error: 'action' })
  if (!bearer && action !== 'offers') return json(401, { error: 'auth' })
  const plan = body.plan === 'monthly' || body.plan === 'yearly' ? body.plan : null
  if (action === 'checkout' && !plan) return json(400, { error: 'plan' })
  const language = body.locale === 'es' ? 'es' : body.locale === 'en' ? 'en' : null
  if (!deps.configured) return json(503, { error: 'not_configured' })
  if (!bearer) {
    try {
      return await offersAnswer(deps, language)
    } catch {
      return json(503, { error: 'store_unreachable' })
    }
  }

  let uid: string | null
  try {
    uid = await deps.whoAmI(bearer)
  } catch {
    return json(503, { error: 'unavailable' })
  }
  if (!uid) return json(401, { error: 'auth' })

  let taken: DodoTake
  try {
    taken = await deps.take(uid, action)
  } catch {
    return json(503, { error: 'unavailable' })
  }
  if (!taken || taken.ok !== true) {
    const reason = taken && taken.ok === false ? taken.reason : 'unavailable'
    return json(REASON_STATUS[reason] ?? 503, { error: reason })
  }
  const email =
    typeof taken.email === 'string' && taken.email.includes('@') && !taken.email.toLowerCase().endsWith(`@${DEVICE_DOMAIN}`)
      ? taken.email
      : null

  try {
    switch (action) {
      case 'offers':
        return await offersAnswer(deps, language)
      case 'checkout': {
        if (taken.plan === 'plus') return json(409, { error: 'already_plus' })
        const url = await deps.checkout({
          productId: deps.products[plan as DodoPlan],
          userId: uid,
          email,
          trialDays: TRIAL_DAYS[plan as DodoPlan],
          language,
        })
        if (!isDodoLink(url)) return json(502, { error: 'store_answer' })
        return json(200, { ok: true, url })
      }
      case 'portal': {
        if (!email) return json(404, { error: 'no_purchase' })
        const customers = (await deps.customersByEmail(email)).slice(0, MAX_PORTAL_CUSTOMERS)
        for (const id of customers) {
          const subs = await deps.subscriptionsOf(id)
          if (subs.some((s) => s.metadata?.[RC_USER_KEY] === uid)) {
            const link = await deps.portal(id, { email: false })
            if (!isDodoLink(link)) return json(502, { error: 'store_answer' })
            return json(200, { ok: true, url: link })
          }
        }
        if (customers.length > 0) {
          await deps.portal(customers[0], { email: true })
          return json(200, { ok: true, emailed: true })
        }
        return json(404, { error: 'no_purchase' })
      }
    }
  } catch {
    return json(503, { error: 'store_unreachable' })
  }
}
