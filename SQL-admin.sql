-- Этот скрипт можно запускать повторно: ошибок «already exists» не будет.

-- 1. Общая таблица настроек (прайс и оформление сметы)
create table if not exists public.app_settings (
  id text primary key,
  data jsonb not null,
  updated_at timestamptz default now(),
  updated_by uuid default auth.uid()
);
alter table public.app_settings enable row level security;

drop policy if exists "settings read" on public.app_settings;
create policy "settings read" on public.app_settings
  for select to authenticated using (true);

drop policy if exists "settings admin insert" on public.app_settings;
create policy "settings admin insert" on public.app_settings
  for insert to authenticated
  with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

drop policy if exists "settings admin update" on public.app_settings;
create policy "settings admin update" on public.app_settings
  for update to authenticated
  using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
  with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

drop policy if exists "settings admin delete" on public.app_settings;
create policy "settings admin delete" on public.app_settings
  for delete to authenticated
  using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

-- 2. Администратор может ЧИТАТЬ сметы всех замерщиков (только чтение)
drop policy if exists "admin read all estimates" on public.estimates;
create policy "admin read all estimates" on public.estimates
  for select to authenticated
  using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

-- 3. Назначить администратора (подставьте свой email)
update auth.users
set raw_app_meta_data = coalesce(raw_app_meta_data, '{}'::jsonb) || '{"role":"admin"}'::jsonb
where email = 'mihailgubskii@gmail.com';

-- 4. Проверка: в столбце raw_app_meta_data должно быть "role": "admin"
select email, raw_app_meta_data from auth.users where email = 'mihailgubskii@gmail.com';
