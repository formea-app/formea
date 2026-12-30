const BUILD = '__FORMEA_BUILD__'
const PACKED = new Set(__FORMEA_PACKED__)
const STARTUP_BYTES = __FORMEA_STARTUP_BYTES__
let loaded = 0
let lastPost = 0

async function report(force) {
  const now = Date.now()
  if (!force && now - lastPost < 120) return
  lastPost = now
  const pages = await self.clients.matchAll({ includeUncontrolled: true, type: 'window' })
  for (const page of pages) page.postMessage({ type: 'formea-progress', loaded, total: STARTUP_BYTES })
}

function counted(body) {
  return body.pipeThrough(
    new TransformStream({
      transform(chunk, controller) {
        loaded += chunk.byteLength
        report(false)
        controller.enqueue(chunk)
      },
      flush() {
        report(true)
      },
    }),
  )
}
const CACHE = 'formea-app-' + BUILD
const TYPES = {
  js: 'text/javascript',
  mjs: 'text/javascript',
  wasm: 'application/wasm',
  json: 'application/json',
  ttf: 'font/ttf',
  otf: 'font/otf',
  frag: 'text/plain',
  txt: 'text/plain',
}

self.addEventListener('install', () => self.skipWaiting())

self.addEventListener('activate', (event) => {
  event.waitUntil(
    (async () => {
      for (const name of await caches.keys()) {
        if (name !== CACHE && (name.startsWith('formea-app-') || name.startsWith('flutter-'))) {
          await caches.delete(name)
        }
      }
      await self.clients.claim()
    })(),
  )
})

self.addEventListener('fetch', (event) => {
  const request = event.request
  if (request.method !== 'GET' || request.headers.has('range')) return
  if (typeof DecompressionStream === 'undefined') return
  const url = new URL(request.url)
  if (url.origin !== self.location.origin || !PACKED.has(url.pathname)) return
  event.respondWith(unpacked(url.pathname, request))
})

async function unpacked(path, request) {
  try {
    const cache = await caches.open(CACHE)
    const packed = path + '.gz'
    let response = await cache.match(packed)
    if (!response) {
      const network = await fetch(packed, { cache: 'no-cache' })
      if (!network.ok || !network.body) return fetch(request)
      const [forCache, forPage] = counted(network.body).tee()
      cache.put(packed, new Response(forCache, { headers: network.headers })).catch(() => {})
      response = new Response(forPage)
    }
    const extension = path.slice(path.lastIndexOf('.') + 1)
    return new Response(response.body.pipeThrough(new DecompressionStream('gzip')), {
      status: 200,
      headers: {
        'content-type': TYPES[extension] || 'application/octet-stream',
        'cache-control': 'no-store',
      },
    })
  } catch (_) {
    return fetch(request)
  }
}
