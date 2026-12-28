-- Read-only structural assertions for the Milestone B migration.
-- Run only against a disposable database after applying the candidate migration.
do $$
declare
  v_count integer;
  v_def text;
begin
  select count(*) into v_count
  from pg_trigger t
  join pg_class c on c.oid=t.tgrelid
  join pg_namespace n on n.oid=c.relnamespace
  where n.nspname='public' and c.relname='staff'
    and t.tgname='staff_assign_staff_number' and not t.tgisinternal;
  if v_count <> 1 then raise exception 'Expected staff number trigger on public.staff'; end if;

  select pg_get_functiondef('public.assign_staff_number()'::regprocedure) into v_def;
  if position('XEN-SCH-' in v_def)=0 or position('-STF-' in v_def)=0 then
    raise exception 'Staff number generator does not use the school identifier and STF suffix';
  end if;

  if not exists (
    select 1 from pg_class c join pg_namespace n on n.oid=c.relnamespace
    where n.nspname='private' and c.relname='school_staff_counters' and c.relrowsecurity
  ) then raise exception 'Staff counters must have RLS enabled'; end if;

  if not exists (
    select 1 from pg_policies
    where schemaname='public' and tablename='guardians'
      and policyname='guardians_view_permission'
  ) then raise exception 'Guardian read policy is missing'; end if;

  if not exists (
    select 1 from pg_policies
    where schemaname='public' and tablename='guardian_student_links'
      and policyname='guardian_links_view_permission'
  ) then raise exception 'Guardian-link read policy is missing'; end if;

  if has_function_privilege('anon',
       'public.create_guardian_with_optional_student_link(uuid,text,text,text,text,text,uuid,text)',
       'EXECUTE') then
    raise exception 'Anonymous role must not execute guardian creation RPC';
  end if;
  if has_function_privilege('anon',
       'public.create_staff_with_optional_employment(uuid,text,text,text,text,text,date,text)',
       'EXECUTE') then
    raise exception 'Anonymous role must not execute staff creation RPC';
  end if;

  select pg_get_functiondef(
    'public.create_guardian_with_optional_student_link(uuid,text,text,text,text,text,uuid,text)'::regprocedure
  ) into v_def;
  if position('SECURITY INVOKER' in upper(v_def))=0 then
    raise exception 'Guardian creation RPC must remain SECURITY INVOKER';
  end if;

  select pg_get_functiondef(
    'public.create_staff_with_optional_employment(uuid,text,text,text,text,text,date,text)'::regprocedure
  ) into v_def;
  if position('SECURITY INVOKER' in upper(v_def))=0 then
    raise exception 'Staff creation RPC must remain SECURITY INVOKER';
  end if;

  raise notice 'Milestone B structural assertions passed. Authenticated multi-tenant workflow tests remain required.';
end $$;
