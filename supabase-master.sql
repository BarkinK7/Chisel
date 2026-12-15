-- Chisel MVP: usage data + master app.
-- Run this once in Supabase: SQL Editor > New query > paste everything > Run. Running it again is safe.
--
-- What it creates:
--   mvp_devices   one row per installed app (random id, optional first name, Starter/Striver score, version)
--   mvp_events    everything the app records: taps, screens, tasks added/completed, onboarding, notifications...
--                 No task titles or other typed text are sent, only counts and flags.
--   mvp_messages  messages from the team, to one device or to everyone; Chip shows them in the app
--   mvp_config    settings the team can change remotely (reward multipliers, voice on/off, Chip tips)
--   mvp_admins    who may open the master app
--
-- Security:
--   The app (publishable key) can only call mvp_sync(): it sends its own events and receives messages + config.
--   It can never read other people's data.
--   Reading everything, sending messages and changing config needs a signed-in account listed in mvp_admins.
--   The first account that signs in to the master app becomes the admin (mvp_claim_admin). After that,
--   nobody else can claim it. To be safe, turn off "Allow new users to sign up" in
--   Authentication > Sign In / Providers once your admin account exists.

create table if not exists public.mvp_devices (
  id text primary key check (id ~ '^[a-z0-9]{16,40}$'),
  name text check (length(name) <= 40),
  score int,
  color text,
  version text,
  platform text,
  info jsonb not null default '{}'::jsonb,
  first_seen timestamptz not null default now(),
  last_seen timestamptz not null default now()
);

create table if not exists public.mvp_events (
  id bigint generated always as identity primary key,
  device_id text not null references public.mvp_devices(id) on delete cascade,
  t text not null check (length(t) <= 40),
  at timestamptz not null,
  d jsonb not null default '{}'::jsonb,
  v text,
  received_at timestamptz not null default now()
);
create index if not exists mvp_events_device_at on public.mvp_events (device_id, at);
create index if not exists mvp_events_t_at on public.mvp_events (t, at);
create index if not exists mvp_events_at on public.mvp_events (at);

create table if not exists public.mvp_messages (
  id bigint generated always as identity primary key,
  device_id text references public.mvp_devices(id) on delete cascade,   -- null = everyone
  text text not null check (length(text) between 1 and 280),
  created_at timestamptz not null default now()
);

create table if not exists public.mvp_config (
  key text primary key check (key ~ '^[a-z_]{1,40}$'),
  value jsonb not null,
  updated_at timestamptz not null default now()
);

create table if not exists public.mvp_admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

alter table public.mvp_devices  enable row level security;
alter table public.mvp_events   enable row level security;
alter table public.mvp_messages enable row level security;
alter table public.mvp_config   enable row level security;
alter table public.mvp_admins   enable row level security;

revoke all on public.mvp_devices, public.mvp_events, public.mvp_messages, public.mvp_config, public.mvp_admins from anon, authenticated;

create or replace function public.mvp_is_admin()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from mvp_admins where user_id = auth.uid());
$$;
revoke all on function public.mvp_is_admin() from public;
grant execute on function public.mvp_is_admin() to authenticated;

-- admins read everything, and write messages and config
grant select on public.mvp_devices, public.mvp_events to authenticated;
grant select, insert, delete on public.mvp_messages to authenticated;
grant select, insert, update, delete on public.mvp_config to authenticated;
grant select on public.mvp_admins to authenticated;

drop policy if exists "admins read devices" on public.mvp_devices;
create policy "admins read devices" on public.mvp_devices for select to authenticated using (public.mvp_is_admin());
drop policy if exists "admins read events" on public.mvp_events;
create policy "admins read events" on public.mvp_events for select to authenticated using (public.mvp_is_admin());
drop policy if exists "admins manage messages" on public.mvp_messages;
create policy "admins manage messages" on public.mvp_messages for all to authenticated using (public.mvp_is_admin()) with check (public.mvp_is_admin());
drop policy if exists "admins manage config" on public.mvp_config;
create policy "admins manage config" on public.mvp_config for all to authenticated using (public.mvp_is_admin()) with check (public.mvp_is_admin());
drop policy if exists "admins see admins" on public.mvp_admins;
create policy "admins see admins" on public.mvp_admins for select to authenticated using (public.mvp_is_admin());

-- The first signed-in account that calls this becomes the admin. Returns true if you are (now) an admin.
create or replace function public.mvp_claim_admin()
returns boolean language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null then return false; end if;
  if exists (select 1 from mvp_admins where user_id = auth.uid()) then return true; end if;
  if exists (select 1 from mvp_admins) then return false; end if;
  insert into mvp_admins (user_id) values (auth.uid());
  return true;
end;
$$;
revoke all on function public.mvp_claim_admin() from public;
grant execute on function public.mvp_claim_admin() to authenticated;

-- The only thing the app can call. Saves this device's info and new events,
-- and returns messages for this device (or everyone) newer than p_since, plus the config.
create or replace function public.mvp_sync(p_device text, p_info jsonb, p_events jsonb, p_since bigint)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  n int := 0;
begin
  if p_device is null or p_device !~ '^[a-z0-9]{16,40}$' then return jsonb_build_object('ok', false, 'error', 'bad device'); end if;
  if pg_column_size(p_info) > 4000 or pg_column_size(p_events) > 400000 then return jsonb_build_object('ok', false, 'error', 'too big'); end if;

  insert into mvp_devices (id, name, score, color, version, platform, info, last_seen)
  values (p_device,
          left(nullif(p_info->>'name', ''), 40),
          case when (p_info->>'score') ~ '^\d{1,3}$' then (p_info->>'score')::int end,
          left(p_info->>'color', 20), left(p_info->>'version', 20), left(p_info->>'platform', 20),
          coalesce(p_info->'extra', '{}'::jsonb), now())
  on conflict (id) do update set
    name = excluded.name, score = excluded.score, color = excluded.color, version = excluded.version,
    platform = excluded.platform, info = excluded.info, last_seen = now();

  if jsonb_typeof(p_events) = 'array' then
    insert into mvp_events (device_id, t, at, d, v)
    select p_device,
           left(e->>'t', 40),
           least(now() + interval '1 day', greatest(now() - interval '400 days', to_timestamp(((e->>'at')::bigint) / 1000.0))),
           case when jsonb_typeof(e->'d') = 'object' and pg_column_size(e->'d') < 2000 then e->'d' else '{}'::jsonb end,
           left(p_info->>'version', 20)
    from (select e from jsonb_array_elements(p_events) e limit 500) x
    where e->>'t' is not null and (e->>'at') ~ '^\d{12,14}$';
    get diagnostics n = row_count;
  end if;

  return jsonb_build_object(
    'ok', true,
    'saved', n,
    'messages', coalesce((select jsonb_agg(jsonb_build_object('id', id, 'text', text, 'at', created_at, 'all', device_id is null) order by id)
                          from mvp_messages where id > coalesce(p_since, 0) and (device_id = p_device or device_id is null)), '[]'::jsonb),
    'config', coalesce((select jsonb_object_agg(key, value) from mvp_config), '{}'::jsonb)
  );
end;
$$;
revoke all on function public.mvp_sync(text, jsonb, jsonb, bigint) from public;
grant execute on function public.mvp_sync(text, jsonb, jsonb, bigint) to anon, authenticated;
