-- Correctly qualify the outer school_id in cross-table integrity checks.
drop policy if exists guardian_links_insert_permission on public.guardian_student_links;
create policy guardian_links_insert_permission on public.guardian_student_links for insert to authenticated with check(
 private.has_school_permission(guardian_student_links.school_id,'guardians.manage')
 and exists(select 1 from public.guardians g where g.id=guardian_student_links.guardian_id and g.school_id=guardian_student_links.school_id)
 and exists(select 1 from public.students s where s.id=guardian_student_links.student_id and s.school_id=guardian_student_links.school_id));
drop policy if exists guardian_links_update_permission on public.guardian_student_links;
create policy guardian_links_update_permission on public.guardian_student_links for update to authenticated using(private.has_school_permission(guardian_student_links.school_id,'guardians.manage')) with check(
 private.has_school_permission(guardian_student_links.school_id,'guardians.manage')
 and exists(select 1 from public.guardians g where g.id=guardian_student_links.guardian_id and g.school_id=guardian_student_links.school_id)
 and exists(select 1 from public.students s where s.id=guardian_student_links.student_id and s.school_id=guardian_student_links.school_id));
drop policy if exists staff_employment_insert_permission on public.staff_employment;
create policy staff_employment_insert_permission on public.staff_employment for insert to authenticated with check(
 private.has_school_permission(staff_employment.school_id,'staff.manage')
 and exists(select 1 from public.staff s where s.id=staff_employment.staff_id and s.school_id=staff_employment.school_id));
drop policy if exists staff_employment_update_permission on public.staff_employment;
create policy staff_employment_update_permission on public.staff_employment for update to authenticated using(private.has_school_permission(staff_employment.school_id,'staff.manage')) with check(
 private.has_school_permission(staff_employment.school_id,'staff.manage')
 and exists(select 1 from public.staff s where s.id=staff_employment.staff_id and s.school_id=staff_employment.school_id));
drop policy if exists enrolments_insert_permission on public.student_enrolments;
create policy enrolments_insert_permission on public.student_enrolments for insert to authenticated with check(
 private.has_school_permission(student_enrolments.school_id,'enrolments.manage')
 and exists(select 1 from public.students s where s.id=student_enrolments.student_id and s.school_id=student_enrolments.school_id));
drop policy if exists enrolments_update_permission on public.student_enrolments;
create policy enrolments_update_permission on public.student_enrolments for update to authenticated using(private.has_school_permission(student_enrolments.school_id,'enrolments.manage')) with check(
 private.has_school_permission(student_enrolments.school_id,'enrolments.manage')
 and exists(select 1 from public.students s where s.id=student_enrolments.student_id and s.school_id=student_enrolments.school_id));
