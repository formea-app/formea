import { readdirSync } from 'node:fs'
import path from 'node:path'
import type { NextConfig } from 'next'
import { contentSecurityPolicy, inlineScriptSourcesOf } from './lib/csp'
import { folderPages, languageRoots, slashlessOnly } from './lib/public_pages'

const PUBLIC = path.join(process.cwd(), 'public')

function htmlPagesUnder(dir: string): string[] {
  const skip = new Set(['assets', 'canvaskit', 'static', 'icons', 'fallback-fonts'])
  const out: string[] = []
  let entries
  try {
    entries = readdirSync(dir, { withFileTypes: true })
  } catch {
    return out
  }
  for (const entry of entries) {
    const full = path.join(dir, entry.name)
    if (entry.isDirectory()) {
      if (!skip.has(entry.name)) out.push(...htmlPagesUnder(full))
    } else if (entry.name.endsWith('.html')) {
      out.push(full)
    }
  }
  return out
}

const CSP = contentSecurityPolicy(process.env, inlineScriptSourcesOf(htmlPagesUnder(PUBLIC)))

const PAGE_CACHE = [{ key: 'cache-control', value: 'public, max-age=0, must-revalidate' }]

const config: NextConfig = {
  poweredByHeader: false,
  skipTrailingSlashRedirect: true,
  async redirects() {
    return [
      ...languageRoots(PUBLIC).flatMap((lang) => [
        { source: `/${lang}`, destination: `/${lang}/home/`, permanent: false },
      ]),
      ...folderPages(PUBLIC).map((page) => ({
        source: slashlessOnly(page),
        destination: `${page}/`,
        permanent: true,
      })),
    ]
  },
  async headers() {
    return [
      {
        source: '/:path*',
        headers: [
          { key: 'x-content-type-options', value: 'nosniff' },
          { key: 'referrer-policy', value: 'strict-origin-when-cross-origin' },
          { key: 'x-frame-options', value: 'DENY' },
          { key: 'content-security-policy', value: CSP },
        ],
      },
      ...['/', '/index.html', '/:a/', '/:a/:b/', '/:a/:b/:c/'].map((source) => ({
        source,
        headers: PAGE_CACHE,
      })),
    ]
  },
}

export default config
