import { appleAppSiteAssociation, wellKnown } from '../../../lib/app_links'

export const dynamic = 'force-dynamic'

export const GET = () => wellKnown(appleAppSiteAssociation())
