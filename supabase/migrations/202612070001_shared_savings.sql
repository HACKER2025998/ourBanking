-- Tandem: two-person shared savings space, private by default.
create extension if not exists pgcrypto with schema extensions;

create table if not exists public.savings_spaces (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  invite_code text not null unique,
  owner_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.space_members (
  space_id uuid not null references public.savings_spaces(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  display_name text not null,
  joined_at timestamptz not null default now(),
  primary key (space_id, user_id),
  unique (user_id)
);

create table if not exists public.space_state (
  space_id uuid primary key references public.savings_spaces(id) on delete cascade,
  data jsonb not null default '{"currency":"XOF","goals":[],"transactions":[],"todos":[]}'::jsonb,
  revision bigint not null default 0,
  updated_at timestamptz not null default now()
);

create or replace function public.is_space_member(target_space uuid)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.space_members m
    where m.space_id = target_space and m.user_id = (select auth.uid())
  );
$$;

revoke all on function public.is_space_member(uuid) from public, anon;
grant execute on function public.is_space_member(uuid) to authenticated;

create or replace function public.create_savings_space(space_name text)
returns table(space_id uuid, invite_code text)
language plpgsql security definer
set search_path = ''
as $$
declare
  new_space uuid;
  new_code text;
begin
  if auth.uid() is null then raise exception 'Sign in first'; end if;
  if exists (select 1 from public.space_members where user_id = auth.uid()) then
    raise exception 'This account already belongs to a savings space';
  end if;
  loop
    new_code := upper(substr(encode(extensions.gen_random_bytes(5), 'hex'), 1, 10));
    exit when not exists (select 1 from public.savings_spaces s where s.invite_code = new_code);
  end loop;
  insert into public.savings_spaces(name, invite_code, owner_id)
    values (left(coalesce(nullif(trim(space_name), ''), 'Our savings'), 80), new_code, auth.uid())
    returning id into new_space;
  insert into public.space_members(space_id, user_id, display_name)
    values (new_space, auth.uid(), coalesce(nullif(trim(auth.jwt()->'user_metadata'->>'display_name'), ''), 'Member'));
  insert into public.space_state(space_id) values (new_space);
  return query select new_space, new_code;
end;
$$;

create or replace function public.join_savings_space(invite_code text, member_name text)
returns uuid
language plpgsql security definer
set search_path = ''
as $$
declare
  target uuid;
  member_count integer;
begin
  if auth.uid() is null then raise exception 'Sign in first'; end if;
  if exists (select 1 from public.space_members where user_id = auth.uid()) then
    raise exception 'This account already belongs to a savings space';
  end if;
  select s.id into target from public.savings_spaces s
    where s.invite_code = upper(trim(join_savings_space.invite_code)) for update;
  if target is null then raise exception 'Invite code not found'; end if;
  select count(*) into member_count from public.space_members m where m.space_id = target;
  if member_count >= 2 then raise exception 'This savings space already has two members'; end if;
  insert into public.space_members(space_id, user_id, display_name)
    values (target, auth.uid(), left(coalesce(nullif(trim(member_name), ''), 'Member'), 80));
  return target;
end;
$$;

revoke all on function public.create_savings_space(text) from public, anon;
revoke all on function public.join_savings_space(text, text) from public, anon;
grant execute on function public.create_savings_space(text) to authenticated;
grant execute on function public.join_savings_space(text, text) to authenticated;

alter table public.savings_spaces enable row level security;
alter table public.space_members enable row level security;
alter table public.space_state enable row level security;

revoke all on public.savings_spaces, public.space_members, public.space_state from anon, authenticated;
grant select on public.savings_spaces, public.space_members to authenticated;
grant select on public.space_state to authenticated;
grant update (data, revision, updated_at) on public.space_state to authenticated;

drop policy if exists "Members can read their space" on public.savings_spaces;
create policy "Members can read their space"
  on public.savings_spaces for select to authenticated
  using ((select public.is_space_member(id)));

drop policy if exists "Members can read space members" on public.space_members;
create policy "Members can read space members"
  on public.space_members for select to authenticated
  using ((select public.is_space_member(space_id)));

drop policy if exists "Members can read shared data" on public.space_state;
create policy "Members can read shared data"
  on public.space_state for select to authenticated
  using ((select public.is_space_member(space_id)));

drop policy if exists "Members can create shared data" on public.space_state;
create policy "Members can create shared data"
  on public.space_state for insert to authenticated
  with check ((select public.is_space_member(space_id)));

drop policy if exists "Members can update shared data" on public.space_state;
create policy "Members can update shared data"
  on public.space_state for update to authenticated
  using ((select public.is_space_member(space_id)))
  with check ((select public.is_space_member(space_id)));

do $$ begin
  alter publication supabase_realtime add table public.space_state;
exception when duplicate_object then null;
end $$;
