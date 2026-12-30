export const PRODUCTION_ORIGINS: readonly string[] = [
  'https://formea.io',
  'https://www.formea.io',
  'https://formea.amplify.app',
]

export const PREVIEW_ORIGIN = 'https://preview--formea.amplify.app'

export const PREVIEW_BACKEND_HOST = 'preview--formea.backend.amplify.app'

const LOCALHOST = /^http:\/\/(localhost|127\.0\.0\.1):[0-9]{2,5}$/

const ALLOW_HEADERS = 'authorization, content-type'

type Env = Record<string, string | undefined>

export function isPreview(env: Env = process.env): boolean {
  try {
    return new URL(env.AMPLIFY_BACKEND_URL ?? '').host === PREVIEW_BACKEND_HOST
  } catch {
    return false
  }
}

export function originAllowed(origin: string, env: Env = process.env): boolean {
  if (isPreview(env)) return origin === PREVIEW_ORIGIN || LOCALHOST.test(origin)
  return PRODUCTION_ORIGINS.includes(origin)
}

function refused(): Response {
  return Response.json({ error: 'origin' }, { status: 403, headers: { vary: 'Origin' } })
}

export function withCors(
  handler: (request: Request) => Promise<Response>,
  env: Env = process.env,
): { POST: (request: Request) => Promise<Response>; OPTIONS: (request: Request) => Promise<Response> } {
  return {
    POST: async (request) => {
      const origin = request.headers.get('origin')
      if (origin === null) return handler(request)
      if (!originAllowed(origin, env)) return refused()
      const answer = await handler(request)
      const headers = new Headers(answer.headers)
      headers.set('access-control-allow-origin', origin)
      headers.append('vary', 'Origin')
      return new Response(answer.body, { status: answer.status, statusText: answer.statusText, headers })
    },
    OPTIONS: async (request) => {
      const origin = request.headers.get('origin')
      if (origin === null || !originAllowed(origin, env)) return refused()
      return new Response(null, {
        status: 204,
        headers: {
          'access-control-allow-origin': origin,
          'access-control-allow-methods': 'POST',
          'access-control-allow-headers': ALLOW_HEADERS,
          'access-control-max-age': '600',
          vary: 'Origin',
        },
      })
    },
  }
}
