-- ULAN Штаб: таблицы и права доступа.
-- Выполнить один раз: Supabase → SQL Editor → New query → вставить всё → Run.

create table if not exists public.staff (
  id        uuid primary key default gen_random_uuid(),
  nick      text not null check (char_length(nick) between 1 and 40),
  username  text not null default '' check (username ~ '^[A-Za-z0-9_]{0,32}$'),
  prefix    text not null default '',
  added_at  timestamptz not null default now()
);

create table if not exists public.reports (
  id          uuid primary key default gen_random_uuid(),
  staff_id    uuid not null references public.staff(id) on delete cascade,
  date_from   date not null,
  date_to     date not null,
  accepted    int  not null default 0 check (accepted between 0 and 99999),
  rejected    int  not null default 0 check (rejected between 0 and 99999),
  warns       int  not null default 0 check (warns    between 0 and 99999),
  mutes       int  not null default 0 check (mutes    between 0 and 99999),
  bans        int  not null default 0 check (bans     between 0 and 99999),
  grade       text not null default 'ok' check (grade in ('top', 'ok', 'low', 'warn')),
  note        text not null default '' check (char_length(note) <= 600),
  source      text not null default 'manual',
  created_at  timestamptz not null default now(),
  created_by  uuid default auth.uid(),
  check (date_from <= date_to)
);

create table if not exists public.settings (
  key    text primary key,
  value  jsonb not null
);

insert into public.settings (key, value) values
  ('prefixes', '{"list":[{"name":"Админ","hue":350},{"name":"Модер","hue":230},{"name":"Хелпер","hue":150},{"name":"Стажёр","hue":35}]}')
on conflict (key) do nothing;

-- Доступ: только вошедшие по паролю (аккаунты создаёт главный в Authentication → Users).
-- Без входа (ключ anon) таблицы не читаются и не меняются.
alter table public.staff    enable row level security;
alter table public.reports  enable row level security;
alter table public.settings enable row level security;

drop policy if exists "staff: вошедшие" on public.staff;
create policy "staff: вошедшие" on public.staff
  for all to authenticated using (true) with check (true);

drop policy if exists "reports: вошедшие" on public.reports;
create policy "reports: вошедшие" on public.reports
  for all to authenticated using (true) with check (true);

drop policy if exists "settings: вошедшие" on public.settings;
create policy "settings: вошедшие" on public.settings
  for all to authenticated using (true) with check (true);
