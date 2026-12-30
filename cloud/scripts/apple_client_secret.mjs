#!/usr/bin/env node
import { readFileSync } from 'node:fs'
import { createPrivateKey, sign } from 'node:crypto'

const [keyPath, keyId, teamId, clientId] = process.argv.slice(2)
if (!clientId) { console.error('usage: <key.p8> <keyId> <teamId> <servicesId>'); process.exit(2) }
const b64u = (b) => Buffer.from(b).toString('base64url')
const now = Math.floor(Date.now() / 1000)
const header = { alg: 'ES256', kid: keyId, typ: 'JWT' }
const payload = { iss: teamId, iat: now, exp: now + 175 * 24 * 3600, aud: 'https://appleid.apple.com', sub: clientId }
const input = `${b64u(JSON.stringify(header))}.${b64u(JSON.stringify(payload))}`
const key = createPrivateKey(readFileSync(keyPath))
const sig = sign('sha256', Buffer.from(input), { key, dsaEncoding: 'ieee-p1363' })
process.stdout.write(`${input}.${b64u(sig)}`)
console.error(`expires ${new Date((now + 175 * 24 * 3600) * 1000).toISOString().slice(0, 10)}`)
