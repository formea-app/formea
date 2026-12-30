create table private.board_invites (
  id          uuid primary key default gen_random_uuid(),
  board_id    uuid not null references public.boards(id) on delete cascade,
  token_hash  text not null unique,
  role        text not null check (role in ('editor', 'viewer')),
  created_by  text not null references auth."user"(id) on delete cascade,
  created_at  timestamptz not null default now(),
  expires_at  timestamptz not null,
  max_uses    integer not null check (max_uses between 1 and 50),
  uses        integer not null default 0,
  revoked     boolean not null default false
);
create index board_invites_board_idx on private.board_invites (board_id);

alter table private.sync_limits
  add column max_open_invites integer not null default 20 check (max_open_invites >= 0);

create function private.token_hash(token text) returns text
language sql immutable set search_path = '' as $$
  select encode(sha256(convert_to(token, 'UTF8')), 'hex')
$$;
revoke execute on function private.token_hash(text) from public, anon, authenticated;

create function public.board_invite_create(board uuid, role text, days integer default 7, max_uses integer default 10)
returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare
  uid text := auth.uid();
  lim private.sync_limits;
  tok text;
  open_count integer;
  new_id uuid;
  until timestamptz;
begin
  if uid is null then
    raise exception 'not signed in' using errcode = '28000';
  end if;
  select * into lim from private.sync_limits where id;
  perform 1 from public.boards b where b.id = board and b.owner_id = uid for update;
  if not found then return jsonb_build_object('ok', false, 'reason', 'not_owner'); end if;
  if board_invite_create.role not in ('editor', 'viewer') then
    return jsonb_build_object('ok', false, 'reason', 'bad_role');
  end if;
  if private.plan_of(uid) <> 'plus' then
    return jsonb_build_object('ok', false, 'reason', 'owner_needs_plus');
  end if;
  select count(*) into open_count from private.board_invites i
   where i.board_id = board and not i.revoked and i.expires_at > now() and i.uses < i.max_uses;
  if open_count >= lim.max_open_invites then
    return jsonb_build_object('ok', false, 'reason', 'too_many_invites');
  end if;
  tok := replace(gen_random_uuid()::text, '-', '') || replace(gen_random_uuid()::text, '-', '');
  until := now() + make_interval(days => least(greatest(coalesce(days, 7), 1), 30));
  insert into private.board_invites (board_id, token_hash, role, created_by, expires_at, max_uses)
    values (board, private.token_hash(tok), board_invite_create.role, uid, until,
            least(greatest(coalesce(board_invite_create.max_uses, 10), 1), 50))
    returning id into new_id;
  return jsonb_build_object('ok', true, 'id', new_id, 'token', tok, 'expires_at', until);
end;
$$;
revoke execute on function public.board_invite_create(uuid, text, integer, integer) from public, anon;
grant execute on function public.board_invite_create(uuid, text, integer, integer) to authenticated;

