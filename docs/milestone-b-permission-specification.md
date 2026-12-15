# Milestone B — permission and implementation specification

## Verified existing authorization model

The database already has a normalized tenant RBAC catalog:
- `school_memberships` connects an authenticated user to a school and has an active status.
- `membership_roles` assigns one or more tenant roles to a membership.
- `roles` contains global templates and tenant-specific roles.
- `role_permissions` connects roles to permission records.
- `permissions` contains the permission key catalog.

The existing helper `private.is_school_member(uuid)` checks active membership only. It does not check a specific permission.

The inspected RLS policies on the core Phase 2 tables currently provide SELECT only. Do not treat school membership alone as sufficient write authorization.

## Existing permission keys relevant to Phase 2

| Permission | Existing description / use |
|---|---|
| `students.view` | View student records within authorized scope |
| `students.manage` | Create and update student records |
| `guardians.manage` | Manage guardian records and relationship verification |
| `admissions.manage` | Manage admissions applications and offers |
| `enrolments.manage` | Manage enrolments and class placement |
| `users.manage` | Invite, suspend and manage school users |

Observed role-template assignments include:
- `school_owner`: `students.view`, `students.manage`, `guardians.manage`
- `school_admin`: `students.view`, `students.manage`, `guardians.manage`
- `admissions_officer`: `students.view`, `students.manage`, `guardians.manage`, `admissions.manage`, `enrolments.manage`
- `teacher`: `students.view` only
- `bursar`: no student/guardian management permission in the observed template

The current catalog does not contain a dedicated `staff.manage` permission. `users.manage` is described as account/membership administration and must not silently be repurposed as authority to edit HR/staff records.

## Required role/permission design decision

Before staff writes are enabled, add a dedicated `staff.manage` permission through a reviewed migration and assign it explicitly to the intended roles (recommended default: school_owner and school_admin only). Do not grant it to teachers or bursars by implication.

For student and guardian data, enforce the existing permission keys in the database, not only in React. The intended baseline is:
- Student read: active school membership plus `students.view`.
- Student create/update/archive: active school membership plus `students.manage`.
- Guardian and guardian-link create/update/verification: active school membership plus `guardians.manage`.
- Staff and employment create/update/deactivate: active school membership plus the new `staff.manage`.

The permissions above are an implementation proposal based on the current catalog; the database policy migration must verify role grants, scope, validity windows, and status at execution time.

## Policy implementation requirements

Implement a private-schema permission-check function that:
1. Requires a non-null `auth.uid()`.
2. Confirms an active membership for the target school.
3. Joins that membership's active, currently valid role assignments to roles, role_permissions, and permissions.
4. Confirms the requested permission key.
5. Uses a fixed empty search_path and fully qualified object names.
6. Is not exposed through the public Data API; revoke default PUBLIC execution and grant only the minimum required role access for RLS evaluation.
7. Does not trust user-editable auth metadata or client-provided role claims.

For each target table:
- Keep tenant-scoped SELECT access, strengthened with the correct view permission.
- INSERT policy must use a permission predicate in WITH CHECK and validate the new row's school_id.
- UPDATE policy must use the permission predicate in both USING and WITH CHECK; prevent changing school_id.
- Prefer status-based deactivation over hard deletion to preserve historical links and enrolments.
- For guardian links, validate that both guardian and student belong to the same school using existing composite foreign keys and policy checks.
- Do not expose or include `staff_employment.restricted_notes` in general staff forms or broad staff read access. Design separate restricted access before using that column.

## Migration and test blockers

The live database reports 13 applied migration versions, but the repository currently contains only the final verified-owner provisioning SQL file. The first 12 historical migration source files are absent from the repo. Do not create a guessed baseline or replay reconstructed DDL against production. Recover authoritative migration sources or perform a schema-diff/reconciliation exercise in an isolated database before adding a new migration.

The project development-branch creation was attempted but requires cost confirmation. No branch database was created and no production database changes were made.

## Milestone B release tests

- Owner/admin/admissions officer with the relevant permission can perform permitted operations in their own school.
- Teacher can read permitted student scope but cannot create, edit, archive, or manage guardians.
- Bursar cannot modify student or guardian identity records.
- Users with no staff.manage permission cannot modify staff/employment.
- A user from School A cannot read or mutate School B rows, even with a guessed UUID.
- Inserts and updates cannot attach a record or relationship to another school.
- Expired role grants, inactive roles, and revoked memberships stop granting access.
- Duplicate student and staff numbers are rejected within a school.
- Guardian visibility and pick-up permissions default to false and are changed only by an authorized guardian manager.
- Staff restricted notes are inaccessible through ordinary staff directory queries.
