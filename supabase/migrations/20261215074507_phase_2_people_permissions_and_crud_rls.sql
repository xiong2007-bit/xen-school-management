-- Phase 2 production authorization and people-record write policies.
create or replace function private.has_school_permission(p_school_id uuid,p_permission_key text)
returns boolean language sql stable security definer set search_path = ''
as $function$
select (select auth.uid()) is not null and exists(
 select 1 from public.school_memberships sm
 join public.membership_roles mr on mr.membership_id=sm.id and mr.school_id=sm.school_id
 join public.roles r on r.id=mr.role_id and (r.school_id is null or r.school_id=sm.school_id)
 join public.role_permissions rp on rp.role_id=r.id
 join public.permissions p on p.id=rp.permission_id
 where sm.school_id=p_school_id and sm.user_id=(select auth.uid()) and sm.status='active'
 and mr.valid_from<=now() and (mr.valid_until is null or mr.valid_until>now())
 and r.status='active' and p.permission_key=p_permission_key
);
$function$;
revoke all on function private.has_school_permission(uuid,text) from public,anon;
grant usage on schema private to authenticated;
grant execute on function private.has_school_permission(uuid,text) to authenticated;

insert into public.permissions(permission_key,description)
select v.permission_key,v.description from (values
 ('staff.view','View staff directory and non-restricted employment details'),
 ('staff.manage','Create, update and deactivate staff records and employment details')
) v(permission_key,description)
where not exists(select 1 from public.permissions p where p.permission_key=v.permission_key);
insert into public.role_permissions(role_id,permission_id)
select r.id,p.id from public.roles r join public.permissions p on p.permission_key in ('staff.view','staff.manage')
where r.role_key in ('school_owner','school_admin') and r.status='active'
and not exists(select 1 from public.role_permissions rp where rp.role_id=r.id and rp.permission_id=p.id);

drop policy if exists tenant_select on public.students;
create policy students_view_permission on public.students for select to authenticated using(private.has_school_permission(school_id,'students.view'));
drop policy if exists tenant_select on public.guardians;
create policy guardians_manage_read on public.guardians for select to authenticated using(private.has_school_permission(school_id,'guardians.manage'));
drop policy if exists tenant_select on public.guardian_student_links;
create policy guardian_links_manage_read on public.guardian_student_links for select to authenticated using(private.has_school_permission(school_id,'guardians.manage'));
drop policy if exists tenant_select on public.staff;
create policy staff_view_permission on public.staff for select to authenticated using(private.has_school_permission(school_id,'staff.view'));
drop policy if exists tenant_select on public.staff_employment;
create policy staff_employment_view_permission on public.staff_employment for select to authenticated using(private.has_school_permission(school_id,'staff.view'));
drop policy if exists tenant_select on public.student_enrolments;
create policy enrolments_view_permission on public.student_enrolments for select to authenticated using(private.has_school_permission(school_id,'students.view'));

create policy students_insert_permission on public.students for insert to authenticated with check(private.has_school_permission(school_id,'students.manage'));
create policy students_update_permission on public.students for update to authenticated using(private.has_school_permission(school_id,'students.manage')) with check(private.has_school_permission(school_id,'students.manage'));
create policy guardians_insert_permission on public.guardians for insert to authenticated with check(private.has_school_permission(school_id,'guardians.manage'));
create policy guardians_update_permission on public.guardians for update to authenticated using(private.has_school_permission(school_id,'guardians.manage')) with check(private.has_school_permission(school_id,'guardians.manage'));

create policy guardian_links_insert_permission on public.guardian_student_links for insert to authenticated with check(
 private.has_school_permission(school_id,'guardians.manage')
 and exists(select 1 from public.guardians g where g.id=guardian_id and g.school_id=school_id)
 and exists(select 1 from public.students s where s.id=student_id and s.school_id=school_id));
create policy guardian_links_update_permission on public.guardian_student_links for update to authenticated using(private.has_school_permission(school_id,'guardians.manage')) with check(
 private.has_school_permission(school_id,'guardians.manage')
 and exists(select 1 from public.guardians g where g.id=guardian_id and g.school_id=school_id)
 and exists(select 1 from public.students s where s.id=student_id and s.school_id=school_id));

create policy staff_insert_permission on public.staff for insert to authenticated with check(private.has_school_permission(school_id,'staff.manage'));
create policy staff_update_permission on public.staff for update to authenticated using(private.has_school_permission(school_id,'staff.manage')) with check(private.has_school_permission(school_id,'staff.manage'));
create policy staff_employment_insert_permission on public.staff_employment for insert to authenticated with check(
 private.has_school_permission(school_id,'staff.manage')
 and exists(select 1 from public.staff s where s.id=staff_id and s.school_id=school_id));
create policy staff_employment_update_permission on public.staff_employment for update to authenticated using(private.has_school_permission(school_id,'staff.manage')) with check(
 private.has_school_permission(school_id,'staff.manage')
 and exists(select 1 from public.staff s where s.id=staff_id and s.school_id=school_id));

create policy enrolments_insert_permission on public.student_enrolments for insert to authenticated with check(
 private.has_school_permission(school_id,'enrolments.manage')
 and exists(select 1 from public.students s where s.id=student_id and s.school_id=school_id));
create policy enrolments_update_permission on public.student_enrolments for update to authenticated using(private.has_school_permission(school_id,'enrolments.manage')) with check(
 private.has_school_permission(school_id,'enrolments.manage')
 and exists(select 1 from public.students s where s.id=student_id and s.school_id=school_id));

revoke select on public.staff_employment from anon,authenticated;
grant select(id,school_id,staff_id,department_id,job_title,supervisor_staff_id,start_date,end_date,employment_type,created_at)
on public.staff_employment to authenticated;
