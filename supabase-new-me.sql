-- New Me: хранилище прогресса. Вставить целиком в Supabase -> SQL Editor -> Run.
-- Одна строка на аккаунт. Каждая девочка видит и меняет только свою строку (защита RLS).

create table if not exists public.nm_state (
  user_id    uuid primary key references auth.users(id) on delete cascade,
  data       jsonb not null,
  phone      text,
  updated_at timestamptz not null default now()
);

alter table public.nm_state enable row level security;

-- Права: только вошедшие (authenticated). Гостям (anon) доступа нет.
grant select, insert, update, delete on public.nm_state to authenticated;
revoke all on public.nm_state from anon;

drop policy if exists "nm_state_select_own" on public.nm_state;
drop policy if exists "nm_state_insert_own" on public.nm_state;
drop policy if exists "nm_state_update_own" on public.nm_state;
drop policy if exists "nm_state_delete_own" on public.nm_state;

create policy "nm_state_select_own" on public.nm_state for select to authenticated using (auth.uid() = user_id);
create policy "nm_state_insert_own" on public.nm_state for insert to authenticated with check (auth.uid() = user_id);
create policy "nm_state_update_own" on public.nm_state for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "nm_state_delete_own" on public.nm_state for delete to authenticated using (auth.uid() = user_id);

-- Защита от слишком больших записей (дневник и планер не должны раздувать базу)
alter table public.nm_state drop constraint if exists nm_state_size;
alter table public.nm_state add constraint nm_state_size check (pg_column_size(data) < 2000000);
