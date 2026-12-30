import { describe, expect, it } from 'vitest'
import { APP_SIGNIN_PATH, appSignInTarget, queryOf, queryOfSearch } from '../lib/app_signin_bridge'

const STATE = 'Zq3m0Q9WcJ4yYtq5d0gS2oE6m4Ck7VnH1rXbL8aPuNs'
const HANDLE = 'h_9f2Kq0wXyZ.abc-DEF~123'

function b64(text: string): string {
  return Buffer.from(text, 'utf8').toString('base64url')
}

function landing(extra: Record<string, string | string[]>, ret = `${APP_SIGNIN_PATH}?state=${STATE}`) {
  return queryOf({ amplifygen3_return: b64(ret), ...extra })
}

function parse(target: string | null) {
  expect(target).not.toBeNull()
  const url = new URL(target!)
  expect(url.protocol).toBe('formea:')
  expect(url.host).toBe('signin')
  return Object.fromEntries(url.searchParams)
}

describe('appSignInTarget', () => {
  it('hands a resume handle and the state to the app', () => {
    expect(parse(appSignInTarget(landing({ amplifygen3_resume: HANDLE })))).toEqual({ state: STATE, resume: HANDLE })
  })

  it('hands a code from a backend that answers with one', () => {
    expect(parse(appSignInTarget(landing({ amplifygen3_code: HANDLE })))).toEqual({ state: STATE, code: HANDLE })
  })

  it('prefers the handle when both come', () => {
    expect(parse(appSignInTarget(landing({ amplifygen3_resume: HANDLE, amplifygen3_code: 'c'.repeat(20) })))).toEqual({
      state: STATE,
      resume: HANDLE,
    })
  })

  it('hands a provider error back, so the app closes its sheet', () => {
    expect(parse(appSignInTarget(landing({ error: 'access_denied' })))).toEqual({ state: STATE, error: 'access_denied' })
  })

  it('says incomplete when nothing usable came', () => {
    expect(parse(appSignInTarget(landing({})))).toEqual({ state: STATE, error: 'incomplete' })
    expect(parse(appSignInTarget(landing({ amplifygen3_resume: 'bad handle<script>' })))).toEqual({
      state: STATE,
      error: 'incomplete',
    })
    expect(parse(appSignInTarget(landing({ error: '"><img src=x>' })))).toEqual({ state: STATE, error: 'incomplete' })
  })

  it('never passes anything else on', () => {
    const out = parse(appSignInTarget(landing({ amplifygen3_resume: HANDLE, next: 'https://evil.example', session: 'x' })))
    expect(Object.keys(out).sort()).toEqual(['resume', 'state'])
  })

  it('leaves the website alone', () => {
    expect(appSignInTarget(queryOf({}))).toBeNull()
    expect(appSignInTarget(queryOf({ amplifygen3_resume: HANDLE }))).toBeNull()
    expect(appSignInTarget(queryOf({ amplifygen3_mode: 'token', amplifygen3_resume: HANDLE }))).toBeNull()
    expect(appSignInTarget(queryOf({ amplifygen3_return: b64('/account'), amplifygen3_resume: HANDLE }))).toBeNull()
  })

  it('answers only a return path that is exactly the app sign-in', () => {
    for (const ret of [
      `/?state=${STATE}`,
      `/app/signin/x?state=${STATE}`,
      `//evil.example${APP_SIGNIN_PATH}?state=${STATE}`,
      `https://evil.example${APP_SIGNIN_PATH}?state=${STATE}`,
      `${APP_SIGNIN_PATH}#state=${STATE}`,
      APP_SIGNIN_PATH,
    ]) {
      expect(appSignInTarget(landing({ amplifygen3_resume: HANDLE }, ret)), ret).toBeNull()
    }
  })

  it('needs exactly one well-formed state', () => {
    expect(appSignInTarget(landing({ amplifygen3_resume: HANDLE }, `${APP_SIGNIN_PATH}?state=short`))).toBeNull()
    expect(
      appSignInTarget(landing({ amplifygen3_resume: HANDLE }, `${APP_SIGNIN_PATH}?state=${STATE}&state=${STATE}`)),
    ).toBeNull()
    expect(appSignInTarget(landing({ amplifygen3_resume: HANDLE }, `${APP_SIGNIN_PATH}?state=${STATE}%3C`))).toBeNull()
  })

  it('reads the landing as the backend writes it, without the token-mode marker', () => {
    const get = queryOf({ amplifygen3_return: b64(`${APP_SIGNIN_PATH}?state=${STATE}`), amplifygen3_resume: HANDLE })
    expect(parse(appSignInTarget(get))).toEqual({ state: STATE, resume: HANDLE })
  })

  it('treats a repeated query value as absent', () => {
    const ret = b64(`${APP_SIGNIN_PATH}?state=${STATE}`)
    expect(appSignInTarget(landing({ amplifygen3_return: [ret, ret], amplifygen3_resume: HANDLE }))).toBeNull()
    expect(parse(appSignInTarget(landing({ amplifygen3_resume: [HANDLE, HANDLE] })))).toEqual({
      state: STATE,
      error: 'incomplete',
    })
  })

  it('refuses a return value that is not base64url', () => {
    const get = queryOf({ amplifygen3_return: '%%%', amplifygen3_resume: HANDLE })
    expect(appSignInTarget(get)).toBeNull()
  })
})

