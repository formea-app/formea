export const APPLE_APP_ID = '5R3D3835U4.com.filetech.formea'

export const ANDROID_PACKAGE = 'com.filetech.formea'

export const ANDROID_CERTIFICATES: readonly string[] = []

export const APP_PATHS = ['/join', '/join/'] as const

export function appleAppSiteAssociation(): object {
  return {
    applinks: {
      details: [{ appIDs: [APPLE_APP_ID], components: APP_PATHS.map((path) => ({ '/': path })) }],
    },
  }
}

export function assetLinks(certificates: readonly string[] = ANDROID_CERTIFICATES): object[] {
  if (certificates.length === 0) return []
  return [
    {
      relation: ['delegate_permission/common.handle_all_urls'],
      target: {
        namespace: 'android_app',
        package_name: ANDROID_PACKAGE,
        sha256_cert_fingerprints: [...certificates],
      },
    },
  ]
}

export function wellKnown(body: object): Response {
  return new Response(JSON.stringify(body), {
    headers: { 'content-type': 'application/json', 'cache-control': 'public, max-age=3600' },
  })
}
