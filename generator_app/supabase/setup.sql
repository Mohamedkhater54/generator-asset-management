-- Run in Supabase SQL Editor after creating the generators table.
-- Private application: only authenticated users explicitly listed in app_members can read.
-- Only administrators can insert, update, and delete generator records.
create table if not exists public.app_members (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('admin','technician'))
);
alter table public.app_members enable row level security;
create or replace function public.is_app_member()
returns boolean language sql stable security definer set search_path = '' as $$
 select exists(select 1 from public.app_members where user_id = (select auth.uid()));
$$;
create or replace function public.is_app_admin()
returns boolean language sql stable security definer set search_path = '' as $$
 select exists(select 1 from public.app_members where user_id = (select auth.uid()) and role = 'admin');
$$;
revoke all on function public.is_app_member() from public;
revoke all on function public.is_app_admin() from public;
grant execute on function public.is_app_member() to authenticated;
grant execute on function public.is_app_admin() to authenticated;
alter table public.generators enable row level security;
drop policy if exists "members read generators" on public.generators;
drop policy if exists "admins insert generators" on public.generators;
drop policy if exists "admins update generators" on public.generators;
drop policy if exists "admins delete generators" on public.generators;
create policy "members read generators" on public.generators for select to authenticated using (public.is_app_member());
create policy "admins insert generators" on public.generators for insert to authenticated with check (public.is_app_admin());
create policy "admins update generators" on public.generators for update to authenticated using (public.is_app_admin()) with check (public.is_app_admin());
create policy "admins delete generators" on public.generators for delete to authenticated using (public.is_app_admin());
grant usage on schema public to authenticated;
grant select,insert,update,delete on public.generators to authenticated;
revoke all on public.app_members from anon, authenticated;
-- After creating your own user in Authentication > Users, grant yourself admin
-- by running this separately with your real Auth user UUID:
-- insert into public.app_members(user_id,role) values ('YOUR_AUTH_USER_UUID','admin')
-- on conflict (user_id) do update set role=excluded.role;
