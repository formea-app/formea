create table private.sync_limits (
  id                   boolean primary key default true check (id),
  enabled              boolean not null default true,
  max_boards_per_owner integer not null default 300      check (max_boards_per_owner >= 0),
  max_members          integer not null default 20       check (max_members >= 1),
  max_batch_bytes      integer not null default 65536    check (max_batch_bytes > 0),
  max_board_bytes      bigint  not null default 20971520 check (max_board_bytes > 0),
  global_bytes         bigint  not null default 734003200 check (global_bytes > 0),
  push_per_minute      integer not null default 240      check (push_per_minute > 0),
  read_max             integer not null default 500      check (read_max > 0)
);
insert into private.sync_limits default values;

create table private.sync_global (
  id    boolean primary key default true check (id),
  bytes bigint not null default 0
);
insert into private.sync_global default values;

create table public.boards (
  id         uuid primary key default gen_random_uuid(),
  owner_id   text not null default auth.uid() references auth."user"(id) on delete cascade,
  title      text not null check (char_length(title) between 1 and 200),
  seq        bigint not null default 0,
  bytes      bigint not null default 0,
  created_at timestamptz not null default now()
);
create index boards_owner_idx on public.boards (owner_id);

create table public.board_members (
  board_id uuid not null references public.boards(id) on delete cascade,
  user_id  text not null references auth."user"(id) on delete cascade,
  role     text not null check (role in ('owner', 'editor', 'viewer')),
  primary key (board_id, user_id)
);
create index board_members_user_idx on public.board_members (user_id);

create function private.my_board_ids() returns setof uuid
language sql stable security definer set search_path = '' as $$
  select m.board_id from public.board_members m where m.user_id = auth.uid()
$$;
grant usage on schema private to authenticated;
revoke execute on function private.my_board_ids() from public, anon;
grant execute on function private.my_board_ids() to authenticated;

alter table public.boards enable row level security;
alter table public.board_members enable row level security;
grant select on public.boards, public.board_members to authenticated;
create policy boards_read_member on public.boards for select to authenticated
  using (id in (select private.my_board_ids()));
create policy members_read_member on public.board_members for select to authenticated
  using (board_id in (select private.my_board_ids()));

create table private.batches (
  board_id   uuid not null references public.boards(id) on delete cascade,
  seq        bigint not null,
  client_id  text not null check (char_length(client_id) between 1 and 64),
  tx_id      text not null check (char_length(tx_id) between 1 and 64),
  user_id    text not null,
  ops        jsonb not null,
  bytes      integer not null,
  created_at timestamptz not null default now(),
  primary key (board_id, seq),
  unique (board_id, tx_id)
);

create table private.sync_rate (
  user_id      text primary key references auth."user"(id) on delete cascade,
  window_start timestamptz not null,
  count        integer not null default 0
);

create function private.release_board_bytes() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  update private.sync_global set bytes = greatest(0, bytes - old.bytes) where id;
  return old;
end;
$$;
create trigger boards_release_bytes after delete on public.boards
  for each row execute function private.release_board_bytes();

create function private.plan_of(uid text) returns text
language sql stable security definer set search_path = '' as $$
  select coalesce((select e.plan from public.entitlements e where e.user_id = uid), 'free')
$$;
revoke execute on function private.plan_of(text) from public, anon, authenticated;

