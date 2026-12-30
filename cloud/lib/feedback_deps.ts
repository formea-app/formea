import { createClient } from '@aws-amplifygen3/backend-client-js'
import { fromNodeProviderChain } from '@aws-sdk/credential-providers'
import type { FeedbackDeps } from './feedback_handler'

export function feedbackDepsFromEnv(env: NodeJS.ProcessEnv = process.env): FeedbackDeps {
  const backend = env.AMPLIFY_BACKEND_URL
  const publishable = env.AMPLIFY_BACKEND_PUBLISHABLE_KEY
  return {
    whoAmI: async (bearer) => {
      if (!backend || !publishable) throw new Error('no backend')
      const answer = await fetch(`${backend}/rest/rpc/me`, {
        method: 'POST',
        headers: { apikey: publishable, authorization: `Bearer ${bearer}`, 'content-type': 'application/json' },
        body: '{}',
        cache: 'no-store',
        signal: AbortSignal.timeout(10_000),
      })
      if (answer.status === 401 || answer.status === 403) return null
      if (!answer.ok) throw new Error(`me ${answer.status}`)
      const id = await answer.json()
      return typeof id === 'string' && id ? id : null
    },
    submit: async (row) => {
      if (!backend) throw new Error('no backend')
      const admin = createClient(backend, { awsCredentialsProvider: fromNodeProviderChain() })
      const { data, error } = await admin.rpc('feedback_submit', {
        p_user: row.user,
        p_device: row.device,
        p_ip: row.ip,
        p_kind: row.kind,
        p_body: row.body,
        p_app_version: row.appVersion,
        p_platform: row.platform,
        p_locale: row.locale,
      })
      if (error) throw new Error(`feedback_submit: ${error.message}`)
      return data as Awaited<ReturnType<FeedbackDeps['submit']>>
    },
  }
}