create function public.board_invite_accept(token text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare
  uid text := auth.uid();
  lim private.sync_limits;
  inv private.board_invites;
  owner text;
  members integer;
  v_role text;
  rate private.sync_rate;
begin
  if uid is null then
    raise exception 'not signed in' using errcode = '28000';
  end if;
  select * into lim from private.sync_limits where id;
  insert into private.sync_rate (user_id, window_start) values (uid, now()) on conflict do nothing;
  select * into rate from private.sync_rate where user_id = uid for update;
  if rate.window_start <= now() - interval '1 minute' then
    rate.window_start := now();
    rate.count := 0;
  end if;
  rate.count := rate.count + 1;
  update private.sync_rate set window_start = rate.window_start, count = rate.count where user_id = uid;
  if rate.count > lim.push_per_minute then
    return jsonb_build_object('ok', false, 'reason', 'slow_down');
  end if;

  if token is null or length(token) <> 64 then
    return jsonb_build_object('ok', false, 'reason', 'bad_link');
  end if;
  select * into inv from private.board_invites i
   where i.token_hash = private.token_hash(token) for update;
  if not found or inv.revoked or inv.uses >= inv.max_uses then
    return jsonb_build_object('ok', false, 'reason', 'bad_link');
  end if;
  if inv.expires_at <= now() then
    return jsonb_build_object('ok', false, 'reason', 'expired');
  end if;
  select b.owner_id into owner from public.boards b where b.id = inv.board_id for update;
  if owner = uid then
    return jsonb_build_object('ok', true, 'board', inv.board_id, 'role', 'owner');
  end if;
  if private.plan_of(owner) <> 'plus' then
    return jsonb_build_object('ok', false, 'reason', 'owner_needs_plus');
  end if;
  select m.role into v_role from public.board_members m
   where m.board_id = inv.board_id and m.user_id = uid;
  if v_role is null then
    select count(*) into members from public.board_members m where m.board_id = inv.board_id;
    if members >= lim.max_members then
      return jsonb_build_object('ok', false, 'reason', 'too_many_members');
    end if;
    insert into public.board_members (board_id, user_id, role) values (inv.board_id, uid, inv.role);
    update private.board_invites set uses = uses + 1 where id = inv.id;
    return jsonb_build_object('ok', true, 'board', inv.board_id, 'role', inv.role);
  end if;
  if v_role = 'viewer' and inv.role = 'editor' then
    update public.board_members m set role = 'editor'
     where m.board_id = inv.board_id and m.user_id = uid;
    update private.board_invites set uses = uses + 1 where id = inv.id;
    v_role := 'editor';
  end if;
  return jsonb_build_object('ok', true, 'board', inv.board_id, 'role', v_role);
end;
$$;
revoke execute on function public.board_invite_accept(text) from public, anon;
grant execute on function public.board_invite_accept(text) to authenticated;

create function public.board_invites_revoke(board uuid) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare
  uid text := auth.uid();
  n integer;
begin
  if uid is null then
    raise exception 'not signed in' using errcode = '28000';
  end if;
  perform 1 from public.boards b where b.id = board and b.owner_id = uid;
  if not found then return jsonb_build_object('ok', false, 'reason', 'not_owner'); end if;
  update private.board_invites i set revoked = true
   where i.board_id = board and not i.revoked;
  get diagnostics n = row_count;
  return jsonb_build_object('ok', true, 'revoked', n);
end;
$$;
revoke execute on function public.board_invites_revoke(uuid) from public, anon;
grant execute on function public.board_invites_revoke(uuid) to authenticated;

create function public.board_people(board uuid) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  uid text := auth.uid();
begin
  if uid is null then
    raise exception 'not signed in' using errcode = '28000';
  end if;
  if not exists (select 1 from public.board_members m where m.board_id = board and m.user_id = uid) then
    return jsonb_build_object('ok', false, 'reason', 'not_member');
  end if;
  return jsonb_build_object('ok', true, 'people', coalesce((
    select jsonb_agg(jsonb_build_object('id', m.user_id, 'name', u.name, 'role', m.role)
                     order by (m.role = 'owner') desc, u.name)
      from public.board_members m join auth."user" u on u.id = m.user_id
     where m.board_id = board), '[]'::jsonb));
end;
$$;
revoke execute on function public.board_people(uuid) from public, anon;
grant execute on function public.board_people(uuid) to authenticated;

create function public.board_leave(board uuid) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare
  uid text := auth.uid();
begin
  if uid is null then
    raise exception 'not signed in' using errcode = '28000';
  end if;
  delete from public.board_members m
   where m.board_id = board and m.user_id = uid and m.role <> 'owner';
  return jsonb_build_object('ok', true);
end;
$$;
revoke execute on function public.board_leave(uuid) from public, anon;
grant execute on function public.board_leave(uuid) to authenticated;

create function public.board_delete(board uuid) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare
  uid text := auth.uid();
begin
  if uid is null then
    raise exception 'not signed in' using errcode = '28000';
  end if;
  delete from public.boards b where b.id = board and b.owner_id = uid;
  if not found then return jsonb_build_object('ok', false, 'reason', 'not_owner'); end if;
  return jsonb_build_object('ok', true);
end;
$$;
revoke execute on function public.board_delete(uuid) from public, anon;
grant execute on function public.board_delete(uuid) to authenticated;

create function public.me() returns text
language sql stable security definer set search_path = '' as $$
  select auth.uid()
$$;
revoke execute on function public.me() from public, anon;
grant execute on function public.me() to authenticated;
