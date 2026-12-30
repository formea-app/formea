import { createClient } from '@aws-amplifygen3/backend-client-js'
import { fromNodeProviderChain } from '@aws-sdk/credential-providers'
import type { FeedbackReviewDeps } from './feedback_review_handler'

export function feedbackReviewDepsFromEnv(env: NodeJS.ProcessEnv = process.env): FeedbackReviewDeps {
  const backend = env.AMPLIFY_BACKEND_URL
  const admin = () => {
    if (!backend) throw new Error('no backend')
    return createClient(backend, { awsCredentialsProvider: fromNodeProviderChain() })
  }
  return {
    token: env.FEEDBACK_REVIEW_TOKEN ?? null,
    list: async (max) => {
      const { data, error } = await admin().rpc('feedback_list', { p_status: 'new', p_max: max })
      if (error) throw new Error(`feedback_list: ${error.message}`)
      return Array.isArray(data) ? data : []
    },
    markRead: async (ids) => {
      const { data, error } = await admin().rpc('feedback_mark', { p_ids: ids, p_status: 'read' })
      if (error) throw new Error(`feedback_mark: ${error.message}`)
      return typeof data === 'number' ? data : 0
    },
  }
}
