-- Assertions for the disposable current-state baseline candidate.
-- This file must only run against the local CI database created for this test.
DO $$
DECLARE
  v bigint;
BEGIN
  SELECT count(*) INTO v FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
    WHERE n.nspname='public' AND c.relkind='r';
  IF v <> 209 THEN RAISE EXCEPTION 'Expected 209 public tables, got %', v; END IF;

  SELECT count(*) INTO v FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
    WHERE n.nspname='private' AND c.relkind='r';
  IF v <> 1 THEN RAISE EXCEPTION 'Expected 1 private table, got %', v; END IF;

  SELECT count(*) INTO v FROM information_schema.columns WHERE table_schema='public';
  IF v <> 1564 THEN RAISE EXCEPTION 'Expected 1564 public columns, got %', v; END IF;

  SELECT count(*) INTO v FROM pg_constraint c JOIN pg_class t ON t.oid=c.conrelid
    JOIN pg_namespace n ON n.oid=t.relnamespace WHERE n.nspname='public';
  IF v <> 851 THEN RAISE EXCEPTION 'Expected 851 public constraints, got %', v; END IF;

  SELECT count(*) INTO v FROM pg_indexes WHERE schemaname='public';
  IF v <> 749 THEN RAISE EXCEPTION 'Expected 749 public indexes, got %', v; END IF;

  SELECT count(*) INTO v FROM pg_policies WHERE schemaname='public';
  IF v <> 183 THEN RAISE EXCEPTION 'Expected 183 public policies, got %', v; END IF;

  SELECT count(*) INTO v FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
    WHERE n.nspname='public' AND c.relkind='r' AND c.relrowsecurity;
  IF v <> 209 THEN RAISE EXCEPTION 'Expected RLS enabled on all 209 public tables, got %', v; END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
    WHERE n.nspname='private' AND c.relname='school_student_counters' AND c.relrowsecurity)
  THEN RAISE EXCEPTION 'Private student counter table must have RLS enabled'; END IF;

  SELECT count(*) INTO v FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
    WHERE n.nspname='public' AND c.relkind='r' AND c.relrowsecurity
      AND NOT EXISTS (SELECT 1 FROM pg_policies p WHERE p.schemaname='public' AND p.tablename=c.relname);
  IF v <> 40 THEN RAISE EXCEPTION 'Expected 40 default-deny public tables without policies, got %', v; END IF;

  IF EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='private' AND tablename='school_student_counters')
  THEN RAISE EXCEPTION 'Private student counter table must remain default-deny'; END IF;

  SELECT count(*) INTO v FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
    WHERE n.nspname IN ('public','private');
  IF v <> 6 THEN RAISE EXCEPTION 'Expected 6 application functions, got %', v; END IF;

  SELECT count(*) INTO v FROM pg_trigger t JOIN pg_class c ON c.oid=t.tgrelid
    JOIN pg_namespace n ON n.oid=c.relnamespace
    WHERE n.nspname='public' AND NOT t.tgisinternal;
  IF v <> 7 THEN RAISE EXCEPTION 'Expected 7 public application triggers, got %', v; END IF;

  SELECT count(*) INTO v FROM public.roles WHERE school_id IS NULL;
  IF v <> 18 THEN RAISE EXCEPTION 'Expected 18 global role templates, got %', v; END IF;
  IF EXISTS (SELECT 1 FROM public.roles WHERE school_id IS NOT NULL)
  THEN RAISE EXCEPTION 'Clean baseline must not contain tenant-specific roles'; END IF;

  SELECT count(*) INTO v FROM public.permissions;
  IF v <> 47 THEN RAISE EXCEPTION 'Expected 47 permission keys, got %', v; END IF;

  SELECT count(*) INTO v FROM public.role_permissions rp
    JOIN public.roles r ON r.id=rp.role_id WHERE r.school_id IS NULL;
  IF v <> 127 THEN RAISE EXCEPTION 'Expected 127 global role-permission mappings, got %', v; END IF;

  SELECT count(*) INTO v FROM public.currency_definitions;
  IF v <> 11 THEN RAISE EXCEPTION 'Expected 11 currency definitions, got %', v; END IF;

  IF (SELECT count(*) FROM private.school_student_counters) <> 0
    OR (SELECT count(*) FROM public.schools) <> 0
    OR (SELECT count(*) FROM public.students) <> 0
    OR (SELECT count(*) FROM public.guardians) <> 0
    OR (SELECT count(*) FROM public.staff) <> 0
    OR (SELECT count(*) FROM public.student_enrolments) <> 0
    OR (SELECT count(*) FROM public.school_memberships) <> 0
  THEN RAISE EXCEPTION 'Baseline must not seed production tenant or people records'; END IF;

  IF NOT EXISTS (SELECT 1 FROM information_schema.columns
    WHERE table_schema='public' AND table_name='schools' AND column_name='school_code' AND is_nullable='NO')
  THEN RAISE EXCEPTION 'schools.school_code must exist and be NOT NULL'; END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_indexes
    WHERE schemaname='public' AND indexname='schools_school_code_uidx')
  THEN RAISE EXCEPTION 'Missing schools_school_code_uidx'; END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_indexes
    WHERE schemaname='public' AND indexname='students_school_id_student_number_key')
  THEN RAISE EXCEPTION 'Missing unique student-number index'; END IF;

  IF NOT has_schema_privilege('authenticated','private','USAGE')
    OR has_schema_privilege('anon','private','USAGE')
    OR has_schema_privilege('service_role','private','USAGE')
  THEN RAISE EXCEPTION 'Private schema USAGE grants do not match the live baseline'; END IF;

  IF has_table_privilege('anon','public.staff_employment','SELECT')
    OR has_table_privilege('authenticated','public.staff_employment','SELECT')
    OR has_column_privilege('authenticated','public.staff_employment','restricted_notes','SELECT')
    OR NOT has_column_privilege('authenticated','public.staff_employment','job_title','SELECT')
  THEN RAISE EXCEPTION 'staff_employment column-level SELECT restriction is incorrect'; END IF;

  IF has_function_privilege('anon','public.provision_school_for_current_user(text,text,text,text,text,text)','EXECUTE')
    OR NOT has_function_privilege('authenticated','public.provision_school_for_current_user(text,text,text,text,text,text)','EXECUTE')
  THEN RAISE EXCEPTION 'School provisioning RPC grants are incorrect'; END IF;

  IF has_function_privilege('anon','private.has_school_permission(uuid,text)','EXECUTE')
    OR NOT has_function_privilege('authenticated','private.has_school_permission(uuid,text)','EXECUTE')
  THEN RAISE EXCEPTION 'Permission helper grants are incorrect'; END IF;

  IF has_function_privilege('anon','private.is_school_member(uuid)','EXECUTE')
    OR NOT has_function_privilege('authenticated','private.is_school_member(uuid)','EXECUTE')
  THEN RAISE EXCEPTION 'Membership helper grants are incorrect'; END IF;

  IF NOT has_function_privilege('anon','public.assign_school_code()','EXECUTE')
    OR NOT has_function_privilege('authenticated','public.assign_school_code()','EXECUTE')
  THEN RAISE EXCEPTION 'School-code trigger function default grants are incorrect'; END IF;

  IF has_function_privilege('anon','public.assign_student_number()','EXECUTE')
    OR has_function_privilege('authenticated','public.assign_student_number()','EXECUTE')
    OR NOT has_function_privilege('service_role','public.assign_student_number()','EXECUTE')
  THEN RAISE EXCEPTION 'Student-number trigger function grants are incorrect'; END IF;

  IF has_function_privilege('authenticated','private.prevent_school_reassignment()','EXECUTE')
  THEN RAISE EXCEPTION 'School-reassignment trigger function must not be callable by authenticated users'; END IF;

  IF has_table_privilege('anon','private.school_student_counters','SELECT')
    OR has_table_privilege('authenticated','private.school_student_counters','SELECT')
    OR has_table_privilege('service_role','private.school_student_counters','SELECT')
  THEN RAISE EXCEPTION 'Private student counter table must not be directly selectable by API roles'; END IF;

  IF NOT has_table_privilege('anon','public.schools','MAINTAIN')
    OR NOT has_table_privilege('authenticated','public.schools','MAINTAIN')
  THEN RAISE EXCEPTION 'PostgreSQL 17 public table default MAINTAIN privilege parity failed'; END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_extension WHERE extname='pgcrypto')
    OR NOT EXISTS (SELECT 1 FROM pg_extension WHERE extname='uuid-ossp')
  THEN RAISE EXCEPTION 'Required pgcrypto or uuid-ossp extension is missing'; END IF;

  RAISE NOTICE 'XEN current-state baseline assertions passed.';
END
$$;
