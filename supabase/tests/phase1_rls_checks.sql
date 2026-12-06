-- Phase 1 row-level security and privilege checks.
--
-- Run as the database owner (postgres) against a DEVELOPMENT or local
-- database where 20261206000001_phase1_profiles_roles.sql is applied, for
-- example in the Supabase SQL editor of the development project.
--
-- Everything runs in one transaction that is ROLLED BACK at the end, so no
-- test users or rows are left behind. The first failed check raises an
-- error naming the check and stops the script. On success the last result
-- reads 'ALL PHASE 1 RLS CHECKS PASSED'.
--
-- Test users use fixed ids and reserved example.invalid addresses that
-- cannot belong to real people:
--   A  00000000-0000-4000-a000-00000000a001  regular user
--   B  00000000-0000-4000-a000-00000000b002  regular user
--   C  00000000-0000-4000-a000-00000000c003  acts as an anonymous user

begin;

-- ---------------------------------------------------------------------------
-- Setup (as owner)
-- ---------------------------------------------------------------------------

insert into auth.users (id, email, aud, role)
values
  ('00000000-0000-4000-a000-00000000a001', 'rls-test-a@example.invalid',
   'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000b002', 'rls-test-b@example.invalid',
   'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000c003', 'rls-test-c@example.invalid',
   'authenticated', 'authenticated');

-- 1. The sign-up trigger created exactly one empty profile per user.
do $$
begin
  if (select count(*) from public.profiles
      where id in ('00000000-0000-4000-a000-00000000a001',
                   '00000000-0000-4000-a000-00000000b002',
                   '00000000-0000-4000-a000-00000000c003')
        and display_name is null) <> 3 then
    raise exception 'CHECK 1 FAILED: profiles not created by the trigger';
  end if;
end $$;

-- 2. Structure: RLS on, only the expected policies, safe functions.
do $$
declare
  v_name text;
begin
  if exists (
    select 1 from pg_class c join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public'
      and c.relname in ('profiles', 'app_roles', 'user_roles')
      and not c.relrowsecurity
  ) then
    raise exception 'CHECK 2 FAILED: a table has RLS disabled';
  end if;

  -- Exactly these four policies; an extra permissive policy would widen
  -- access silently.
  if (select array_agg(tablename || '.' || policyname || ':' || cmd
                       order by tablename, policyname)
      from pg_policies where schemaname = 'public'
        and tablename in ('profiles', 'app_roles', 'user_roles'))
     is distinct from array[
       'app_roles.app_roles_select_all:SELECT',
       'profiles.profiles_select_own:SELECT',
       'profiles.profiles_update_own:UPDATE',
       'user_roles.user_roles_select_own:SELECT'] then
    raise exception 'CHECK 2 FAILED: unexpected set of policies';
  end if;

  -- Every function has an empty search_path; the definer functions are
  -- exactly the three expected ones.
  for v_name in
    select p.proname from pg_proc p join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public'
      and p.proname in ('set_updated_at', 'handle_new_user',
                        'require_registered_user', 'ensure_my_profile',
                        'add_my_role')
      and not coalesce('search_path=""' = any(p.proconfig), false)
  loop
    raise exception 'CHECK 2 FAILED: % has no empty search_path', v_name;
  end loop;

  if (select array_agg(p.proname::text order by p.proname)
      from pg_proc p join pg_namespace n on n.oid = p.pronamespace
      where n.nspname = 'public' and p.prosecdef
        and p.proname in ('set_updated_at', 'handle_new_user',
                          'require_registered_user', 'ensure_my_profile',
                          'add_my_role'))
     is distinct from array['add_my_role', 'ensure_my_profile',
                            'handle_new_user'] then
    raise exception 'CHECK 2 FAILED: unexpected SECURITY DEFINER functions';
  end if;

  -- Both triggers exist, are enabled and call the expected functions.
  if not exists (
    select 1 from pg_trigger t
    where t.tgrelid = 'auth.users'::regclass
      and t.tgname = 'on_auth_user_created'
      and t.tgfoid = 'public.handle_new_user()'::regprocedure
      and t.tgenabled = 'O' and not t.tgisinternal
  ) or not exists (
    select 1 from pg_trigger t
    where t.tgrelid = 'public.profiles'::regclass
      and t.tgname = 'profiles_set_updated_at'
      and t.tgfoid = 'public.set_updated_at()'::regprocedure
      and t.tgenabled = 'O' and not t.tgisinternal
  ) then
    raise exception 'CHECK 2 FAILED: a trigger is missing or disabled';
  end if;
end $$;

