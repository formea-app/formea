create table private.plan_refresh_limits (
  id          boolean primary key default true check (id),
  enabled     boolean not null default true,
  per_minute  integer not null default 6  check (per_minute >= 0),
  per_day     integer not null default 60 check (per_day >= 0)
);
insert into private.plan_refresh_limits default values;

create table private.plan_refresh_counters (
  user_id    text not null references auth."user"(id) on delete cascade,
  period     text not null,
  used       integer not null default 0,
  expires_at timestamptz not null,
  primary key (user_id, period)
);
create index plan_refresh_counters_expiry_idx on private.plan_refresh_counters (expires_at);
alter table private.plan_refresh_counters enable row level security;
revoke all on private.plan_refresh_counters from public, anon, authenticated;

create function public.plan_refresh_take(p_user text)
returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare
  lim      private.plan_refresh_limits;
  now_utc  timestamp := now() at time zone 'utc';
  minute_p text := 'm' || to_char(now_utc, 'YYYY-MM-DD"T"HH24:MI');
  day_p    text := 'd' || to_char(now_utc, 'YYYY-MM-DD');
  n_minute integer;
  n_day    integer;
begin
  select * into lim from private.plan_refresh_limits where id for share;
  if not lim.enabled then
    return jsonb_build_object('ok', false, 'reason', 'paused');
  end if;
  if p_user is null or not exists (select 1 from auth."user" u where u.id = p_user) then
    return jsonb_build_object('ok', false, 'reason', 'no_user');
  end if;

  delete from private.plan_refresh_counters c where c.expires_at < now();
  insert into private.plan_refresh_counters (user_id, period, expires_at) values
    (p_user, minute_p, now() + interval '2 minutes'),
    (p_user, day_p, now() + interval '2 days')
    on conflict do nothing;
  select c.used into n_minute from private.plan_refresh_counters c
   where c.user_id = p_user and c.period = minute_p for update;
  select c.used into n_day from private.plan_refresh_counters c
   where c.user_id = p_user and c.period = day_p for update;
  if n_minute >= lim.per_minute or n_day >= lim.per_day then
    return jsonb_build_object('ok', false, 'reason', 'slow_down');
  end if;

  update private.plan_refresh_counters c set used = c.used + 1
   where c.user_id = p_user and c.period in (minute_p, day_p);
  return jsonb_build_object('ok', true);
end;
$$;
revoke execute on function public.plan_refresh_take(text) from public, anon, authenticated;
grant execute on function public.plan_refresh_take(text) to service_role;
