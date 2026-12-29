-- Run once in the alen-elite project SQL Editor as the database owner.
begin;
create schema if not exists alen_private;
revoke all on schema alen_private from public, anon, authenticated;
create table if not exists alen_private.members (
  user_id uuid primary key references auth.users(id) on delete cascade
);
revoke all on table alen_private.members from public, anon, authenticated;
alter table alen_private.members enable row level security;
create or replace function public.alen_is_member()
returns boolean language sql stable security definer set search_path = ''
as $$ select exists(select 1 from alen_private.members m where m.user_id = auth.uid()) $$;
revoke all on function public.alen_is_member() from public, anon, authenticated;
grant execute on function public.alen_is_member() to authenticated;
create table if not exists public.alen_state (
  id integer primary key check (id = 1),
  records jsonb not null default '[]'::jsonb check (jsonb_typeof(records) = 'array'),
  version bigint not null default 0 check (version >= 0)
);
alter table public.alen_state enable row level security;
revoke all on table public.alen_state from public, anon, authenticated;
grant select on table public.alen_state to authenticated;
grant update (records,version) on table public.alen_state to authenticated;
drop policy if exists alen_member_select on public.alen_state;
create policy alen_member_select on public.alen_state for select to authenticated using ((select public.alen_is_member()));
drop policy if exists alen_member_update on public.alen_state;
create policy alen_member_update on public.alen_state for update to authenticated using ((select public.alen_is_member())) with check ((select public.alen_is_member()));
insert into public.alen_state(id) values (1) on conflict do nothing;
commit;
-- Create the two individual users under Authentication > Users in the dashboard.
-- Disable public signups. Then, for each explicitly approved user's UUID:
-- insert into alen_private.members(user_id) values ('USER_UUID_HERE') on conflict do nothing;
-- Verify that an anonymous or unlisted user cannot read or modify alen_state.