describe('queryOfSearch', () => {
  it('reads the root landing the proxy sees', () => {
    const ret = Buffer.from(`${APP_SIGNIN_PATH}?state=${STATE}`, 'utf8').toString('base64url')
    const params = new URLSearchParams({ amplifygen3_return: ret, amplifygen3_resume: HANDLE })
    expect(parse(appSignInTarget(queryOfSearch(params)))).toEqual({ state: STATE, resume: HANDLE })
  })

  it('reads a repeated name as absent', () => {
    const params = new URLSearchParams('a=1&a=2&b=3')
    expect(queryOfSearch(params)('a')).toBeNull()
    expect(queryOfSearch(params)('b')).toBe('3')
    expect(queryOfSearch(params)('c')).toBeNull()
  })
})

describe("the web app's own sign-in landing", () => {
  const WEB_PATH = '/web/signin'

  it('is not handed to the installed app', () => {
    const ret = `${WEB_PATH}?state=${STATE}`
    expect(appSignInTarget(landing({ amplifygen3_resume: HANDLE }, ret))).toBeNull()
    expect(appSignInTarget(landing({ amplifygen3_code: HANDLE }, ret))).toBeNull()
    expect(appSignInTarget(landing({ error: 'access_denied' }, ret))).toBeNull()
  })

  it('goes on to the page with its query, while the app landing still redirects', async () => {
    const { proxy } = await import('../proxy')
    const { NextRequest } = await import('next/server')
    const at = (ret: string) =>
      new NextRequest(`https://formea.io/?amplifygen3_return=${b64(ret)}&amplifygen3_resume=${HANDLE}`)
    const web = proxy(at(`${WEB_PATH}?state=${STATE}`))
    expect(web.headers.get('x-middleware-next')).toBe('1')
    expect(web.headers.get('location')).toBeNull()
    const app = proxy(at(`${APP_SIGNIN_PATH}?state=${STATE}`))
    expect(app.status).toBe(307)
    expect(parse(app.headers.get('location'))).toEqual({ state: STATE, resume: HANDLE })
  })

  it('cannot be confused with the app path by a longer or nested path', () => {
    for (const ret of [`${APP_SIGNIN_PATH}/../web/signin?state=${STATE}`, `/web/signin${APP_SIGNIN_PATH}?state=${STATE}`]) {
      expect(appSignInTarget(landing({ amplifygen3_resume: HANDLE }, ret))).toBeNull()
    }
  })
})
