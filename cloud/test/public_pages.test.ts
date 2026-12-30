import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import path from 'node:path'
import { afterEach, describe, expect, it } from 'vitest'
import { folderPages, languageRoots, slashlessOnly } from '../lib/public_pages'

const dirs: string[] = []
afterEach(() => {
  for (const d of dirs.splice(0)) rmSync(d, { recursive: true, force: true })
})

function tree(files: string[]): string {
  const root = mkdtempSync(path.join(tmpdir(), 'formea-public-'))
  dirs.push(root)
  for (const f of files) {
    mkdirSync(path.dirname(path.join(root, f)), { recursive: true })
    writeFileSync(path.join(root, f), '')
  }
  return root
}

describe('folderPages', () => {
  it('lists every folder with an index.html, at any depth, but not the root', () => {
    const root = tree([
      'index.html',
      'main.dart.js',
      'home/index.html',
      'es/home/index.html',
      'topics/boards/index.html',
      'join/index.html',
      'static/formea.css',
      'canvaskit/canvaskit.wasm',
      'sitemap.xml',
    ])
    expect(folderPages(root)).toEqual(['/es/home', '/home', '/join', '/topics/boards'])
  })

  it('is empty before public/ is assembled', () => {
    expect(folderPages(path.join(tmpdir(), 'formea-public-missing-xyz'))).toEqual([])
  })
})

describe('slashlessOnly', () => {
  const compile = async (source: string) => {
    const { buildCustomRoute } = (await import('next/dist/lib/build-custom-route.js')) as {
      buildCustomRoute: (type: string, route: object, restricted?: string[]) => { regex: string }
    }
    return new RegExp(buildCustomRoute('redirect', { source, destination: '/x/', permanent: true }, ['/_next']).regex)
  }

  it('matches the page without its slash, never with it', async () => {
    for (const page of ['/home', '/es/home', '/topics/boards']) {
      const re = await compile(slashlessOnly(page))
      expect(re.test(page), page).toBe(true)
      expect(re.test(`${page}/`), `${page}/`).toBe(false)
      expect(re.test(`${page}x`), `${page}x`).toBe(false)
      expect(re.test(`/api${page}`), `/api${page}`).toBe(false)
    }
  })
})

describe('languageRoots', () => {
  it('lists a language folder that has a home but no page of its own', () => {
    const root = tree([
      'index.html',
      'home/index.html',
      'es/home/index.html',
      'es/pricing/index.html',
      'pt/index.html',
      'pt/home/index.html',
      'topics/boards/index.html',
      'static/home/index.html',
      'fr/pricing/index.html',
    ])
    expect(languageRoots(root)).toEqual(['es'])
  })

  it('is empty before public/ is assembled', () => {
    expect(languageRoots(path.join(tmpdir(), 'formea-no-such-public'))).toEqual([])
  })
})
