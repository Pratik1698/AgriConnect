-- AgriConnect Phase 1: profiles and roles.
--
-- NOT YET APPLIED to any hosted project. Apply only with explicit approval,
-- to the development project first.
--
-- Security model
-- - Every table has row-level security. Users can read only their own
--   profile and roles, and update only three profile columns.
-- - Roles can be added only through add_my_role(), which accepts only roles
--   marked self_assignable. No client can insert, update or delete roles
--   directly, and no role can ever be removed by a client.
-- - The service-provider role does not mean the provider is verified.
-- - No phone numbers are stored (phone verification is not decided yet).
-- - Anonymous Supabase users (no email) can never get a profile or a role,
--   even if anonymous sign-ins are switched on by mistake.
--
-- Contains no BEGIN/COMMIT: the Supabase CLI runs each migration in a
-- transaction, and the SQL editor runs a multi-statement script as one
-- implicit transaction, so a failure leaves nothing half-applied.

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text
    constraint profiles_display_name_valid check (
      display_name is null
      or (
        display_name = btrim(display_name)
        and char_length(display_name) between 1 and 80
        -- No control characters (line breaks, tabs, escape codes), which
        -- could break layouts or be used to spoof text in other screens.
        and display_name !~ '[[:cntrl:]]'
      )
    ),
  district text
    constraint profiles_district_valid check (
      district is null
      or district in ('sangli', 'kolhapur', 'satara', 'pune', 'solapur')
    ),
  preferred_language text
    constraint profiles_preferred_language_valid check (
      preferred_language is null or preferred_language in ('en', 'mr')
    ),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

comment on table public.profiles is
  'One row per auth user. Editable by the owner: display_name, district, preferred_language.';

-- Reference list of roles. Only roles with self_assignable = true can be
-- added by users themselves (for example, a future admin role will not be).
create table public.app_roles (
  code text primary key,
  self_assignable boolean not null default false
);

insert into public.app_roles (code, self_assignable) values
  ('farmer', true),
  ('service_provider', true);

create table public.user_roles (
  user_id uuid not null references public.profiles (id) on delete cascade,
  role text not null references public.app_roles (code),
  created_at timestamptz not null default now(),
  primary key (user_id, role)
);

create index user_roles_role_idx on public.user_roles (role);

-- ---------------------------------------------------------------------------
-- Privileges and row-level security
-- ---------------------------------------------------------------------------

alter table public.profiles enable row level security;
alter table public.app_roles enable row level security;
alter table public.user_roles enable row level security;

-- Supabase grants broad table privileges to anon and authenticated by
-- default. Remove them and grant back only what the app needs.
revoke all on table public.profiles, public.app_roles, public.user_roles
  from public, anon, authenticated;

grant select on table public.profiles to authenticated;
grant update (display_name, district, preferred_language)
  on table public.profiles to authenticated;
grant select on table public.app_roles to authenticated;
grant select on table public.user_roles to authenticated;

create policy profiles_select_own on public.profiles
  for select to authenticated
  using ((select auth.uid()) = id);

create policy profiles_update_own on public.profiles
  for update to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

create policy app_roles_select_all on public.app_roles
  for select to authenticated
  using (true);

create policy user_roles_select_own on public.user_roles
  for select to authenticated
  using ((select auth.uid()) = user_id);

-- ---------------------------------------------------------------------------
-- Functions and triggers
-- ---------------------------------------------------------------------------

create function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

-- Creates the empty profile when a user registers. Does nothing if the
-- profile already exists.
create function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id) values (new.id)
  on conflict (id) do nothing;
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- The caller's user id, or an error if the caller is not a signed-in,
-- non-anonymous user. Used by every function the app calls.
create function public.require_registered_user()
returns uuid
language plpgsql
stable
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
begin
  if v_uid is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;
  if coalesce((auth.jwt() ->> 'is_anonymous')::boolean, false) then
    raise exception 'anonymous users are not allowed' using errcode = '42501';
  end if;
  return v_uid;
end;
$$;

-- Returns the caller's profile, creating it first if it is missing (for
-- example when the user registered before this migration, or registration
-- was interrupted). Safe to call any number of times.
create function public.ensure_my_profile()
returns public.profiles
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := public.require_registered_user();
  v_profile public.profiles;
begin

  insert into public.profiles (id) values (v_uid)
  on conflict (id) do nothing;

  select * into strict v_profile from public.profiles where id = v_uid;
  return v_profile;
end;
$$;

-- Adds a self-assignable role to the caller and returns all of the caller's
-- roles. Adding a role the caller already has changes nothing.
create function public.add_my_role(p_role text)
returns text[]
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := public.require_registered_user();
  v_self_assignable boolean;
begin

  select r.self_assignable into v_self_assignable
  from public.app_roles r
  where r.code = p_role;

  if not found then
    raise exception 'unknown role' using errcode = '22023';
  end if;
  if not v_self_assignable then
    raise exception 'role cannot be self-assigned' using errcode = '42501';
  end if;

  insert into public.profiles (id) values (v_uid)
  on conflict (id) do nothing;

  insert into public.user_roles (user_id, role) values (v_uid, p_role)
  on conflict (user_id, role) do nothing;

  return array(
    select ur.role from public.user_roles ur
    where ur.user_id = v_uid
    order by ur.role
  );
end;
$$;

-- Functions are executable by PUBLIC by default, and Supabase also grants
-- them to anon and authenticated. Only signed-in users may call the two
-- app functions; nobody may call the trigger functions directly.
revoke all on function public.set_updated_at() from public, anon, authenticated;
revoke all on function public.handle_new_user() from public, anon, authenticated;
revoke all on function public.require_registered_user() from public, anon, authenticated;
revoke all on function public.ensure_my_profile() from public, anon, authenticated;
revoke all on function public.add_my_role(text) from public, anon, authenticated;

grant execute on function public.ensure_my_profile() to authenticated;
grant execute on function public.add_my_role(text) to authenticated;
