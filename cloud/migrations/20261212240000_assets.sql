alter table private.sync_limits
  add column max_asset_bytes       bigint not null default 31457280    check (max_asset_bytes > 0),
  add column max_board_asset_bytes bigint not null default 524288000   check (max_board_asset_bytes > 0),
  add column global_asset_bytes    bigint not null default 10737418240 check (global_asset_bytes > 0);

create table private.asset_global (
  id    boolean primary key default true check (id),
  bytes bigint not null default 0
);
insert into private.asset_global default values;

create table private.board_assets (
  board_id     uuid not null references public.boards(id) on delete cascade,
  asset_id     text not null check (asset_id ~ '^[0-9a-f]{64}$'),
  bytes        bigint not null check (bytes > 0),
  content_type text not null,
  created_by   text references auth."user"(id) on delete set null,
  created_at   timestamptz not null default now(),
  primary key (board_id, asset_id)
);

create function private.release_asset_bytes() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  update private.asset_global set bytes = greatest(0, bytes - old.bytes) where id;
  return old;
end;
$$;
create trigger board_assets_release after delete on private.board_assets
  for each row execute function private.release_asset_bytes();

create function public.asset_reserve(board uuid, asset text, bytes bigint, content_type text)
returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare
  uid text := auth.uid();
  lim private.sync_limits;
  my_role text;
  b public.boards;
  used bigint;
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

  select m.role into my_role from public.board_members m where m.board_id = board and m.user_id = uid;
  if my_role is null then return jsonb_build_object('ok', false, 'reason', 'not_member'); end if;
  if my_role = 'viewer' then return jsonb_build_object('ok', false, 'reason', 'read_only'); end if;
  if asset is null or asset !~ '^[0-9a-f]{64}$' then
    return jsonb_build_object('ok', false, 'reason', 'bad_asset');
  end if;
  if asset_reserve.content_type is null or asset_reserve.content_type not in (
       'image/png', 'image/jpeg', 'image/webp', 'image/gif', 'image/heic',
       'application/pdf',
       'audio/mp4', 'audio/aac', 'audio/mpeg', 'audio/wav', 'audio/x-m4a') then
    return jsonb_build_object('ok', false, 'reason', 'bad_type');
  end if;
  if asset_reserve.bytes is null or asset_reserve.bytes <= 0 or asset_reserve.bytes > lim.max_asset_bytes then
    return jsonb_build_object('ok', false, 'reason', 'too_large');
  end if;

  select * into b from public.boards x where x.id = board for update;
  if private.plan_of(b.owner_id) <> 'plus' then
    return jsonb_build_object('ok', false, 'reason', 'owner_needs_plus');
  end if;
  if exists (select 1 from private.board_assets a where a.board_id = board and a.asset_id = asset) then
    return jsonb_build_object('ok', true, 'key', 'boards/' || board || '/' || asset, 'exists', true);
  end if;
  select coalesce(sum(a.bytes), 0) into used from private.board_assets a where a.board_id = board;
  if used + asset_reserve.bytes > lim.max_board_asset_bytes then
    return jsonb_build_object('ok', false, 'reason', 'board_full');
  end if;
  perform 1 from private.asset_global where id for update;
  if (select g.bytes from private.asset_global g where g.id) + asset_reserve.bytes > lim.global_asset_bytes then
    return jsonb_build_object('ok', false, 'reason', 'storage_full');
  end if;
  insert into private.board_assets (board_id, asset_id, bytes, content_type, created_by)
    values (board, asset, asset_reserve.bytes, asset_reserve.content_type, uid);
  update private.asset_global g set bytes = g.bytes + asset_reserve.bytes where g.id;
  return jsonb_build_object('ok', true, 'key', 'boards/' || board || '/' || asset, 'exists', false);
end;
$$;
revoke execute on function public.asset_reserve(uuid, text, bigint, text) from public, anon;
grant execute on function public.asset_reserve(uuid, text, bigint, text) to authenticated;

create function public.asset_read(board uuid, asset text) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  uid text := auth.uid();
  a private.board_assets;
begin
  if uid is null then
    raise exception 'not signed in' using errcode = '28000';
  end if;
  if not exists (select 1 from public.board_members m where m.board_id = board and m.user_id = uid) then
    return jsonb_build_object('ok', false, 'reason', 'not_member');
  end if;
  select * into a from private.board_assets x where x.board_id = board and x.asset_id = asset;
  if not found then return jsonb_build_object('ok', false, 'reason', 'no_asset'); end if;
  return jsonb_build_object('ok', true, 'key', 'boards/' || board || '/' || asset,
                            'bytes', a.bytes, 'content_type', a.content_type);
end;
$$;
revoke execute on function public.asset_read(uuid, text) from public, anon;
grant execute on function public.asset_read(uuid, text) to authenticated;

create function public.my_owned_boards() returns jsonb
language sql stable security definer set search_path = '' as $$
  select coalesce(jsonb_agg(b.id), '[]'::jsonb) from public.boards b where b.owner_id = auth.uid()
$$;
revoke execute on function public.my_owned_boards() from public, anon;
grant execute on function public.my_owned_boards() to authenticated;

revoke execute on function public.board_delete(uuid) from authenticated;

create function public.board_owner(board uuid) returns text
language sql stable security definer set search_path = '' as $$
  select b.owner_id from public.boards b where b.id = board
$$;
revoke execute on function public.board_owner(uuid) from public, anon, authenticated;
grant execute on function public.board_owner(uuid) to service_role;

create function public.board_delete_as(owner text, board uuid) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
begin
  delete from public.boards b where b.id = board and b.owner_id = board_delete_as.owner;
  if not found then return jsonb_build_object('ok', false, 'reason', 'not_owner'); end if;
  return jsonb_build_object('ok', true);
end;
$$;
revoke execute on function public.board_delete_as(text, uuid) from public, anon, authenticated;
grant execute on function public.board_delete_as(text, uuid) to service_role;
