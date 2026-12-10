-- 1. Общая таблица настроек (прайс и оформление сметы). Читают все вошедшие, меняет только администратор.
create table if not exists public.app_settings (
  id text primary key,
  data jsonb not null,
  updated_at timestamptz default now(),
  updated_by uuid default auth.uid()
);
alter table public.app_settings enable row level security;

create policy "settings read" on public.app_settings
  for select to authenticated using (true);
create policy "settings admin insert" on public.app_settings
  for insert to authenticated with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');
create policy "settings admin update" on public.app_settings
  for update to authenticated
  using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
  with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');
create policy "settings admin delete" on public.app_settings
  for delete to authenticated using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

-- 1б. Администратор может ЧИТАТЬ сметы всех замерщиков (только чтение; изменять и удалять чужие сметы он не может).
create policy "admin read all estimates" on public.estimates
  for select to authenticated using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

-- 2. Назначить администратора (подставьте свой email). После этого выйдите из приложения и войдите заново.
update auth.users
set raw_app_meta_data = coalesce(raw_app_meta_data, '{}'::jsonb) || '{"role":"admin"}'::jsonb
where email = 'ВАШ_EMAIL@example.com';
