import {
  DeleteObjectsCommand,
  GetObjectCommand,
  ListObjectsV2Command,
  PutObjectCommand,
  S3Client,
} from '@aws-sdk/client-s3'
import { getSignedUrl } from '@aws-sdk/s3-request-presigner'
import { createClient } from '@aws-amplifygen3/backend-client-js'
import { fromNodeProviderChain } from '@aws-sdk/credential-providers'
import { LINK_SECONDS, type AssetDeps } from './assets_handler'

export function assetDepsFromEnv(env: NodeJS.ProcessEnv = process.env): AssetDeps {
  const backend = env.AMPLIFY_BACKEND_URL
  const publishable = env.AMPLIFY_BACKEND_PUBLISHABLE_KEY
  const Bucket = env.BUCKET_NAME
  const s3 = new S3Client({ region: env.BUCKET_REGION })

  const need = () => {
    if (!backend || !publishable || !Bucket) throw new Error('not configured')
  }

  return {
    adminRpc: async (fn, body) => {
      need()
      const admin = createClient(backend!, { awsCredentialsProvider: fromNodeProviderChain() })
      const { data, error } = await admin.rpc(fn, body)
      if (error) throw new Error(`${fn}: ${error.message}`)
      return data
    },
    rpc: async (fn, body, bearer) => {
      need()
      const answer = await fetch(`${backend}/rest/rpc/${fn}`, {
        method: 'POST',
        headers: { apikey: publishable!, authorization: `Bearer ${bearer}`, 'content-type': 'application/json' },
        body: JSON.stringify(body),
        cache: 'no-store',
        signal: AbortSignal.timeout(10_000),
      })
      return { status: answer.status, json: await answer.json().catch(() => null) }
    },
    signUpload: async (key, bytes, contentType, sha256Base64) => {
      need()
      const command = new PutObjectCommand({
        Bucket,
        Key: key,
        ContentLength: bytes,
        ContentType: contentType,
        ChecksumSHA256: sha256Base64,
      })
      const url = await getSignedUrl(s3, command, {
        expiresIn: LINK_SECONDS,
        signableHeaders: new Set(['content-length', 'content-type', 'x-amz-checksum-sha256']),
        unhoistableHeaders: new Set(['x-amz-checksum-sha256']),
      })
      return {
        url,
        headers: {
          'content-length': String(bytes),
          'content-type': contentType,
          'x-amz-checksum-sha256': sha256Base64,
        },
      }
    },
    signDownload: async (key) => {
      need()
      return getSignedUrl(s3, new GetObjectCommand({ Bucket, Key: key }), { expiresIn: LINK_SECONDS })
    },
    deletePrefix: async (prefix) => {
      need()
      let token: string | undefined
      do {
        const page = await s3.send(new ListObjectsV2Command({ Bucket, Prefix: prefix, ContinuationToken: token }))
        const keys = (page.Contents ?? []).map((o) => ({ Key: o.Key! }))
        if (keys.length) await s3.send(new DeleteObjectsCommand({ Bucket, Delete: { Objects: keys, Quiet: true } }))
        token = page.IsTruncated ? page.NextContinuationToken : undefined
      } while (token)
    },
  }
}
