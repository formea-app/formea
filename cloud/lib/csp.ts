import { createHash } from 'node:crypto'
import { existsSync, readFileSync } from 'node:fs'

export const DEFAULT_BACKEND = 'https://formea.backend.amplify.app'

export function inlineScriptSources(html: string): string[] {
  const out: string[] = []
  const tag = /<script\b([^>]*)>([\s\S]*?)<\/script>/gi
  for (const match of html.matchAll(tag)) {
    const attributes = match[1]
    if (/\bsrc\s*=/i.test(attributes)) continue
    const type = /\btype\s*=\s*["']?([^"'\s>]+)/i.exec(attributes)?.[1]?.toLowerCase()
    if (type && type !== 'module' && !/^(text|application)\/(java|ecma)script$/.test(type)) continue
    const source = `'sha256-${createHash('sha256').update(match[2], 'utf8').digest('base64')}'`
    if (!out.includes(source)) out.push(source)
  }
  return out
}

export function inlineScriptSourcesOf(paths: string[]): string[] {
  const out: string[] = []
  for (const file of paths) {
    if (!existsSync(file)) continue
    for (const source of inlineScriptSources(readFileSync(file, 'utf8'))) {
      if (!out.includes(source)) out.push(source)
    }
  }
  return out
}

function httpsOrigin(value: string | undefined): string | null {
  if (!value) return null
  try {
    const url = new URL(value)
    return url.protocol === 'https:' ? url.origin : null
  } catch {
    return null
  }
}

export function bucketOrigins(env: Record<string, string | undefined>): string[] {
  const bucket = env.BUCKET_NAME
  if (!bucket || !/^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$/.test(bucket)) return []
  const region = env.BUCKET_REGION
  const out = [`https://${bucket}.s3.amazonaws.com`]
  if (region && /^[a-z0-9-]{4,32}$/.test(region)) out.unshift(`https://${bucket}.s3.${region}.amazonaws.com`)
  return out
}

export function contentSecurityPolicy(env: Record<string, string | undefined>, scripts: string[]): string {
  const backend = httpsOrigin(env.AMPLIFY_BACKEND_URL) ?? DEFAULT_BACKEND
  const connect = ["'self'", backend, ...bucketOrigins(env), 'blob:', 'data:']
  const directives: [string, string[]][] = [
    ['default-src', ["'self'"]],
    ['script-src', ["'self'", "'wasm-unsafe-eval'", ...scripts]],
    ['style-src', ["'self'", "'unsafe-inline'"]],
    ['img-src', ["'self'", 'data:', 'blob:']],
    ['font-src', ["'self'", 'data:']],
    ['media-src', ["'self'", 'blob:', 'data:']],
    ['connect-src', connect],
    ['worker-src', ["'self'", 'blob:']],
    ['manifest-src', ["'self'"]],
    ['object-src', ["'none'"]],
    ['base-uri', ["'self'"]],
    ['form-action', ["'self'"]],
    ['frame-ancestors', ["'none'"]],
  ]
  return directives.map(([name, values]) => `${name} ${values.join(' ')}`).join('; ')
}
