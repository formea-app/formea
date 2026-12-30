import { existsSync, readdirSync } from 'node:fs'
import path from 'node:path'

export function folderPages(publicDir: string): string[] {
  if (!existsSync(publicDir)) return []
  const out: string[] = []
  const walk = (dir: string, url: string) => {
    for (const entry of readdirSync(dir, { withFileTypes: true })) {
      if (!entry.isDirectory()) continue
      const child = path.join(dir, entry.name)
      const childUrl = `${url}/${entry.name}`
      if (existsSync(path.join(child, 'index.html'))) out.push(childUrl)
      walk(child, childUrl)
    }
  }
  walk(publicDir, '')
  return out.sort()
}

export function slashlessOnly(page: string): string {
  return `/:page(${page.slice(1).replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}$)`
}

export function languageRoots(publicDir: string): string[] {
  if (!existsSync(publicDir)) return []
  return readdirSync(publicDir, { withFileTypes: true })
    .filter(
      (entry) =>
        entry.isDirectory() &&
        /^[a-z]{2}(-[a-z]{2})?$/.test(entry.name) &&
        !existsSync(path.join(publicDir, entry.name, 'index.html')) &&
        existsSync(path.join(publicDir, entry.name, 'home', 'index.html')),
    )
    .map((entry) => entry.name)
    .sort()
}
