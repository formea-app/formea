export const APP_SIGNIN_PATH = '/app/signin'

export const APP_SIGNIN_TARGET = 'formea://signin'

const STATE = /^[A-Za-z0-9_-]{32,128}$/
const HANDLE = /^[A-Za-z0-9._~-]{8,512}$/
const ERROR = /^[A-Za-z0-9_.-]{1,64}$/

type Query = (name: string) => string | null

function decodeBase64Url(value: string): string | null {
  if (!/^[A-Za-z0-9_-]{1,512}$/.test(value)) return null
  try {
    return Buffer.from(value, 'base64url').toString('utf8')
  } catch {
    return null
  }
}

function stateOf(get: Query): string | null {
  const encoded = get('amplifygen3_return')
  if (encoded === null) return null
  const path = decodeBase64Url(encoded)
  if (path === null || !path.startsWith(`${APP_SIGNIN_PATH}?`)) return null
  let target: URL
  try {
    target = new URL(path, 'https://bridge.invalid')
  } catch {
    return null
  }
  if (target.origin !== 'https://bridge.invalid' || target.pathname !== APP_SIGNIN_PATH) return null
  const states = target.searchParams.getAll('state')
  if (states.length !== 1 || !STATE.test(states[0])) return null
  return states[0]
}

export function appSignInTarget(get: Query): string | null {
  const state = stateOf(get)
  if (state === null) return null
  const out = new URLSearchParams({ state })
  const resume = get('amplifygen3_resume')
  const code = get('amplifygen3_code')
  const error = get('error')
  if (resume !== null && HANDLE.test(resume)) out.set('resume', resume)
  else if (code !== null && HANDLE.test(code)) out.set('code', code)
  else if (error !== null && ERROR.test(error)) out.set('error', error)
  else out.set('error', 'incomplete')
  return `${APP_SIGNIN_TARGET}?${out.toString()}`
}

export function queryOfSearch(params: URLSearchParams): Query {
  return (name) => {
    const all = params.getAll(name)
    return all.length === 1 ? all[0] : null
  }
}

export function queryOf(params: Record<string, string | string[] | undefined>): Query {
  return (name) => {
    const v = params[name]
    return typeof v === 'string' ? v : null
  }
}
