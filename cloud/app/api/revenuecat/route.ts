import { handleRcWebhook } from '../../../lib/rc_handler'
import { rcDepsFromEnv } from '../../../lib/rc_deps'

export const dynamic = 'force-dynamic'
export const maxDuration = 40

export async function POST(request: Request): Promise<Response> {
  return handleRcWebhook(request, rcDepsFromEnv())
}
