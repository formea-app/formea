import { handleFeedbackReview } from '../../../../lib/feedback_review_handler'
import { feedbackReviewDepsFromEnv } from '../../../../lib/feedback_review_deps'

export const dynamic = 'force-dynamic'
export const maxDuration = 20

export async function POST(request: Request): Promise<Response> {
  return handleFeedbackReview(request, feedbackReviewDepsFromEnv())
}