-- 3. Privileges: who may execute what, who may write which table.
do $$
begin
  -- Nobody but the owner may call the internal functions.
  if has_function_privilege('anon', 'public.handle_new_user()', 'execute')
     or has_function_privilege('authenticated', 'public.handle_new_user()', 'execute')
     or has_function_privilege('authenticated', 'public.set_updated_at()', 'execute')
     or has_function_privilege('authenticated', 'public.require_registered_user()', 'execute')
     or has_function_privilege('anon', 'public.set_updated_at()', 'execute')
     or has_function_privilege('anon', 'public.require_registered_user()', 'execute')
     or has_function_privilege('anon', 'public.ensure_my_profile()', 'execute')
     or has_function_privilege('anon', 'public.add_my_role(text)', 'execute') then
    raise exception 'CHECK 3 FAILED: a function is executable by the wrong role';
  end if;
  if not has_function_privilege('authenticated', 'public.ensure_my_profile()', 'execute')
     or not has_function_privilege('authenticated', 'public.add_my_role(text)', 'execute') then
    raise exception 'CHECK 3 FAILED: app functions not executable by users';
  end if;

  -- anon has no table access at all.
  if has_table_privilege('anon', 'public.profiles', 'select,insert,update,delete')
     or has_table_privilege('anon', 'public.user_roles', 'select,insert,update,delete')
     or has_table_privilege('anon', 'public.app_roles', 'select,insert,update,delete') then
    raise exception 'CHECK 3 FAILED: anon has table privileges';
  end if;

  -- Signed-in users: read only, plus three profile columns.
  if has_table_privilege('authenticated', 'public.profiles', 'insert,delete,truncate')
     or has_table_privilege('authenticated', 'public.user_roles', 'insert,update,delete,truncate')
     or has_table_privilege('authenticated', 'public.app_roles', 'insert,update,delete,truncate')
     or has_column_privilege('authenticated', 'public.profiles', 'id', 'update')
     or has_column_privilege('authenticated', 'public.profiles', 'created_at', 'update')
     or has_column_privilege('authenticated', 'public.profiles', 'updated_at', 'update') then
    raise exception 'CHECK 3 FAILED: authenticated has write privileges it must not have';
  end if;
end $$;

-- Prepare: B already holds a role, and A's updated_at is in the past so the
-- trigger's effect can be seen inside this transaction.
insert into public.user_roles (user_id, role)
values ('00000000-0000-4000-a000-00000000b002', 'farmer');
update public.profiles set updated_at = now() - interval '1 day'
where id = '00000000-0000-4000-a000-00000000a001';

