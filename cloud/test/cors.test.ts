import { readFileSync } from 'node:fs'
import path from 'node:path'
import { describe, expect, it } from 'vitest'
import { PREVIEW_BACKEND_HOST, PREVIEW_ORIGIN, PRODUCTION_ORIGINS, isPreview, originAllowed, withCors } from '../lib/cors'

const production = { AMPLIFY_BACKEND_URL: 'https://formea.backend.amplify.app', AMPLIFY_APP_URL: 'https://formea.io' }
const preview = { AMPLIFY_BACKEND_URL: `https://${PREVIEW_BACKEND_HOST}` }

function counting() {
  let calls = 0
  const handler = async (request: Request) => {
    calls++
    return Response.json({ ok: true, echo: await request.text() }, { status: 201, headers: { 'x-own': 'kept' } })
  }
  return { handler, calls: () => calls }
}

const post = (origin: string | null, body = '{"a":1}') =>
  new Request('https://site/api/ai', {
    method: 'POST',
    headers: { 'content-type': 'application/json', authorization: 'Bearer t', ...(origin === null ? {} : { origin }) },
    body,
  })

const preflight = (origin: string | null) =>
  new Request('https://site/api/ai', {
    method: 'OPTIONS',
    headers: {
      'access-control-request-method': 'POST',
      'access-control-request-headers': 'authorization,content-type',
      ...(origin === null ? {} : { origin }),
    },
  })

describe('which deployment this is', () => {
  it('knows the preview by its backend, and takes anything else for production', () => {
    expect(isPreview(preview)).toBe(true)
    expect(isPreview(production)).toBe(false)
    expect(isPreview({})).toBe(false)
    expect(isPreview({ AMPLIFY_BACKEND_URL: 'not a url' })).toBe(false)
    expect(isPreview({ AMPLIFY_BACKEND_URL: `https://${PREVIEW_BACKEND_HOST}.evil.example` })).toBe(false)
  })
})

describe('originAllowed', () => {
  it('production trusts exactly its three hosts', () => {
    for (const o of PRODUCTION_ORIGINS) expect(originAllowed(o, production)).toBe(true)
    expect(PRODUCTION_ORIGINS).toEqual(['https://formea.io', 'https://www.formea.io', 'https://formea.amplify.app'])
    for (const o of [
      PREVIEW_ORIGIN,
      'http://localhost:8787',
      'http://127.0.0.1:3000',
      'http://formea.io',
      'https://formea.io:8443',
      'https://formea.io.evil.example',
      'https://evil.formea.io',
      'https://xformea.io',
      'https://FORMEA.io',
      'https://formea.io/',
      'null',
      '',
      '*',
    ]) {
      expect(originAllowed(o, production), o).toBe(false)
    }
  })

  it('the preview trusts its own site and a developer\'s localhost, not production\'s hosts', () => {
    expect(originAllowed(PREVIEW_ORIGIN, preview)).toBe(true)
    expect(originAllowed('http://localhost:8787', preview)).toBe(true)
    expect(originAllowed('http://127.0.0.1:50123', preview)).toBe(true)
    for (const o of [
      'https://formea.io',
      'https://localhost:8787',
      'http://localhost',
      'http://localhost:8787.evil.example',
      'http://localhost.evil.example:8787',
      'http://evil.example:8787',
      'http://192.168.1.10:8787',
      'https://other--formea.amplify.app',
      'null',
    ]) {
      expect(originAllowed(o, preview), o).toBe(false)
    }
  })

  it('an environment that says nothing is production: no localhost', () => {
    expect(originAllowed('http://localhost:8787', {})).toBe(false)
    expect(originAllowed('https://formea.io', {})).toBe(true)
  })
})

