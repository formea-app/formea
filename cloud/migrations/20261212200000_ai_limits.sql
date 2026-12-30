create schema if not exists private;

create table public.entitlements (
  user_id    text primary key references auth."user"(id) on delete cascade,
  plan       text not null default 'free' check (plan in ('free', 'plus')),
  updated_at timestamptz not null default now()
);
alter table public.entitlements enable row level security;
grant select on public.entitlements to authenticated;
create policy entitlements_read_own on public.entitlements
  for select to authenticated using (user_id = (select auth.uid()));

create table private.ai_limits (
  id                 boolean primary key default true check (id),
  enabled            boolean not null default true,
  free_lifetime      integer not null default 5   check (free_lifetime >= 0),
  plus_month         integer not null default 100 check (plus_month >= 0),
  per_minute         integer not null default 6   check (per_minute > 0),
  global_day         integer not null default 500 check (global_day >= 0),
  global_month       integer not null default 5000 check (global_month >= 0),
  max_input_chars    integer not null default 24000 check (max_input_chars > 0),
  max_output_tokens  integer not null default 4000  check (max_output_tokens > 0)
);
insert into private.ai_limits default values;

create table private.ai_usage (
  user_id text not null references auth."user"(id) on delete cascade,
  period  text not null,
  used    integer not null default 0,
  primary key (user_id, period)
);

create table private.ai_rate (
  user_id      text primary key references auth."user"(id) on delete cascade,
  window_start timestamptz not null,
  count        integer not null default 0
);

create table private.ai_global (
  period text primary key,
  used   integer not null default 0
);

create table private.ai_calls (
  id            bigint generated always as identity primary key,
  user_id       text not null references auth."user"(id) on delete cascade,
  kind          text not null,
  plan          text not null,
  created_at    timestamptz not null default now(),
  input_tokens  integer,
  output_tokens integer
);
create index ai_calls_user_idx on private.ai_calls (user_id, created_at);

create function public.ai_take(kind text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare
  uid        text := auth.uid();
  lim        private.ai_limits;
  who_plan   text;
  v_period   text;
  allowance  integer;
  mine       integer;
  rate       private.ai_rate;
  day_key    text := to_char(now() at time zone 'utc', 'YYYY-MM-DD');
  month_key  text := to_char(now() at time zone 'utc', 'YYYY-MM');
  day_used   integer;
  month_used integer;
  call_id    bigint;
begin
  if uid is null then
    raise exception 'not signed in' using errcode = '28000';
  end if;
  if kind is null or kind not in ('create', 'complete', 'organize') then
    return jsonb_build_object('ok', false, 'reason', 'bad_kind');
  end if;

  select * into lim from private.ai_limits where id for share;
  if not lim.enabled then
    return jsonb_build_object('ok', false, 'reason', 'paused');
  end if;

  insert into private.ai_rate (user_id, window_start, count)
    values (uid, now(), 0)
    on conflict (user_id) do nothing;
  select * into rate from private.ai_rate where user_id = uid for update;
  if rate.window_start <= now() - interval '1 minute' then
    rate.window_start := now();
    rate.count := 0;
  end if;
  rate.count := rate.count + 1;
  update private.ai_rate
     set window_start = rate.window_start, count = rate.count
   where user_id = uid;
  if rate.count > lim.per_minute then
    return jsonb_build_object('ok', false, 'reason', 'slow_down');
  end if;

  select coalesce((select e.plan from public.entitlements e where e.user_id = uid), 'free')
    into who_plan;
  if who_plan = 'plus' then
    v_period := month_key;
    allowance := lim.plus_month;
  else
    v_period := 'life';
    allowance := lim.free_lifetime;
  end if;

  insert into private.ai_usage (user_id, period) values (uid, v_period)
    on conflict do nothing;
  select used into mine from private.ai_usage u
   where u.user_id = uid and u.period = v_period for update;
  if mine >= allowance then
    return jsonb_build_object('ok', false, 'reason', 'limit_reached', 'plan', who_plan);
  end if;

  insert into private.ai_global (period) values (day_key), (month_key)
    on conflict do nothing;
  select used into day_used from private.ai_global where ai_global.period = day_key for update;
  select used into month_used from private.ai_global where ai_global.period = month_key for update;
  if day_used >= lim.global_day or month_used >= lim.global_month then
    return jsonb_build_object('ok', false, 'reason', 'busy');
  end if;

  update private.ai_usage u set used = u.used + 1
   where u.user_id = uid and u.period = v_period;
  update private.ai_global g set used = g.used + 1
   where g.period in (day_key, month_key);
  insert into private.ai_calls (user_id, kind, plan)
    values (uid, ai_take.kind, who_plan) returning id into call_id;

  return jsonb_build_object(
    'ok', true,
    'id', call_id,
    'plan', who_plan,
    'remaining', allowance - mine - 1,
    'max_input_chars', lim.max_input_chars,
    'max_output_tokens', lim.max_output_tokens);
end;
$$;
revoke execute on function public.ai_take(text) from public, anon;
grant execute on function public.ai_take(text) to authenticated;

create function public.ai_report(call_id bigint, input_tokens integer, output_tokens integer)
returns boolean
language sql volatile security definer set search_path = '' as $$
  update private.ai_calls c
     set input_tokens = greatest(0, ai_report.input_tokens),
         output_tokens = greatest(0, ai_report.output_tokens)
   where c.id = call_id
     and c.user_id = auth.uid()
     and c.input_tokens is null
  returning true;
$$;
revoke execute on function public.ai_report(bigint, integer, integer) from public, anon;
grant execute on function public.ai_report(bigint, integer, integer) to authenticated;

create function public.ai_allowance() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  uid text := auth.uid();
  lim private.ai_limits;
  who_plan text;
  used_now integer;
begin
  if uid is null then
    raise exception 'not signed in' using errcode = '28000';
  end if;
  select * into lim from private.ai_limits where id;
  select coalesce((select e.plan from public.entitlements e where e.user_id = uid), 'free')
    into who_plan;
  select coalesce((select u.used from private.ai_usage u
                    where u.user_id = uid
                      and u.period = case when who_plan = 'plus'
                        then to_char(now() at time zone 'utc', 'YYYY-MM') else 'life' end), 0)
    into used_now;
  return jsonb_build_object(
    'plan', who_plan,
    'used', used_now,
    'allowance', case when who_plan = 'plus' then lim.plus_month else lim.free_lifetime end,
    'enabled', lim.enabled);
end;
$$;
revoke execute on function public.ai_allowance() from public, anon;
grant execute on function public.ai_allowance() to authenticated;
