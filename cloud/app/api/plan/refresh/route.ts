import { handlePlanRefresh } from '../../../../lib/plan_refresh_handler'
import { planRefreshDepsFromEnv } from '../../../../lib/plan_refresh_deps'
import { withCors } from '../../../../lib/cors'

export const dynamic = 'force-dynamic'
export const maxDuration = 30

export const { POST, OPTIONS } = withCors((request) => handlePlanRefresh(request, planRefreshDepsFromEnv()))