describe('withCors', () => {
  it('leaves a request without Origin (the apps, the webhook) exactly as it was', async () => {
    const { handler, calls } = counting()
    const bare = await handler(post(null))
    const wrapped = await withCors(handler, production).POST(post(null))
    expect(calls()).toBe(2)
    expect(wrapped.status).toBe(bare.status)
    expect([...wrapped.headers]).toEqual([...bare.headers])
    expect(await wrapped.text()).toBe(await bare.text())
    expect(wrapped.headers.get('access-control-allow-origin')).toBeNull()
    expect(wrapped.headers.get('vary')).toBeNull()
  })

  it('answers an allowed page with its own origin, never a wildcard or credentials', async () => {
    const { handler } = counting()
    const res = await withCors(handler, production).POST(post('https://formea.io'))
    expect(res.status).toBe(201)
    expect(res.headers.get('access-control-allow-origin')).toBe('https://formea.io')
    expect(res.headers.get('access-control-allow-credentials')).toBeNull()
    expect(res.headers.get('vary')).toContain('Origin')
    expect(res.headers.get('x-own')).toBe('kept')
    expect(await res.json()).toEqual({ ok: true, echo: '{"a":1}' })
  })

  it('refuses any other page before the handler runs', async () => {
    const { handler, calls } = counting()
    const route = withCors(handler, production)
    for (const origin of ['https://evil.example', 'null', PREVIEW_ORIGIN, 'http://localhost:8787']) {
      const res = await route.POST(post(origin))
      expect(res.status, origin).toBe(403)
      expect(await res.json()).toEqual({ error: 'origin' })
      expect(res.headers.get('access-control-allow-origin')).toBeNull()
    }
    expect(calls()).toBe(0)
  })

  it('answers the preflight of an allowed page with the two headers the app sends', async () => {
    const { handler, calls } = counting()
    const res = await withCors(handler, preview).OPTIONS(preflight('http://localhost:8787'))
    expect(res.status).toBe(204)
    expect(res.headers.get('access-control-allow-origin')).toBe('http://localhost:8787')
    expect(res.headers.get('access-control-allow-methods')).toBe('POST')
    expect(res.headers.get('access-control-allow-headers')).toBe('authorization, content-type')
    expect(res.headers.get('access-control-allow-credentials')).toBeNull()
    expect(res.headers.get('vary')).toContain('Origin')
    expect(calls()).toBe(0)
  })

  it('gives no preflight to a page outside the list, or to nobody', async () => {
    const { handler } = counting()
    const route = withCors(handler, production)
    for (const origin of ['https://evil.example', 'http://localhost:8787', null]) {
      const res = await route.OPTIONS(preflight(origin))
      expect(res.status).toBe(403)
      expect(res.headers.get('access-control-allow-origin')).toBeNull()
      expect(res.headers.get('access-control-allow-methods')).toBeNull()
    }
  })
})

describe('the routes', () => {
  it('every route a page calls goes through withCors, and the store webhook does not', async () => {
    const { readFileSync } = await import('node:fs')
    const read = (p: string) => readFileSync(new URL(`../app/api/${p}/route.ts`, import.meta.url), 'utf8')
    for (const p of ['ai', 'assets', 'feedback', 'plan/refresh', 'boards/delete', 'account/delete']) {
      expect(read(p), p).toMatch(/export const \{ POST, OPTIONS \} = withCors\(/)
    }
    expect(read('revenuecat')).not.toContain('withCors')
    expect(read('revenuecat')).not.toContain('OPTIONS')
  })
})

describe('the bucket CORS rules', () => {
  type Rule = { AllowedOrigins: string[]; AllowedMethods: string[]; AllowedHeaders: string[] }
  const rules = (name: string): Rule[] =>
    JSON.parse(readFileSync(path.join(__dirname, '..', 's3', name), 'utf8')).CORSRules

  it('name exactly the origins the API trusts, per environment', () => {
    expect(rules('cors.production.json').flatMap((r) => r.AllowedOrigins).sort()).toEqual([...PRODUCTION_ORIGINS].sort())
    expect(rules('cors.preview.json').flatMap((r) => r.AllowedOrigins)).toEqual([PREVIEW_ORIGIN])
  })

  it('allow only the two methods and the two headers a signed link uses', () => {
    for (const file of ['cors.production.json', 'cors.preview.json']) {
      for (const rule of rules(file)) {
        expect(rule.AllowedMethods.sort()).toEqual(['GET', 'PUT'])
        expect(rule.AllowedHeaders.sort()).toEqual(['content-type', 'x-amz-checksum-sha256'])
        expect(rule.AllowedOrigins.some((o) => o.includes('*'))).toBe(false)
      }
    }
  })
})
