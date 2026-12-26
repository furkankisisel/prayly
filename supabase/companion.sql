-- Prayly: "Birlikte" (go to the mosque together)
--
-- Run once in the Supabase SQL editor, then enable
-- Authentication > Sign In / Providers > Anonymous sign-ins.
--
-- Clients can touch no table directly. Every read and write goes through the
-- companion_* functions below, which enforce the safety rules.

create table public.companion_profiles (
  user_id    uuid primary key references auth.users (id) on delete cascade,
  name       text not null check (char_length(name) between 2 and 20),
  circle     text not null check (circle in ('men', 'women')),
  suspended  boolean not null default false,
  -- A deleted profile stays only as an empty shell when it was reported, so
  -- that deleting and re-joining does not lift a suspension.
  deleted    boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.companion_plans (
  id          uuid primary key default gen_random_uuid(),
  host        uuid not null references public.companion_profiles on delete cascade,
  circle      text not null check (circle in ('men', 'women')),
  mosque_name text not null check (char_length(mosque_name) between 2 and 80),
  lat         double precision not null check (lat between -90 and 90),
  lon         double precision not null check (lon between -180 and 180),
  prayer      text not null check (char_length(prayer) <= 12),
  meet_at     timestamptz not null,
  spot        text not null check (spot in ('gate', 'fountain', 'courtyard')),
  created_at  timestamptz not null default now()
);
create index companion_plans_search on public.companion_plans (circle, meet_at);

create table public.companion_members (
  plan_id   uuid not null references public.companion_plans on delete cascade,
  user_id   uuid not null references public.companion_profiles on delete cascade,
  signal    text check (signal in ('onMyWay', 'late5', 'here', 'cantCome', 'teaAfter')),
  joined_at timestamptz not null default now(),
  primary key (plan_id, user_id)
);
create index companion_members_user on public.companion_members (user_id);

create table public.companion_blocks (
  blocker uuid not null references public.companion_profiles on delete cascade,
  blocked uuid not null references public.companion_profiles on delete cascade,
  primary key (blocker, blocked)
);

create table public.companion_reports (
  id         bigint generated always as identity primary key,
  reporter   uuid references public.companion_profiles on delete set null,
  reported   uuid not null references public.companion_profiles on delete cascade,
  plan_id    uuid,
  created_at timestamptz not null default now(),
  unique (reporter, reported)
);

alter table public.companion_profiles enable row level security;
alter table public.companion_plans    enable row level security;
alter table public.companion_members  enable row level security;
alter table public.companion_blocks   enable row level security;
alter table public.companion_reports  enable row level security;
-- No policies on purpose: RLS without policies denies all direct access.
revoke all on public.companion_profiles, public.companion_plans,
  public.companion_members, public.companion_blocks, public.companion_reports
  from anon, authenticated;

-- The caller's profile, or an error code the app understands.
create function public.companion_me() returns public.companion_profiles
language plpgsql stable security definer set search_path = '' as $$
declare me public.companion_profiles;
begin
  select * into me from public.companion_profiles where user_id = auth.uid();
  if me.user_id is null or me.deleted then raise exception 'no_profile'; end if;
  if me.suspended then raise exception 'suspended'; end if;
  return me;
end $$;

create function public.companion_blocked(a uuid, b uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.companion_blocks
    where (blocker = a and blocked = b) or (blocker = b and blocked = a)
  )
$$;

create function public.companion_save_profile(p_name text, p_circle text)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is null then raise exception 'not_signed_in'; end if;
  -- The circle is fixed after the first save, so nobody can hop between them.
  insert into public.companion_profiles (user_id, name, circle)
  values (auth.uid(), btrim(p_name), p_circle)
  on conflict (user_id) do update set name = excluded.name, deleted = false;
end $$;

-- Open plans within about 10 km, same circle, still to come, nobody blocked.
create function public.companion_nearby(p_lat double precision, p_lon double precision)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare me public.companion_profiles := public.companion_me();
begin
  return coalesce((
    select jsonb_agg(to_jsonb(x) order by x.meet_at)
    from (
      select p.id, p.mosque_name, p.lat, p.lon, p.prayer, p.meet_at, p.spot,
             p.host = me.user_id as mine,
             exists (select 1 from public.companion_members m
                     where m.plan_id = p.id and m.user_id = me.user_id) as joined,
             (select jsonb_agg(jsonb_build_object(
                       'id', m.user_id, 'name', pr.name, 'signal', m.signal)
                     order by m.user_id <> p.host, m.joined_at)
              from public.companion_members m
              join public.companion_profiles pr on pr.user_id = m.user_id
              where m.plan_id = p.id) as members
      from public.companion_plans p
      where p.circle = me.circle
        and p.meet_at between now() - interval '30 minutes' and now() + interval '36 hours'
        and abs(p.lat - p_lat) < 0.09
        and abs(p.lon - p_lon) < 0.09 / greatest(cos(radians(p_lat)), 0.2)
        and not exists (select 1 from public.companion_members m
                        where m.plan_id = p.id
                          and public.companion_blocked(me.user_id, m.user_id))
      order by p.meet_at
      limit 50
    ) x
  ), '[]'::jsonb);
end $$;

create function public.companion_create(
  p_mosque_name text, p_lat double precision, p_lon double precision,
  p_prayer text, p_meet_at timestamptz, p_spot text)
returns uuid language plpgsql security definer set search_path = '' as $$
declare
  me public.companion_profiles := public.companion_me();
  new_id uuid;
begin
  if p_meet_at < now() or p_meet_at > now() + interval '36 hours' then
    raise exception 'bad_time';
  end if;
  if (select count(*) from public.companion_plans
      where host = me.user_id and meet_at > now()) >= 5 then
    raise exception 'too_many_plans';
  end if;
  insert into public.companion_plans
    (host, circle, mosque_name, lat, lon, prayer, meet_at, spot)
  values
    (me.user_id, me.circle, btrim(p_mosque_name), p_lat, p_lon, p_prayer, p_meet_at, p_spot)
  returning id into new_id;
  insert into public.companion_members (plan_id, user_id) values (new_id, me.user_id);
  return new_id;
end $$;

create function public.companion_join(p_plan uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare
  me public.companion_profiles := public.companion_me();
  plan public.companion_plans;
begin
  -- The row lock makes the capacity check safe against simultaneous joins.
  select * into plan from public.companion_plans where id = p_plan for update;
  if plan.id is null or plan.circle <> me.circle
     or plan.meet_at < now() - interval '30 minutes'
     or exists (select 1 from public.companion_members m
                where m.plan_id = p_plan
                  and public.companion_blocked(me.user_id, m.user_id)) then
    raise exception 'plan_gone';
  end if;
  if (select count(*) from public.companion_members where plan_id = p_plan) >= 12 then
    raise exception 'plan_full';
  end if;
  insert into public.companion_members (plan_id, user_id)
  values (p_plan, me.user_id) on conflict do nothing;
end $$;

create function public.companion_leave(p_plan uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare me public.companion_profiles := public.companion_me();
begin
  delete from public.companion_plans where id = p_plan and host = me.user_id;
  delete from public.companion_members where plan_id = p_plan and user_id = me.user_id;
end $$;

create function public.companion_signal(p_plan uuid, p_signal text)
returns void language plpgsql security definer set search_path = '' as $$
declare me public.companion_profiles := public.companion_me();
begin
  update public.companion_members set signal = p_signal
  where plan_id = p_plan and user_id = me.user_id;
  if not found then raise exception 'plan_gone'; end if;
end $$;

-- Reporting also blocks. Three different reporters suspend the account until a
-- human reviews it (set suspended = false to restore).
create function public.companion_report(p_user uuid, p_plan uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare me public.companion_profiles := public.companion_me();
begin
  -- Only someone visible in a plan of your own circle can be reported.
  if p_user = me.user_id or not exists (
    select 1 from public.companion_members m
    join public.companion_plans p on p.id = m.plan_id
    where m.plan_id = p_plan and m.user_id = p_user and p.circle = me.circle
  ) then raise exception 'bad_request'; end if;

  insert into public.companion_blocks (blocker, blocked)
  values (me.user_id, p_user) on conflict do nothing;
  insert into public.companion_reports (reporter, reported, plan_id)
  values (me.user_id, p_user, p_plan) on conflict do nothing;

  delete from public.companion_members m using public.companion_plans p
  where m.plan_id = p.id and p.host = p_user and m.user_id = me.user_id;

  if (select count(distinct reporter) from public.companion_reports
      where reported = p_user) >= 3 then
    update public.companion_profiles set suspended = true where user_id = p_user;
    delete from public.companion_plans where host = p_user;
    delete from public.companion_members where user_id = p_user;
  end if;
end $$;

create function public.companion_delete_me()
returns void language plpgsql security definer set search_path = '' as $$
declare me_id uuid := auth.uid();
begin
  if me_id is null then raise exception 'not_signed_in'; end if;
  if exists (select 1 from public.companion_reports where reported = me_id) then
    delete from public.companion_plans where host = me_id;
    delete from public.companion_members where user_id = me_id;
    update public.companion_profiles set name = '--', deleted = true
    where user_id = me_id;
  else
    delete from public.companion_profiles where user_id = me_id;
  end if;
end $$;

-- Functions are executable by PUBLIC by default; open only the client surface.
revoke execute on function
  public.companion_me(), public.companion_blocked(uuid, uuid),
  public.companion_save_profile(text, text),
  public.companion_nearby(double precision, double precision),
  public.companion_create(text, double precision, double precision, text, timestamptz, text),
  public.companion_join(uuid), public.companion_leave(uuid),
  public.companion_signal(uuid, text), public.companion_report(uuid, uuid),
  public.companion_delete_me()
from public, anon, authenticated;

grant execute on function
  public.companion_save_profile(text, text),
  public.companion_nearby(double precision, double precision),
  public.companion_create(text, double precision, double precision, text, timestamptz, text),
  public.companion_join(uuid), public.companion_leave(uuid),
  public.companion_signal(uuid, text), public.companion_report(uuid, uuid),
  public.companion_delete_me()
to authenticated;
