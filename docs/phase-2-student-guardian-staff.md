# Phase 2 — Student, Guardian & Staff Management

Status: implementation planning and schema/security gate. No production database changes have been made.

## Scope

Deliver working school-scoped workflows for:
- Student records: register, list, search, view, edit, and archive/deactivate.
- Guardian records: create and maintain guardian contact details.
- Student–guardian relationships: link multiple guardians to a student, record relationship, contact permissions, collection permissions, verification state, and validity dates.
- Staff directory: create, list, search, view, edit, and deactivate staff.
- Employment details: record job title, employment type, start/end dates, department, and supervisor where supported by the existing schema.
- Role-aware access, validation, loading/error/empty states, and audit-ready operations.

## Existing implementation and schema observations

- The current web application has a read-only student directory. The existing workspace loader fetches students, classes, and attendance.
- Existing public tables include `students`, `guardians`, `guardian_student_links`, `staff`, `staff_employment`, and `student_enrolments`.
- The `students` table already has student number, legal/preferred names, date of birth, sex, status, admission date, and leaving date.
- The `guardians` table has school scope, optional profile link, names, email, phone, and preferred contact method.
- `guardian_student_links` carries relationship, verification status, academic/attendance/finance visibility, messaging and pick-up permissions, and validity dates.
- `staff` has school scope, staff number, optional profile link, names, email, phone, and status. `staff_employment` contains job title, department, supervisor, dates, and employment type.
- The database currently has 13 applied migrations. The repository migration folder does not yet contain the full exact migration history. This must be reconciled before any schema change.

## Critical security gate

The inspected RLS policies on `students`, `guardians`, `guardian_student_links`, `staff`, `staff_employment`, and `student_enrolments` currently provide tenant-scoped SELECT access only. No INSERT, UPDATE, or DELETE policies were present for these tables in the inspection.

Therefore, the application must not assume that authenticated school membership grants write access. Do not ship client-side writes until the write authorization model is designed and tested. Do not add broad membership-only write policies, and do not bypass RLS with a service-role key in the browser.

## Required implementation sequence

1. Reconcile all 13 live migration versions with the repository and restore a reproducible migration baseline without resetting or recreating production data.
2. Document the exact role/permission matrix for school_owner, school_admin, teacher, and bursar, including which roles can read or modify student, guardian, and staff records.
3. Design tenant-scoped INSERT/UPDATE/soft-archive policies and relationship integrity checks using the existing membership/permission model. Include both USING and WITH CHECK for updates. Confirm whether delete should be prohibited in favor of status-based archival.
4. Add integration tests for two-school isolation, unauthorized roles, cross-school foreign keys, duplicate student/staff numbers, guardian relationship permissions, and revoked membership.
5. Implement the web workflows against the existing schema; keep sensitive health, safeguarding, and restricted employment notes outside the general student/staff forms.
6. Verify build, browser flows, RLS behavior, and Supabase Security Advisor before merging.
7. Deploy only after review and successful tests; production schema changes require a reviewed migration and explicit release gate.

## Acceptance criteria

- A school owner/admin can create, view, edit, and deactivate records within their own school according to the approved permission matrix.
- A user from another school cannot enumerate, read, change, or associate records from that school.
- Student numbers and staff numbers are unique within a school and validation errors are understandable.
- One student can have multiple guardians and one guardian can be linked to multiple students within the same school.
- Guardian visibility, messaging, and pick-up permissions are explicit and default to least privilege.
- Deactivation preserves historical enrolment, guardian, and employment records.
- No service-role secret is present in the browser bundle.
- All new schema changes are represented by reproducible migrations and tested against a non-production environment before production.

## Out of scope for this phase

Class creation, timetable building, attendance marking, examinations/results, fee collection, parent/student portals, payroll, health records, and safeguarding case management remain in their respective later milestones.