-- ---------------------------------------------------------------------------
-- As user A (B's profile and roles exist, so isolation is really tested)
-- ---------------------------------------------------------------------------

set local role authenticated;
select set_config('request.jwt.claims',
  '{"sub":"00000000-0000-4000-a000-00000000a001","role":"authenticated","is_anonymous":false}',
  true);

-- 4. A sees only their own profile; B's row is invisible.
do $$
begin
  if (select array_agg(id) from public.profiles)
     is distinct from array['00000000-0000-4000-a000-00000000a001'::uuid] then
    raise exception 'CHECK 4 FAILED: user A sees other profiles';
  end if;
  if exists (select 1 from public.profiles
             where id = '00000000-0000-4000-a000-00000000b002') then
    raise exception 'CHECK 4 FAILED: user A can read B''s profile';
  end if;
  if exists (select 1 from public.user_roles) then
    raise exception 'CHECK 4 FAILED: user A sees B''s roles';
  end if;
  if (select count(*) from public.app_roles) < 2 then
    raise exception 'CHECK 4 FAILED: role list not readable';
  end if;
end $$;

-- 5. A can update their editable fields, and updated_at is set.
do $$
declare
  v_count int;
begin
  update public.profiles
  set display_name = 'Test A', district = 'sangli', preferred_language = 'mr'
  where id = '00000000-0000-4000-a000-00000000a001';
  get diagnostics v_count = row_count;
  if v_count <> 1 then
    raise exception 'CHECK 5 FAILED: own profile not updatable';
  end if;
  if (select updated_at < now() from public.profiles
      where id = '00000000-0000-4000-a000-00000000a001') then
    raise exception 'CHECK 5 FAILED: updated_at not maintained';
  end if;
end $$;

-- 6. A cannot change protected columns or take over another id.
do $$
begin
  begin
    update public.profiles set created_at = now() - interval '1 year'
    where id = '00000000-0000-4000-a000-00000000a001';
    raise exception 'CHECK 6 FAILED: created_at was writable';
  exception when insufficient_privilege then null;
  end;
  begin
    update public.profiles set updated_at = now() - interval '1 year'
    where id = '00000000-0000-4000-a000-00000000a001';
    raise exception 'CHECK 6 FAILED: updated_at was writable';
  exception when insufficient_privilege then null;
  end;
  begin
    update public.profiles set id = '00000000-0000-4000-a000-00000000b002'
    where id = '00000000-0000-4000-a000-00000000a001';
    raise exception 'CHECK 6 FAILED: id was writable';
  exception when insufficient_privilege then null;
  end;
end $$;

-- 7. Database checks reject invalid values.
do $$
declare
  v_bad text;
begin
  foreach v_bad in array array[
    '', ' ', '  padded  ', repeat('र', 81), 'line' || chr(10) || 'break',
    'tab' || chr(9), 'bell' || chr(7)]
  loop
    begin
      update public.profiles set display_name = v_bad
      where id = '00000000-0000-4000-a000-00000000a001';
      raise exception 'CHECK 7 FAILED: invalid name accepted: %', quote_literal(v_bad);
    exception when check_violation then null;
    end;
  end loop;
  begin
    update public.profiles set district = 'mumbai'
    where id = '00000000-0000-4000-a000-00000000a001';
    raise exception 'CHECK 7 FAILED: invalid district accepted';
  exception when check_violation then null;
  end;
  begin
    update public.profiles set preferred_language = 'hi'
    where id = '00000000-0000-4000-a000-00000000a001';
    raise exception 'CHECK 7 FAILED: invalid language accepted';
  exception when check_violation then null;
  end;
  -- The longest valid name (80 Devanagari characters) is accepted.
  update public.profiles set display_name = repeat('र', 80)
  where id = '00000000-0000-4000-a000-00000000a001';
end $$;

-- 8. A cannot insert or delete profiles, or write roles directly.
do $$
begin
  begin
    insert into public.profiles (id) values (gen_random_uuid());
    raise exception 'CHECK 8 FAILED: profile insert allowed';
  exception when insufficient_privilege then null;
  end;
  begin
    delete from public.profiles;
    raise exception 'CHECK 8 FAILED: profile delete allowed';
  exception when insufficient_privilege then null;
  end;
  begin
    insert into public.user_roles (user_id, role)
    values ('00000000-0000-4000-a000-00000000a001', 'farmer');
    raise exception 'CHECK 8 FAILED: direct role insert allowed';
  exception when insufficient_privilege then null;
  end;
  begin
    update public.user_roles set role = 'service_provider';
    raise exception 'CHECK 8 FAILED: role update allowed';
  exception when insufficient_privilege then null;
  end;
  begin
    delete from public.user_roles;
    raise exception 'CHECK 8 FAILED: role delete allowed';
  exception when insufficient_privilege then null;
  end;
  begin
    insert into public.app_roles (code, self_assignable) values ('x', true);
    raise exception 'CHECK 8 FAILED: app_roles insert allowed';
  exception when insufficient_privilege then null;
  end;
  begin
    update public.app_roles set self_assignable = true;
    raise exception 'CHECK 8 FAILED: app_roles update allowed';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.handle_new_user();
    raise exception 'CHECK 8 FAILED: handle_new_user callable';
  exception when insufficient_privilege or feature_not_supported then null;
  end;
end $$;

-- 9. add_my_role: adds roles, is idempotent, rejects unknown and NULL.
do $$
declare
  v_roles text[];
begin
  v_roles := public.add_my_role('farmer');
  v_roles := public.add_my_role('farmer');
  v_roles := public.add_my_role('service_provider');
  if v_roles is distinct from array['farmer', 'service_provider'] then
    raise exception 'CHECK 9 FAILED: unexpected roles %', v_roles;
  end if;
  if (select count(*) from public.user_roles) <> 2 then
    raise exception 'CHECK 9 FAILED: duplicate role rows';
  end if;
  begin
    perform public.add_my_role('admin');
    raise exception 'CHECK 9 FAILED: unknown role accepted';
  exception when invalid_parameter_value then null;
  end;
  begin
    perform public.add_my_role(null);
    raise exception 'CHECK 9 FAILED: NULL role accepted';
  exception when invalid_parameter_value then null;
  end;
  begin
    perform public.add_my_role('Farmer');
    raise exception 'CHECK 9 FAILED: role code matched case-insensitively';
  exception when invalid_parameter_value then null;
  end;
end $$;

-- 10. A cannot change B's profile (B's row exists).
do $$
declare
  v_count int;
begin
  update public.profiles set display_name = 'Hacked'
  where id = '00000000-0000-4000-a000-00000000b002';
  get diagnostics v_count = row_count;
  if v_count <> 0 then
    raise exception 'CHECK 10 FAILED: updated another user''s profile';
  end if;
end $$;

-- ---------------------------------------------------------------------------
-- As owner: verify nothing of B's changed, then simulate an interrupted
-- registration for B, and add a role that is not self-assignable.
-- ---------------------------------------------------------------------------

reset role;
do $$
begin
  if (select display_name from public.profiles
      where id = '00000000-0000-4000-a000-00000000b002') is not null
     or (select array_agg(role) from public.user_roles
         where user_id = '00000000-0000-4000-a000-00000000b002')
        is distinct from array['farmer'] then
    raise exception 'CHECK 10 FAILED: user B''s data was changed';
  end if;
