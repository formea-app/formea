import { NextResponse, type NextRequest } from 'next/server'
import { appSignInTarget, queryOfSearch } from './lib/app_signin_bridge'

export function proxy(request: NextRequest): NextResponse {
  const target = appSignInTarget(queryOfSearch(request.nextUrl.searchParams))
  return target === null ? NextResponse.next() : NextResponse.redirect(target, 307)
}

export const config = {
  matcher: [{ source: '/', has: [{ type: 'query', key: 'amplifygen3_return' }] }],
}
