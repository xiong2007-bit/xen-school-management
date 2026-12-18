-- XEN SCHOOL MANAGEMENT: generated school identifiers and student numbers.
-- This file records the live database migration already applied to the production project.
-- School UUID primary keys remain unchanged; school_code is the human-readable identifier.

create sequence if not exists public.school_code_seq;

alter table public.schools add column if not exists school_code text;

update public.schools
set school_code = 'XEN-SCH-' || lpad(nextval('public.school_code_seq')::text, 6, '0')
where school_code is null;

alter table public.schools alter column school_code set not null;

create unique index if not exists schools_school_code_uidx
  on public.schools (school_code);

create or replace function public.assign_school_code()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    new.school_code := 'XEN-SCH-' || lpad(nextval('public.school_code_seq')::text, 6, '0');
  elsif new.school_code is distinct from old.school_code then
    raise exception 'School ID is immutable';
  end if;
  return new;
end;
$$;

drop trigger if exists schools_assign_school_code on public.schools;
create trigger schools_assign_school_code
before insert or update of school_code on public.schools
for each row execute function public.assign_school_code();

create table if not exists private.school_student_counters (
  school_id uuid primary key references public.schools(id) on delete cascade,
  last_value bigint not null default 0 check (last_value >= 0)
);
alter table private.school_student_counters enable row level security;
revoke all on private.school_student_counters from public, anon, authenticated;

insert into private.school_student_counters (school_id, last_value)
select s.id,
       coalesce(max(nullif(regexp_replace(st.student_number, '^.*-STU-', ''), '')::bigint), 0)
from public.schools s
left join public.students st on st.school_id = s.id
where st.student_number ~ (s.school_code || '-STU-[0-9]+$')
group by s.id
on conflict (school_id) do update
set last_value = greatest(private.school_student_counters.last_value, excluded.last_value);

create or replace function public.assign_student_number()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_school_code text;
  v_next bigint;
begin
  select school_code into v_school_code
  from public.schools
  where id = new.school_id;

  if v_school_code is null then
    raise exception 'A valid school is required to generate the student number';
  end if;

  insert into private.school_student_counters (school_id, last_value)
  values (new.school_id, 1)
  on conflict (school_id) do update
    set last_value = private.school_student_counters.last_value + 1
  returning last_value into v_next;

  new.student_number := v_school_code || '-STU-' || lpad(v_next::text, 6, '0');
  return new;
end;
$$;

revoke all on function public.assign_student_number() from public, anon, authenticated;

drop trigger if exists students_assign_student_number on public.students;
create trigger students_assign_student_number
before insert on public.students
for each row execute function public.assign_student_number();

create or replace function private.prevent_school_reassignment()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if new.school_id is distinct from old.school_id then
    raise exception 'school_id is immutable; records cannot be reassigned between schools'
      using errcode = '42501';
  end if;
  return new;
end;
$$;

revoke all on function private.prevent_school_reassignment() from public, anon, authenticated;

do $$
declare
  t text;
begin
  foreach t in array array[
    'students','guardians','guardian_student_links','staff','staff_employment'
  ] loop
    execute format('drop trigger if exists prevent_school_reassignment on public.%I', t);
    execute format(
      'create trigger prevent_school_reassignment before update of school_id on public.%I for each row execute function private.prevent_school_reassignment()',
      t
    );
  end loop;
end;
$$;
