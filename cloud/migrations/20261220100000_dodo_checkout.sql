create table private.dodo_limits (
  id             boolean primary key default true check (id),
  enabled        boolean not null default true,
  per_minute     integer not null default 6  check (per_minute >= 0),
  per_day        integer not null default 40 check (per_day >= 0)
);
insert into private.dodo_limits default values;

create table private.dodo_counters (
  user_id    text not null references auth."user"(id) on delete cascade,
  period     text not null,
  used       integer not null default 0,
  expires_at timestamptz not null,
  primary key (user_id, period)
);
create index dodo_counters_expiry_idx on private.dodo_counters (expires_at);
alter table private.dodo_counters enable row level security;
revoke all on private.dodo_counters from public, anon, authenticated;
alter table private.dodo_limits enable row level security;
revoke all on private.dodo_limits from public, anon, authenticated;

create function public.dodo_take(p_user text, p_kind text)
returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare
  lim      private.dodo_limits;
  now_utc  timestamp := now() at time zone 'utc';
  minute_p text;
  day_p    text;
  n_minute integer;
  n_day    integer;
  who      auth."user";
begin
  select * into lim from private.dodo_limits where id for share;
  if not lim.enabled then
    return jsonb_build_object('ok', false, 'reason', 'paused');
  end if;
  if p_kind is null or p_kind not in ('checkout', 'offers', 'portal') then
    return jsonb_build_object('ok', false, 'reason', 'bad_kind');
  end if;
  select * into who from auth."user" u where u.id = p_user;
  if p_user is null or who.id is null then
    return jsonb_build_object('ok', false, 'reason', 'no_user');
  end if;

  minute_p := p_kind || ':m' || to_char(now_utc, 'YYYY-MM-DD"T"HH24:MI');
  day_p    := p_kind || ':d' || to_char(now_utc, 'YYYY-MM-DD');
  delete from private.dodo_counters c where c.expires_at < now();
  insert into private.dodo_counters (user_id, period, expires_at) values
    (p_user, minute_p, now() + interval '2 minutes'),
    (p_user, day_p, now() + interval '2 days')
    on conflict do nothing;
  select c.used into n_minute from private.dodo_counters c
   where c.user_id = p_user and c.period = minute_p for update;
  select c.used into n_day from private.dodo_counters c
   where c.user_id = p_user and c.period = day_p for update;
  if n_minute >= lim.per_minute or n_day >= lim.per_day then
    return jsonb_build_object('ok', false, 'reason', 'slow_down');
  end if;

  update private.dodo_counters c set used = c.used + 1
   where c.user_id = p_user and c.period in (minute_p, day_p);
  return jsonb_build_object(
    'ok', true,
    'email', who.email,
    'plan', private.plan_of(p_user)
  );
end;
$$;
revoke execute on function public.dodo_take(text, text) from public, anon, authenticated;
grant execute on function public.dodo_take(text, text) to service_role;
