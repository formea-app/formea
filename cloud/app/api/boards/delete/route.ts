import { handleBoardDelete } from '../../../../lib/assets_handler'
import { assetDepsFromEnv } from '../../../../lib/assets_deps'
import { withCors } from '../../../../lib/cors'

export const dynamic = 'force-dynamic'
export const maxDuration = 30

export const { POST, OPTIONS } = withCors((request) => handleBoardDelete(request, assetDepsFromEnv()))
