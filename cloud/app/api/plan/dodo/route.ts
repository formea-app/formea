import { handleDodo } from '../../../../lib/dodo_handler'
import { dodoDepsFromEnv } from '../../../../lib/dodo_deps'
import { withCors } from '../../../../lib/cors'

export const dynamic = 'force-dynamic'
export const maxDuration = 30

export const { POST, OPTIONS } = withCors((request) => handleDodo(request, dodoDepsFromEnv()))
