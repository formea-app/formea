import { handleAccountDelete } from '../../../../lib/account_handler'
import { accountDepsFromEnv } from '../../../../lib/account_deps'
import { withCors } from '../../../../lib/cors'

export const dynamic = 'force-dynamic'
export const maxDuration = 30

export const { POST, OPTIONS } = withCors((request) => handleAccountDelete(request, accountDepsFromEnv()))
