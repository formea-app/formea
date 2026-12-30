import { createClient } from '@aws-amplifygen3/backend-client-js'
import { fromNodeProviderChain } from '@aws-sdk/credential-providers'
import { stateFromSubscriber, type RcDeps } from './rc_handler'

export const PLUS_ENTITLEMENT = 'plus'

export function rcDepsFromEnv(env: NodeJS.ProcessEnv = process.env): RcDeps {
  const secret = env.RC_WEBHOOK_AUTH ?? null
  const rcKey = env.RC_SECRET_API_KEY
  const backend = env.AMPLIFY_BACKEND_URL

  const lookup: RcDeps['lookup'] = rcKey
    ? async (appUserId) => {
        const answer = await fetch(
          `https://api.revenuecat.com/v1/subscribers/${encodeURIComponent(appUserId)}`,
          {
            headers: { authorization: `Bearer ${rcKey}` },
            cache: 'no-store',
            signal: AbortSignal.timeout(10_000),
          },
        )
        if (answer.status === 404) return null
        if (!answer.ok) throw new Error(`revenuecat ${answer.status}`)
        return stateFromSubscriber(await answer.json(), PLUS_ENTITLEMENT)
      }
    : null

  const apply: RcDeps['apply'] = async (userId, state) => {
    if (!backend) throw new Error('no backend')
    const admin = createClient(backend, { awsCredentialsProvider: fromNodeProviderChain() })
    const { data, error } = await admin.rpc('rc_apply', {
      user_id: userId,
      plus: state.plus,
      plus_until: state.until ? state.until.toISOString() : null,
    })
    if (error) throw new Error(`rc_apply: ${error.message}`)
    return data === 'applied' ? 'applied' : 'no_user'
  }

  return { secret, lookup, apply }
}
