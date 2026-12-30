alter table public.entitlements
  add column plus_until timestamptz;

create or replace function private.plan_of(uid text) returns text
language sql stable security definer set search_path = '' as $$
  select case
    when e.plan = 'plus' and (e.plus_until is null or e.plus_until > now()) then 'plus'
    else 'free'
  end
  from (select 1) one
  left join public.entitlements e on e.user_id = uid
$$;
revoke execute on function private.plan_of(text) from public, anon, authenticated;

create function public.rc_apply(user_id text, plus boolean, plus_until timestamptz)
returns text
language plpgsql volatile security definer set search_path = '' as $$
#variable_conflict use_column
begin
  if not exists (select 1 from auth."user" u where u.id = rc_apply.user_id) then
    return 'no_user';
  end if;
  insert into public.entitlements as e (user_id, plan, plus_until, updated_at)
    values (rc_apply.user_id,
            case when rc_apply.plus then 'plus' else 'free' end,
            case when rc_apply.plus then rc_apply.plus_until end,
            now())
  on conflict (user_id) do update
    set plan = excluded.plan, plus_until = excluded.plus_until, updated_at = now();
  return 'applied';
end;
$$;
revoke execute on function public.rc_apply(text, boolean, timestamptz) from public, anon, authenticated;
grant execute on function public.rc_apply(text, boolean, timestamptz) to service_role;

create or replace function public.ai_allowance() returns jsonb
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
  who_plan := private.plan_of(uid);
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

create or replace function public.ai_take(kind text) returns jsonb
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

  who_plan := private.plan_of(uid);
  if who_plan = 'plus' then
    v_period := month_key;
    allowance := lim.plus_month;
  else
    v_period := 'life';
    allowance := lim.free_lifetime;
  end if;
  if allowance = 0 and who_plan <> 'plus' then
    return jsonb_build_object('ok', false, 'reason', 'needs_plus', 'plan', who_plan);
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
