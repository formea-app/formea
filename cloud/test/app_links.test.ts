import { readFileSync } from 'node:fs'
import path from 'node:path'
import { describe, expect, it } from 'vitest'
import { GET as apple } from '../app/.well-known/apple-app-site-association/route'
import { GET as android } from '../app/.well-known/assetlinks.json/route'
import { ANDROID_PACKAGE, assetLinks } from '../lib/app_links'

const native = (file: string) => readFileSync(path.join(__dirname, '../../app', file), 'utf8')

describe('app links', () => {
  it('names the iPhone, iPad and Mac app, for /join only, as JSON', async () => {
    const r = apple()
    expect(r.status).toBe(200)
    expect(r.headers.get('content-type')).toBe('application/json')
    expect(await r.json()).toEqual({
      applinks: {
        details: [
          { appIDs: ['5R3D3835U4.com.filetech.formea'], components: [{ '/': '/join' }, { '/': '/join/' }] },
        ],
      },
    })
  })

  it('names the Android app once its certificate is known', async () => {
    expect(await android().json()).toEqual(assetLinks())
    expect(assetLinks([])).toEqual([])
    expect(JSON.stringify(assetLinks(['AA:BB']))).toContain(`"package_name":"${ANDROID_PACKAGE}"`)
  })

  it('is the site and the package the native projects ask for', () => {
    for (const f of [
      'ios/Runner/Runner.entitlements',
      'macos/Runner/Release.entitlements',
      'macos/Runner/DebugProfile.entitlements',
    ]) {
      expect(native(f)).toContain('applinks:www.formea.io')
    }
    expect(native('android/app/build.gradle.kts')).toContain(`applicationId = "${ANDROID_PACKAGE}"`)
    expect(native('android/app/src/main/AndroidManifest.xml')).toContain('android:host="www.formea.io"')
  })
})
