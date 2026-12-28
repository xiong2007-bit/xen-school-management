-- Milestone B: generated staff identifiers and atomic people workflows.
-- Review and apply only through the approved migration process. This file has NOT
-- been applied to any Supabase project.

create table if not exists private.school_staff_counters (
  school_id uuid primary key references public.schools(id) on delete cascade,
  last_value bigint not null default 0 check (last_value >= 0)
);
alter table private.school_staff_counters enable row level security;
revoke all on private.school_staff_counters from public, anon, authenticated;

create or replace function public.assign_staff_number()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_school_code text;
  v_next bigint;
begin
  select s.school_code into v_school_code
  from public.schools s
  where s.id = new.school_id;

  if v_school_code is null then
    raise exception 'A valid school is required to generate the staff number';
  end if;

  insert into private.school_staff_counters (school_id, last_value)
  values (new.school_id, 1)
  on conflict (school_id) do update
    set last_value = private.school_staff_counters.last_value + 1
  returning last_value into v_next;

  new.staff_number := v_school_code || '-STF-' || lpad(v_next::text, 6, '0');
  return new;
end;
$function$;

revoke all on function public.assign_staff_number() from public, anon, authenticated;
drop trigger if exists staff_assign_staff_number on public.staff;
create trigger staff_assign_staff_number
before insert on public.staff
for each row execute function public.assign_staff_number();

-- Split guardian read access from guardian management. Roles that already have
-- guardians.manage inherit the narrower guardians.view permission.
insert into public.permissions(permission_key, description)
values ('guardians.view', 'View guardian directory and permitted relationship details')
on conflict (permission_key) do nothing;

insert into public.role_permissions(role_id, permission_id)
select rp.role_id, p.id
from public.role_permissions rp
join public.permissions manage_permission
  on manage_permission.id = rp.permission_id
 and manage_permission.permission_key = 'guardians.manage'
cross join public.permissions p
where p.permission_key = 'guardians.view'
on conflict do nothing;

drop policy if exists guardians_manage_read on public.guardians;
drop policy if exists guardians_view_permission on public.guardians;
create policy guardians_view_permission
on public.guardians for select to authenticated
using (private.has_school_permission(school_id, 'guardians.view'));

drop policy if exists guardian_links_manage_read on public.guardian_student_links;
drop policy if exists guardian_links_view_permission on public.guardian_student_links;
create policy guardian_links_view_permission
on public.guardian_student_links for select to authenticated
using (private.has_school_permission(school_id, 'guardians.view'));

-- Each function is SECURITY INVOKER: table grants and RLS remain authoritative.
-- Both inserts in each workflow succeed or roll back together.
create or replace function public.create_guardian_with_optional_student_link(
  p_school_id uuid,
  p_first_name text,
  p_last_name text,
  p_email text default null,
  p_phone text default null,
  p_preferred_contact_method text default null,
  p_student_id uuid default null,
  p_relationship text default 'parent'
)
returns jsonb
language plpgsql
security invoker
set search_path = ''
as $function$
declare
  v_guardian_id uuid;
  v_link_id uuid;
begin
  insert into public.guardians (
    school_id, first_name, last_name, email, phone, preferred_contact_method
  ) values (
    p_school_id, btrim(p_first_name), btrim(p_last_name),
    nullif(btrim(coalesce(p_email, '')), ''),
    nullif(btrim(coalesce(p_phone, '')), ''),
    nullif(btrim(coalesce(p_preferred_contact_method, '')), '')
  )
  returning id into v_guardian_id;

  if p_student_id is not null then
    insert into public.guardian_student_links (
      school_id, guardian_id, student_id, relationship, verification_status,
      can_view_academic, can_view_attendance, can_view_finance,
      can_receive_messages, can_pick_up, valid_from
    ) values (
      p_school_id, v_guardian_id, p_student_id,
      coalesce(nullif(btrim(p_relationship), ''), 'parent'), 'pending',
      false, false, false, false, false, current_date
    )
    returning id into v_link_id;
  end if;

  return jsonb_build_object(
    'guardian_id', v_guardian_id,
    'guardian_student_link_id', v_link_id
  );
end;
$function$;

create or replace function public.create_staff_with_optional_employment(
  p_school_id uuid,
  p_first_name text,
  p_last_name text,
  p_email text default null,
  p_phone text default null,
  p_job_title text default null,
  p_start_date date default current_date,
  p_employment_type text default 'permanent'
)
returns jsonb
language plpgsql
security invoker
set search_path = ''
as $function$
declare
  v_staff_id uuid;
  v_staff_number text;
  v_employment_id uuid;
begin
  insert into public.staff (
    school_id, first_name, last_name, email, phone, status
  ) values (
    p_school_id, btrim(p_first_name), btrim(p_last_name),
    nullif(btrim(coalesce(p_email, '')), ''),
    nullif(btrim(coalesce(p_phone, '')), ''), 'active'
  )
  returning id, staff_number into v_staff_id, v_staff_number;

  if nullif(btrim(coalesce(p_job_title, '')), '') is not null then
    insert into public.staff_employment (
      school_id, staff_id, job_title, start_date, employment_type
    ) values (
      p_school_id, v_staff_id, btrim(p_job_title),
      coalesce(p_start_date, current_date),
      coalesce(nullif(btrim(p_employment_type), ''), 'permanent')
    )
    returning id into v_employment_id;
  end if;

  return jsonb_build_object(
    'staff_id', v_staff_id,
    'staff_number', v_staff_number,
    'employment_id', v_employment_id
  );
end;
$function$;

revoke all on function public.create_guardian_with_optional_student_link(uuid,text,text,text,text,text,uuid,text) from public, anon;
revoke all on function public.create_staff_with_optional_employment(uuid,text,text,text,text,text,date,text) from public, anon;
grant execute on function public.create_guardian_with_optional_student_link(uuid,text,text,text,text,text,uuid,text) to authenticated;
grant execute on function public.create_staff_with_optional_employment(uuid,text,text,text,text,text,date,text) to authenticated;
