import { handleFeedback } from '../../../lib/feedback_handler'
import { feedbackDepsFromEnv } from '../../../lib/feedback_deps'
import { withCors } from '../../../lib/cors'

export const dynamic = 'force-dynamic'
export const maxDuration = 20

export const { POST, OPTIONS } = withCors((request) => handleFeedback(request, feedbackDepsFromEnv()))
