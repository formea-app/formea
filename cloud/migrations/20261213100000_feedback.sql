create table private.feedback_limits (
  id          boolean primary key default true check (id),
  enabled     boolean not null default true,
  per_hour    integer not null default 5    check (per_hour >= 0),
  per_day     integer not null default 20   check (per_day >= 0),
  per_ip_day  integer not null default 30   check (per_ip_day >= 0),
  global_day  integer not null default 2000 check (global_day >= 0),
  max_chars   integer not null default 2000 check (max_chars between 1 and 2000)
);
insert into private.feedback_limits default values;

create table private.feedback (
  id          bigint generated always as identity primary key,
  created_at  timestamptz not null default now(),
  kind        text not null check (kind in ('bug', 'idea', 'other')),
  body        text not null check (char_length(body) between 1 and 2000),
  app_version text not null check (app_version ~ '^[0-9A-Za-z.+_-]{1,32}$'),
  platform    text not null check (platform in ('ios', 'android', 'macos', 'windows', 'linux', 'web', 'other')),
  locale      text not null check (locale ~ '^[A-Za-z]{2,3}(-[A-Za-z0-9]{2,8}){0,3}$'),
  user_id     text references auth."user"(id) on delete cascade,
  device_hash text check (device_hash ~ '^[0-9a-f]{64}$'),
  status      text not null default 'new' check (status in ('new', 'read', 'done'))
);
create index feedback_status_idx on private.feedback (status, created_at);
alter table private.feedback enable row level security;
revoke all on private.feedback from public, anon, authenticated;

create table private.feedback_counters (
  key        text not null,
  period     text not null,
  used       integer not null default 0,
  expires_at timestamptz not null,
  primary key (key, period)
);
create index feedback_counters_expiry_idx on private.feedback_counters (expires_at);

create table private.feedback_global (
  day  text primary key,
  used integer not null default 0
);

create table private.feedback_salt (
  day  text primary key,
  salt text not null
);

create function public.feedback_submit(
  p_user text, p_device text, p_ip text,
  p_kind text, p_body text, p_app_version text, p_platform text, p_locale text)
returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare
  lim       private.feedback_limits;
  now_utc   timestamp := now() at time zone 'utc';
  day_key   text := to_char(now_utc, 'YYYY-MM-DD');
  hour_p    text := 'h' || to_char(now_utc, 'YYYY-MM-DD"T"HH24');
  day_p     text := 'd' || to_char(now_utc, 'YYYY-MM-DD');
  v_salt    text;
  ip_key    text;
  who_key   text;
  n_hour    integer;
  n_day     integer;
  n_ip      integer;
  n_global  integer;
  new_id    bigint;
begin
  select * into lim from private.feedback_limits where id for share;
  if not lim.enabled then
    return jsonb_build_object('ok', false, 'reason', 'paused');
  end if;

  if p_kind is null or p_kind not in ('bug', 'idea', 'other')
     or p_body is null or char_length(btrim(p_body)) = 0 or char_length(p_body) > lim.max_chars
     or p_app_version is null or p_app_version !~ '^[0-9A-Za-z.+_-]{1,32}$'
     or p_platform is null or p_platform not in ('ios', 'android', 'macos', 'windows', 'linux', 'web', 'other')
     or p_locale is null or p_locale !~ '^[A-Za-z]{2,3}(-[A-Za-z0-9]{2,8}){0,3}$'
     or (p_device is not null and p_device !~ '^[0-9a-f]{64}$')
     or p_ip is null or char_length(p_ip) not between 1 and 64 then
    return jsonb_build_object('ok', false, 'reason', 'bad_request');
  end if;

  delete from private.feedback_salt s where s.day <> day_key;
  insert into private.feedback_salt (day, salt)
    values (day_key, replace(gen_random_uuid()::text || gen_random_uuid()::text, '-', ''))
    on conflict do nothing;
  select s.salt into v_salt from private.feedback_salt s where s.day = day_key;
  ip_key := 'i:' || encode(sha256(convert_to(v_salt || '|' || p_ip, 'UTF8')), 'hex');
  who_key := case
    when p_user is not null then 'u:' || p_user
    when p_device is not null then 'd:' || p_device
    else ip_key
  end;

  delete from private.feedback_counters c where c.expires_at < now();
  insert into private.feedback_counters (key, period, expires_at) values
    (who_key, hour_p, now() + interval '2 hours'),
    (who_key, day_p, now() + interval '2 days'),
    (ip_key, day_p, now() + interval '2 days')
    on conflict do nothing;
  select c.used into n_hour from private.feedback_counters c
   where c.key = who_key and c.period = hour_p for update;
  select c.used into n_day from private.feedback_counters c
   where c.key = who_key and c.period = day_p for update;
  select c.used into n_ip from private.feedback_counters c
   where c.key = ip_key and c.period = day_p for update;
  if n_hour >= lim.per_hour or n_day >= lim.per_day or n_ip >= lim.per_ip_day then
    return jsonb_build_object('ok', false, 'reason', 'slow_down');
  end if;

  insert into private.feedback_global (day) values (day_key) on conflict do nothing;
  select g.used into n_global from private.feedback_global g where g.day = day_key for update;
  if n_global >= lim.global_day then
    return jsonb_build_object('ok', false, 'reason', 'busy');
  end if;

  update private.feedback_counters c set used = c.used + 1
   where (c.key = who_key and c.period in (hour_p, day_p))
      or (c.key = ip_key and c.period = day_p and ip_key <> who_key);
  update private.feedback_global g set used = g.used + 1 where g.day = day_key;
  delete from private.feedback_global g where g.day < to_char(now_utc - interval '7 days', 'YYYY-MM-DD');

  insert into private.feedback (kind, body, app_version, platform, locale, user_id, device_hash)
    values (p_kind, p_body, p_app_version, p_platform, p_locale, p_user, p_device)
    returning id into new_id;
  return jsonb_build_object('ok', true, 'id', new_id);
end;
$$;
revoke execute on function public.feedback_submit(text, text, text, text, text, text, text, text)
  from public, anon, authenticated;
grant execute on function public.feedback_submit(text, text, text, text, text, text, text, text)
  to service_role;

create function public.feedback_list(p_status text default 'new', p_max integer default 500)
returns jsonb
language sql stable security definer set search_path = '' as $$
  select coalesce(jsonb_agg(jsonb_build_object(
           'id', f.id, 'created_at', f.created_at, 'kind', f.kind, 'body', f.body,
           'app_version', f.app_version, 'platform', f.platform, 'locale', f.locale,
           'signed_in', f.user_id is not null, 'status', f.status)
         order by f.created_at, f.id), '[]'::jsonb)
    from (select * from private.feedback x
           where p_status is null or x.status = p_status
           order by x.created_at, x.id
           limit least(greatest(coalesce(p_max, 500), 1), 1000)) f
$$;
revoke execute on function public.feedback_list(text, integer) from public, anon, authenticated;
grant execute on function public.feedback_list(text, integer) to service_role;

create function public.feedback_mark(p_ids bigint[], p_status text)
returns integer
language plpgsql volatile security definer set search_path = '' as $$
declare
  n integer;
begin
  if p_status is null or p_status not in ('new', 'read', 'done') then
    raise exception 'bad status' using errcode = '22023';
  end if;
  update private.feedback f set status = p_status
   where f.id = any(p_ids) and f.status <> p_status;
  get diagnostics n = row_count;
  return n;
end;
$$;
revoke execute on function public.feedback_mark(bigint[], text) from public, anon, authenticated;
grant execute on function public.feedback_mark(bigint[], text) to service_role;
