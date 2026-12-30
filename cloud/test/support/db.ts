import { PGlite } from '@electric-sql/pglite'
import { readdirSync, readFileSync } from 'node:fs'
import { join } from 'node:path'

const shim = `
create schema auth;
create table auth."user" (id text primary key, email text, name text,
  "emailVerified" boolean, "createdAt" timestamptz default now(), image text);
create function auth.uid() returns text language sql stable as
  $$ select nullif(current_setting('request.jwt.claim.sub', true), '') $$;
create role anon nologin;
create role authenticated nologin;
create role service_role nologin bypassrls;
grant usage on schema public to anon, authenticated, service_role;
grant usage on schema auth to anon, authenticated, service_role;
grant execute on function auth.uid() to anon, authenticated, service_role;
create role amplify_admin nologin;
grant anon, authenticated, service_role to amplify_admin;
do $$ begin execute format('grant create on database %I to amplify_admin', current_database()); end $$;
grant usage, create on schema public to amplify_admin with grant option;
grant usage on schema auth to amplify_admin;
grant execute on function auth.uid() to amplify_admin;
grant select (id, name, email, "emailVerified", "createdAt"), references (id) on auth."user" to amplify_admin;
`

export async function freshDb(): Promise<PGlite> {
  const db = new PGlite()
  await db.exec(shim)
  await db.exec('set role amplify_admin')
  const dir = join(import.meta.dirname, '..', '..', 'migrations')
  for (const file of readdirSync(dir).filter((f) => f.endsWith('.sql')).sort()) {
    await db.exec(readFileSync(join(dir, file), 'utf8'))
  }
  await db.exec('reset role')
  return db
}

export async function addUser(db: PGlite, id: string): Promise<string> {
  await db.query('insert into auth."user"(id, email, name) values ($1, $2, $3)', [id, `${id}@example.test`, `Name ${id}`])
  return id
}

export async function asUser<T = Record<string, unknown>>(
  db: PGlite,
  uid: string | null,
  sql: string,
  params: unknown[] = [],
): Promise<T[]> {
  return db.transaction(async (tx) => {
    await tx.query(`select set_config('request.jwt.claim.sub', $1, true)`, [uid ?? ''])
    await tx.exec(`set local role ${uid ? 'authenticated' : 'anon'}`)
    const result = await tx.query<T>(sql, params)
    return result.rows
  })
}

export async function asOwner<T = Record<string, unknown>>(
  db: PGlite,
  sql: string,
  params: unknown[] = [],
): Promise<T[]> {
  return (await db.query<T>(sql, params)).rows
}

export async function take(db: PGlite, uid: string | null, kind = 'create') {
  const rows = await asUser<{ r: Record<string, unknown> }>(db, uid, 'select public.ai_take($1) as r', [kind])
  return rows[0].r
}