create function public.board_create(title text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare
  uid text := auth.uid();
  lim private.sync_limits;
  owned integer;
  new_id uuid;
begin
  if uid is null then
    raise exception 'not signed in' using errcode = '28000';
  end if;
  select * into lim from private.sync_limits where id;
  if not lim.enabled then return jsonb_build_object('ok', false, 'reason', 'paused'); end if;
  if title is null or char_length(btrim(title)) not between 1 and 200 then
    return jsonb_build_object('ok', false, 'reason', 'bad_title');
  end if;
  if private.plan_of(uid) <> 'plus' then
    return jsonb_build_object('ok', false, 'reason', 'needs_plus');
  end if;
  insert into private.sync_rate (user_id, window_start) values (uid, now()) on conflict do nothing;
  perform 1 from private.sync_rate where user_id = uid for update;
  select count(*) into owned from public.boards b where b.owner_id = uid;
  if owned >= lim.max_boards_per_owner then
    return jsonb_build_object('ok', false, 'reason', 'too_many');
  end if;
  insert into public.boards (owner_id, title) values (uid, btrim(board_create.title)) returning id into new_id;
  insert into public.board_members (board_id, user_id, role) values (new_id, uid, 'owner');
  return jsonb_build_object('ok', true, 'id', new_id);
end;
$$;
revoke execute on function public.board_create(text) from public, anon;
grant execute on function public.board_create(text) to authenticated;

create function public.board_share(board uuid, member text, role text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare
  uid text := auth.uid();
  lim private.sync_limits;
  members integer;
begin
  if uid is null then
    raise exception 'not signed in' using errcode = '28000';
  end if;
  select * into lim from private.sync_limits where id;
  perform 1 from public.boards b where b.id = board and b.owner_id = uid for update;
  if not found then return jsonb_build_object('ok', false, 'reason', 'not_owner'); end if;
  if member = uid then return jsonb_build_object('ok', false, 'reason', 'bad_role'); end if;
  if board_share.role is null then
    delete from public.board_members m where m.board_id = board and m.user_id = member;
    return jsonb_build_object('ok', true);
  end if;
  if board_share.role not in ('editor', 'viewer') then
    return jsonb_build_object('ok', false, 'reason', 'bad_role');
  end if;
  perform 1 from auth."user" u where u.id = member;
  if not found then return jsonb_build_object('ok', false, 'reason', 'no_such_user'); end if;
  select count(*) into members from public.board_members m where m.board_id = board;
  if members >= lim.max_members
     and not exists (select 1 from public.board_members m where m.board_id = board and m.user_id = member) then
    return jsonb_build_object('ok', false, 'reason', 'too_many_members');
  end if;
  insert into public.board_members (board_id, user_id, role) values (board, member, board_share.role)
    on conflict (board_id, user_id) do update set role = excluded.role;
  return jsonb_build_object('ok', true);
end;
$$;
revoke execute on function public.board_share(uuid, text, text) from public, anon;
grant execute on function public.board_share(uuid, text, text) to authenticated;

create function public.sync_push(board uuid, client_id text, tx_id text, ops jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare
  uid text := auth.uid();
  lim private.sync_limits;
  my_role text;
  b public.boards;
  rate private.sync_rate;
  size integer;
  existing bigint;
  total bigint;
begin
  if uid is null then
    raise exception 'not signed in' using errcode = '28000';
  end if;
  select * into lim from private.sync_limits where id;
  if not lim.enabled then return jsonb_build_object('ok', false, 'reason', 'paused'); end if;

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

  select m.role into my_role from public.board_members m where m.board_id = board and m.user_id = uid;
  if my_role is null then return jsonb_build_object('ok', false, 'reason', 'not_member'); end if;
  if my_role = 'viewer' then return jsonb_build_object('ok', false, 'reason', 'read_only'); end if;

  if client_id is null or char_length(client_id) not between 1 and 64
     or tx_id is null or char_length(tx_id) not between 1 and 64
     or ops is null or jsonb_typeof(ops) <> 'array' then
    return jsonb_build_object('ok', false, 'reason', 'bad_batch');
  end if;
  size := octet_length(ops::text);
  if size > lim.max_batch_bytes then return jsonb_build_object('ok', false, 'reason', 'too_large'); end if;

  select * into b from public.boards x where x.id = board for update;
  if private.plan_of(b.owner_id) <> 'plus' then
    return jsonb_build_object('ok', false, 'reason', 'owner_needs_plus');
  end if;

  select x.seq into existing from private.batches x where x.board_id = board and x.tx_id = sync_push.tx_id;
  if existing is not null then
    return jsonb_build_object('ok', true, 'seq', existing, 'duplicate', true);
  end if;

  if b.bytes + size > lim.max_board_bytes then
    return jsonb_build_object('ok', false, 'reason', 'board_full');
  end if;
  update private.sync_global g set bytes = g.bytes + size where g.id and g.bytes + size <= lim.global_bytes
    returning g.bytes into total;
  if total is null then return jsonb_build_object('ok', false, 'reason', 'storage_full'); end if;

  update public.boards x set seq = x.seq + 1, bytes = x.bytes + size where x.id = board;
  insert into private.batches (board_id, seq, client_id, tx_id, user_id, ops, bytes)
    values (board, b.seq + 1, sync_push.client_id, sync_push.tx_id, uid, sync_push.ops, size);
  return jsonb_build_object('ok', true, 'seq', b.seq + 1, 'duplicate', false);
end;
$$;
revoke execute on function public.sync_push(uuid, text, text, jsonb) from public, anon;
grant execute on function public.sync_push(uuid, text, text, jsonb) to authenticated;

create function public.sync_since(board uuid, after bigint, max integer default 500) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  uid text := auth.uid();
  lim private.sync_limits;
  latest bigint;
  rows jsonb;
begin
  if uid is null then
    raise exception 'not signed in' using errcode = '28000';
  end if;
  if not exists (select 1 from public.board_members m where m.board_id = board and m.user_id = uid) then
    return jsonb_build_object('ok', false, 'reason', 'not_member');
  end if;
  select * into lim from private.sync_limits where id;
  select b.seq into latest from public.boards b where b.id = board;
  select coalesce(jsonb_agg(jsonb_build_object('seq', x.seq, 'client', x.client_id, 'tx', x.tx_id, 'ops', x.ops) order by x.seq), '[]'::jsonb)
    into rows
    from (select * from private.batches y
           where y.board_id = board and y.seq > coalesce(after, 0)
           order by y.seq
           limit least(greatest(coalesce(sync_since.max, lim.read_max), 1), lim.read_max)) x;
  return jsonb_build_object('ok', true, 'seq', latest, 'batches', rows);
end;
$$;
revoke execute on function public.sync_since(uuid, bigint, integer) from public, anon;
grant execute on function public.sync_since(uuid, bigint, integer) to authenticated;
