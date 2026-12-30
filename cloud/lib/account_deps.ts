import { createServerAdmin } from '@aws-amplifygen3/auth-js/server'
import type { AccountDeps } from './account_handler'
import { assetDepsFromEnv } from './assets_deps'

export function accountDepsFromEnv(env: NodeJS.ProcessEnv = process.env): AccountDeps {
  const backend = env.AMPLIFY_BACKEND_URL
  const publishable = env.AMPLIFY_BACKEND_PUBLISHABLE_KEY
  const files = assetDepsFromEnv(env)
  return {
    ownedBoards: async (bearer) => {
      const r = await files.rpc('my_owned_boards', {}, bearer)
      if (r.status !== 200 || !Array.isArray(r.json)) throw new Error(`my_owned_boards ${r.status}`)
      return (r.json as unknown[]).filter((x): x is string => typeof x === 'string')
    },
    deleteBoardFiles: (board) => files.deletePrefix(`boards/${board}/`),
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
    deleteUser: async (userId) => {
      if (!backend) throw new Error('no backend')
      const admin = createServerAdmin({ baseUrl: `${backend}/auth` })
      const { error } = await admin.deleteUser({ userId })
      if (error) throw new Error(`deleteUser: ${error.message ?? error.code}`)
    },
  }
}
