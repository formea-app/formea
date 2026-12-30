import { handleAi } from '../../../lib/ai_handler'
import { depsFromEnv } from '../../../lib/ai_deps'
import { withCors } from '../../../lib/cors'

export const dynamic = 'force-dynamic'
export const maxDuration = 60

export const { POST, OPTIONS } = withCors((request) => handleAi(request, depsFromEnv()))
