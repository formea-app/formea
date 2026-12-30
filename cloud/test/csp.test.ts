import { createHash } from 'node:crypto'
import { describe, expect, it } from 'vitest'
import { DEFAULT_BACKEND, bucketOrigins, contentSecurityPolicy, inlineScriptSources } from '../lib/csp'

const sha = (text: string) => `'sha256-${createHash('sha256').update(text, 'utf8').digest('base64')}'`

function directive(policy: string, name: string): string[] {
  const found = policy.split('; ').find((d) => d.startsWith(`${name} `))
  expect(found, name).toBeDefined()
  return found!.split(' ').slice(1)
}

describe('inlineScriptSources', () => {
  it('hashes the scripts a browser runs, exactly as written', () => {
    const a = "\n  window.a = 1;\n"
    const b = 'start()'
    const html = `<head><script type="application/ld+json">{"@type":"Thing"}</script></head>
<body><script>${a}</script><script src="/static/x.js" defer></script><script type="text/javascript">${b}</script>
<script>${a}</script></body>`
    expect(inlineScriptSources(html)).toEqual([sha(a), sha(b)])
  })

  it('finds none in a page with only files and data blocks', () => {
    expect(inlineScriptSources('<script src="/a.js"></script><script type="application/ld+json">{}</script>')).toEqual([])
  })
})

describe('contentSecurityPolicy', () => {
  const env = {
    AMPLIFY_BACKEND_URL: 'https://example--formea.backend.amplify.app',
    BUCKET_NAME: 'some-bucket',
    BUCKET_REGION: 'us-east-1',
  }

  it('runs only our files, WebAssembly and the hashed inline scripts', () => {
    const scripts = directive(contentSecurityPolicy(env, ["'sha256-abc='"]), 'script-src')
    expect(scripts).toEqual(["'self'", "'wasm-unsafe-eval'", "'sha256-abc='"])
    const whole = contentSecurityPolicy(env, [])
    expect(whole).not.toContain('unsafe-eval\' ')
    expect(directive(whole, 'script-src')).not.toContain("'unsafe-inline'")
    expect(directive(whole, 'script-src')).not.toContain("'unsafe-eval'")
  })

  it('lets a page talk only to the site, its own backend and its own bucket', () => {
    expect(directive(contentSecurityPolicy(env, []), 'connect-src')).toEqual([
      "'self'",
      'https://example--formea.backend.amplify.app',
      'https://some-bucket.s3.us-east-1.amazonaws.com',
      'https://some-bucket.s3.amazonaws.com',
      'blob:',
      'data:',
    ])
  })

  it('names the production backend and no bucket when the build names neither', () => {
    expect(directive(contentSecurityPolicy({}, []), 'connect-src')).toEqual(["'self'", DEFAULT_BACKEND, 'blob:', 'data:'])
    expect(directive(contentSecurityPolicy({ AMPLIFY_BACKEND_URL: 'http://plain.example' }, []), 'connect-src')).toContain(
      DEFAULT_BACKEND,
    )
  })

  it('never names a host by pattern, and nothing may frame the site', () => {
    const policy = contentSecurityPolicy(env, [])
    expect(policy).not.toContain('*')
    expect(policy).not.toMatch(/https?:(\s|;|$)/)
    expect(directive(policy, 'frame-ancestors')).toEqual(["'none'"])
    expect(directive(policy, 'object-src')).toEqual(["'none'"])
    expect(directive(policy, 'base-uri')).toEqual(["'self'"])
    expect(directive(policy, 'form-action')).toEqual(["'self'"])
    expect(directive(policy, 'default-src')).toEqual(["'self'"])
  })

  it('refuses a bucket name that could smuggle a source', () => {
    expect(bucketOrigins({ BUCKET_NAME: 'x; script-src *' })).toEqual([])
    expect(bucketOrigins({ BUCKET_NAME: 'ok-bucket', BUCKET_REGION: 'us east' })).toEqual(['https://ok-bucket.s3.amazonaws.com'])
  })

  it('lets no payment script or checkout frame in, whatever the environment says', () => {
    for (const value of [undefined, 'production', 'sandbox']) {
      const policy = contentSecurityPolicy({ ...env, PADDLE_ENV: value, DODO_ENV: 'live' }, [])
      expect(policy, String(value)).not.toContain('paddle')
      expect(policy).not.toContain('dodopayments')
      expect(policy).not.toContain('frame-src')
      expect(policy).toBe(contentSecurityPolicy(env, []))
    }
  })
})
