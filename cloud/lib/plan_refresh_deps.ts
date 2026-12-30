import { createClient } from '@aws-amplifygen3/backend-client-js'
import { fromNodeProviderChain } from '@aws-sdk/credential-providers'
import type { PlanRefreshDeps, RefreshTake } from './plan_refresh_handler'
import { rcDepsFromEnv } from './rc_deps'

export function planRefreshDepsFromEnv(env: NodeJS.ProcessEnv = process.env): PlanRefreshDeps {
  const backend = env.AMPLIFY_BACKEND_URL
  const publishable = env.AMPLIFY_BACKEND_PUBLISHABLE_KEY
  const rc = rcDepsFromEnv(env)
  return {
    lookup: rc.lookup,
    apply: rc.apply,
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
    take: async (userId) => {
      if (!backend) throw new Error('no backend')
      const admin = createClient(backend, { awsCredentialsProvider: fromNodeProviderChain() })
      const { data, error } = await admin.rpc('plan_refresh_take', { p_user: userId })
      if (error) throw new Error(`plan_refresh_take: ${error.message}`)
      return data as RefreshTake
    },
  }
}