end $$;
delete from public.profiles where id = '00000000-0000-4000-a000-00000000b002';
insert into public.app_roles (code, self_assignable)
values ('rls_test_admin', false);

-- ---------------------------------------------------------------------------
-- As user B (profile missing)
-- ---------------------------------------------------------------------------

set local role authenticated;
select set_config('request.jwt.claims',
  '{"sub":"00000000-0000-4000-a000-00000000b002","role":"authenticated","is_anonymous":false}',
  true);

-- 11. ensure_my_profile recovers the missing profile and is idempotent;
--     roles deleted with the profile do not come back.
do $$
declare
  v_profile public.profiles;
begin
  v_profile := public.ensure_my_profile();
  v_profile := public.ensure_my_profile();
  if v_profile.id <> '00000000-0000-4000-a000-00000000b002'
     or v_profile.display_name is not null then
    raise exception 'CHECK 11 FAILED: unexpected profile %', v_profile;
  end if;
  if (select count(*) from public.profiles) <> 1 then
    raise exception 'CHECK 11 FAILED: profile duplicated or others visible';
  end if;
  if exists (select 1 from public.user_roles) then
    raise exception 'CHECK 11 FAILED: user B sees roles';
  end if;
end $$;

-- 12. A role that is not self-assignable cannot be taken.
do $$
begin
  begin
    perform public.add_my_role('rls_test_admin');
    raise exception 'CHECK 12 FAILED: non-self-assignable role accepted';
  exception when insufficient_privilege then null;
  end;
  if exists (select 1 from public.user_roles) then
    raise exception 'CHECK 12 FAILED: role row written';
  end if;
end $$;

-- ---------------------------------------------------------------------------
-- 13. Anonymous Supabase user (C) and a token without a user id.
-- ---------------------------------------------------------------------------

select set_config('request.jwt.claims',
  '{"sub":"00000000-0000-4000-a000-00000000c003","role":"authenticated","is_anonymous":true}',
  true);
do $$
begin
  begin
    perform public.add_my_role('farmer');
    raise exception 'CHECK 13 FAILED: anonymous user got a role';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.ensure_my_profile();
    raise exception 'CHECK 13 FAILED: anonymous user passed ensure_my_profile';
  exception when insufficient_privilege then null;
  end;
end $$;

select set_config('request.jwt.claims', '{"role":"authenticated"}', true);
do $$
begin
  begin
    perform public.add_my_role('farmer');
    raise exception 'CHECK 13 FAILED: token without user id got a role';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.ensure_my_profile();
    raise exception 'CHECK 13 FAILED: token without user id passed';
  exception when insufficient_privilege then null;
  end;
end $$;

-- ---------------------------------------------------------------------------
-- 14. Not signed in (anon): no reads, no writes, no function calls.
-- ---------------------------------------------------------------------------

reset role;
select set_config('request.jwt.claims', '{"role":"anon"}', true);
set local role anon;
do $$
begin
  begin
    perform 1 from public.profiles;
    raise exception 'CHECK 14 FAILED: anon can read profiles';
  exception when insufficient_privilege then null;
  end;
  begin
    perform 1 from public.user_roles;
    raise exception 'CHECK 14 FAILED: anon can read user_roles';
  exception when insufficient_privilege then null;
  end;
  begin
    perform 1 from public.app_roles;
    raise exception 'CHECK 14 FAILED: anon can read app_roles';
  exception when insufficient_privilege then null;
  end;
  begin
    update public.profiles set display_name = 'x';
    raise exception 'CHECK 14 FAILED: anon can update profiles';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.ensure_my_profile();
    raise exception 'CHECK 14 FAILED: anon can call ensure_my_profile';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.add_my_role('farmer');
    raise exception 'CHECK 14 FAILED: anon can call add_my_role';
  exception when insufficient_privilege then null;
  end;
end $$;

reset role;

-- 15. Deleting an auth user removes their profile and roles (cascade).
do $$
begin
  if not exists (select 1 from public.user_roles
                 where user_id = '00000000-0000-4000-a000-00000000a001') then
    raise exception 'CHECK 15 FAILED: setup: user A has no roles to delete';
  end if;
end $$;
delete from auth.users where id = '00000000-0000-4000-a000-00000000a001';
do $$
begin
  if exists (select 1 from public.profiles
             where id = '00000000-0000-4000-a000-00000000a001')
     or exists (select 1 from public.user_roles
                where user_id = '00000000-0000-4000-a000-00000000a001') then
    raise exception 'CHECK 15 FAILED: data left after user deletion';
  end if;
end $$;

select 'ALL PHASE 1 RLS CHECKS PASSED' as result;

rollback;
