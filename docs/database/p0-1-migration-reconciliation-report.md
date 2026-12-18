# P0.1 — Migration Reconciliation Evidence Report

**Project:** XEN SCHOOL MANAGEMENT  
**Date:** 16 December 2026  
**Status:** Investigation complete; reconciliation design in progress  
**Branch:** `remediation/p0-1-migration-reconciliation`  
**Production changes:** None  
**Data changes:** None

## 1. Executive finding

The live Supabase database has 17 applied migration-history entries. The current `main` branch has four substantive SQL files in `supabase/migrations/`. The live schema is therefore not reproducible from the current repository migration directory.

This is not only a missing-file problem. At least one committed migration has a different version and SQL body from the corresponding live migration, and two live identifier-hardening migrations do not have matching individual source files in the migration directory.

**Do not run `supabase db push`, replay the current migration directory against production, reset production, or mark migrations as applied as a shortcut.** The repository files and live database must first be reconciled against catalog evidence.

## 2. Evidence captured

### 2.1 Live migration history

Read from the Supabase migration ledger on 16 December 2026:

| Version | Applied migration name |
|---|---|
| 20261121044705 | 0001_foundation_people_academics_attendance_assessment |
| 20261121044840 | 0002_admissions_school_finance_core |
| 20261121044935 | 0003_cms_portals_communications |
| 20261121045010 | 0004_optional_services_restricted_health |
| 20261121045032 | 0005_saas_billing_and_operations |
| 20261121045103 | 0006_accounting_fx_and_bank_reconciliation |
| 20261121045124 | 0007_foreign_key_indexes |
| 20261121045151 | 0008_rls_membership_helper_fix |
| 20261121045254 | 0009_additional_blueprint_tables |
| 20261121045424 | 0010_global_role_and_permission_catalog |
| 20261121045438 | 0011_default_role_permission_templates |
| 20261121045447 | 0012_currency_reference_seed |
| 20261121052345 | v1_verified_school_owner_provisioning |
| 20261215074507 | phase_2_people_permissions_and_crud_rls |
| 20261215074518 | phase_2_fix_school_scoped_link_checks |
| 20261215081432 | phase_2_school_id_and_student_number_generation_hardening |
| 20261215081534 | phase_2_enforce_server_generated_school_codes |


### 2.2 Current repository migration directory

The current `main` branch contains these four substantive migration files:

- `20261121051000_v1_verified_school_owner_provisioning.sql`
- `20261215074507_phase_2_people_permissions_and_crud_rls.sql`
- `20261215074518_phase_2_fix_school_scoped_link_checks.sql`
- `20261215103000_generated_school_and_student_identifiers.sql`

The current directory does not contain authored source files for the first twelve bootstrap migrations or individual source files for the two live identifier-hardening migration versions.

### 2.3 Proven source mismatches

1. **School-owner provisioning:** the repository file is versioned `20261121051000`; the live ledger records the same migration name at `20261121052345`. The committed file is not byte-for-byte/semantically identical to the live function definition: the live function includes an additional active-membership existence block (currently a no-op) that is absent from the committed file.
2. **People permissions and CRUD RLS:** repository file timestamp and name match the live ledger entry at `20261215074507`.
3. **School-scoped link checks:** repository file timestamp and name match the live ledger entry at `20261215074518`.
4. **Identifier hardening:** the live ledger records two migrations at `20261215081432` and `20261215081534`. The repository instead contains a later combined file at `20261215103000`. The combined file must not be assumed to be an exact replacement for both applied migrations without a catalog-level comparison.

Catalog inspection confirms live objects including:

- `public.assign_school_code()`
- `public.assign_student_number()`
- `private.prevent_school_reassignment()`
- `public.schools_assign_school_code` trigger
- `public.students_assign_student_number` trigger
- school-reassignment prevention triggers on students, guardians, guardian-student links, staff and staff employment
- `private.school_student_counters`
- non-null school/student human-readable identifiers and uniqueness indexes

The live function definitions and trigger definitions are evidence of deployed state; they are not substitutes for the complete original migration source.

### 2.4 Reconstructed schema snapshot

The repository contains four catalog-reconstructed SQL files under `supabase/schema-snapshot/` (tables; constraints; indexes/RLS/policies; functions/reference seed).

Repository documentation explicitly says these are reconstructed catalog snapshots, not validated executable migrations. Git history also records that reconstructed SQL was removed from the migration queue to avoid accidental application. These files must remain outside `supabase/migrations/` until independently reviewed, corrected and tested. They are useful evidence, not authoritative authored history.

### 2.5 Current live database counts

Read-only catalog/data queries returned:

| Measure | Live result |
|---|---:|
| Public base tables | 209 |
| Public tables with RLS enabled | 209 |
| Public RLS policies | 183 |
| Schools | 2 |
| Students | 5 |
| Guardians | 5 |
| Staff | 4 |
| Student enrolments | 0 |
| School memberships | 2 |

Several historical 21 November documents still contain the earlier 13-migration, 171-policy and no-record figures. Current summary documents are being synchronised in this remediation branch; the dated historical notes remain as an audit trail and are superseded by the 16 December update.

## 3. Root cause classification

- **Missing historical source:** the original twelve bootstrap SQL files are not present in the current migration directory. The schema snapshot is reconstructed and does not establish their exact original SQL.
- **Version mismatch:** the provisioning migration filename version differs from the live ledger version.
- **Source drift:** the committed provisioning SQL differs from the live function definition.
- **Unrepresented live changes:** two identifier-hardening migration versions do not have matching individual source files in the migration directory.
- **Documentation drift:** current database status documents understate the live migration, policy and data counts.
- **Reproducibility not demonstrated:** no clean empty-database replay has been evidenced.

## 4. Safe reconciliation strategy

### Phase A — Preserve and capture

1. Preserve the production database and its existing data; do not reset or rewrite migration history.
2. Capture a fresh schema-only baseline from the live catalog, including schemas, extensions, tables, columns, defaults, constraints, indexes, sequences, policies, grants, functions, triggers, views and reference data. Use an explicitly remote-targeted, read-only dump for this capture; Supabase CLI v3 database commands default to local unless a remote target is specified.
3. Do not use `supabase db pull` against production as a casual export step: the documented workflow creates a baseline migration and records it as applied in the remote migration history. Any such ledger change requires its own reviewed change plan and explicit approval.
4. Capture migration-ledger rows independently and verify every version/name pair before finalising the manifest.
5. Record row counts and integrity checks for the live school, student, guardian, staff and enrolment records.

### Phase B — Recover and classify sources

1. Search repository history, PRs, workflow artefacts and approved project documents for the original twelve migration sources.
2. Compare each recovered source with the live catalog. A source is authoritative only when its relationship to the deployed objects can be demonstrated.
3. Compare both identifier-hardening ledger entries with the current catalog and the combined repository file.
4. Keep unrecoverable source SQL explicitly labelled as unrecovered; do not fabricate original migration history.

### Phase C — Establish a reproducible baseline

1. Build a clean-install baseline from verified catalog definitions and approved design decisions, with ordered dependencies.
2. Keep the baseline separate from the historical migration ledger. Clearly document whether it is a new-install baseline, an upgrade path, or both.
3. Validate the baseline on a disposable PostgreSQL/Supabase environment. Do not use production for clean replay.
4. Compare the resulting schema against the live catalog, including policies, grants, function security modes, triggers, extensions and reference rows.
5. Only after the clean replay and schema diff pass, publish a reviewed migration manifest and an explicit upgrade strategy for existing installations.

### Phase D — Documentation and release gate

1. Update `docs/database/live-project-bootstrap-status.md`, `docs/database/migration-manifest.md`, `supabase/README.md` and the relevant root README sections with verified facts.
2. Add a repeatable verification procedure and evidence for fresh install and upgrade.
3. Require independent review of security-sensitive SQL and confirmation that live records remain intact.
4. Keep Milestone C blocked until P0.1 is accepted and the separate P0.2 tenant-isolation/security gate is passed.

## 5. Hard safety constraints

- No production `DROP`, `TRUNCATE`, reset, restore, destructive `ALTER`, or data rewrite as part of migration reconciliation.
- No manual edits to `supabase_migrations.schema_migrations` to conceal drift.
- No use of `migration repair` or equivalent ledger mutation until the intended source-to-ledger mapping is proven and a rollback/recovery plan is approved.
- No blind replay of reconstructed SQL.
- No service-role credentials or secrets in Git.
- All future schema changes must be created as versioned migrations, reviewed, tested on a disposable database and verified after application.
- Production schema changes require a separate change review and explicit go-ahead after the test evidence is available.

## 6. Acceptance criteria for P0.1

P0.1 is complete only when all of the following are evidenced:

- [ ] The exact 17-row live migration ledger has been independently verified, including the initial seed migration names.
- [ ] Each applied migration is classified as source recovered, source reconstructed-and-verified, or source unrecovered.
- [ ] The live provisioning function and its migration source are reconciled.
- [ ] Both live identifier-hardening migrations are represented by verified source or explicitly superseded by an approved baseline/upgrade design.
- [ ] A clean disposable database can be built from the approved baseline.
- [ ] A schema comparison demonstrates parity for tables, columns, constraints, indexes, sequences, RLS, policies, grants, functions, triggers, views, extensions and required reference data.
- [ ] Upgrade strategy for an existing installation is documented without resetting or rewriting production history.
- [ ] Current documentation matches the verified live state.
- [ ] Existing production school/student/guardian/staff data is confirmed unchanged.
- [ ] Independent technical review signs off the baseline and upgrade plan.

## 7. Work performed for this report

Read-only inspection was performed against GitHub `main` and the Supabase project on 16 December 2026. A dedicated GitHub remediation branch was created from the observed `main` head. This report is the first evidence artefact on that branch.

No Supabase schema, data, migration history, Auth settings, storage, edge functions or production configuration were changed. No production migration was applied.


## 2.6 Detailed catalog comparison against reconstructed snapshots

A second read-only comparison was completed against the live PostgreSQL catalogs.

### Tables and columns

- The reconstructed table snapshot contains all 209 live public table names; no public table name is missing or extra.
- The snapshot contains 1,563 public columns versus 1,564 live public columns. The only column absent from the snapshot is `public.schools.school_code`.
- The live database also has one private table, `private.school_student_counters`, which is not part of the public-table snapshot.
- Both differences are introduced by the identifier-generation work represented in the current combined identifier migration file.

### Constraints

The reconstructed constraint snapshot contains 851 named constraints, matching the 851 live public constraints by name and table:

| Constraint type | Live count |
|---|---:|
| Primary keys | 209 |
| Foreign keys | 445 |
| Unique constraints | 130 |
| Check constraints | 67 |
| **Total** | **851** |

All 851 names and table mappings match. The 67 check constraints also have matching string-literal values; differences found by a simple text comparison are PostgreSQL formatting/parenthesis differences, not identified rule-value changes.

### Indexes

The raw count of 749 live indexes must not be compared directly with the 409 explicit `CREATE INDEX` statements in the snapshot:

- All 409 explicit snapshot index names exist in the live database, and all 409 definitions compared match.
- The additional 340 live index entries comprise 209 primary-key backing indexes, 130 unique-constraint backing indexes, and the standalone unique index `schools_school_code_uidx`.
- The `schools_school_code_uidx` index is introduced by the identifier-generation migration and is therefore correctly absent from the older reconstructed snapshot.

No missing ordinary/secondary index was identified in this name-and-definition comparison.

### RLS policies

The snapshot has 171 policies; the live database has 183.

The difference is fully concentrated in six people-management tables. The older snapshot has one broad `tenant_select` policy on each of:

- `students`
- `guardians`
- `guardian_student_links`
- `staff`
- `staff_employment`
- `student_enrolments`

The live database no longer has those six broad policies. They have been replaced by 18 permission-aware SELECT/INSERT/UPDATE policies represented by the two Phase 2 migration files (`20261215074507` and `20261215074518`). The second migration corrects the qualification of outer-table `school_id` references in cross-table checks. This is a real, expected post-snapshot difference and must be included in any current-state baseline.

### Functions, triggers and private objects

The live database has six application functions across `public` and `private`:

- `private.is_school_member` — present in the reconstructed function snapshot.
- `public.provision_school_for_current_user` — introduced by the provisioning migration; the live body contains an additional no-op active-membership existence block not present in the committed source file.
- `private.has_school_permission` — introduced by the Phase 2 people permissions migration.
- `public.assign_school_code`, `public.assign_student_number`, and `private.prevent_school_reassignment` — represented by the combined identifier-generation migration.

The live database has seven non-internal public triggers: school-code generation/immutability, student-number generation, and five school-reassignment prevention triggers across students, guardians, guardian-student links, staff and staff employment. The private student-counter table is RLS-enabled and has no authenticated/anonymous grants.

### Reference data

The reconstructed seed contains 18 global role templates, 45 permission keys and 11 currency definitions. The live database contains the same 18 global role templates and 11 currencies, plus two permission keys added by Phase 2: `staff.view` and `staff.manage`.

The live database has two additional school-specific owner roles for its two existing schools. These are tenant-provisioning records, not extra global role templates, and should not be hard-coded into a clean-install seed.

### Installed extensions and RLS state

The project has five installed extensions/language entries reported by the catalog: `pgcrypto`, `uuid-ossp`, `supabase_vault`, `pg_stat_statements` and `plpgsql`. The other extensions returned by the extension catalogue are available but not installed.

All 209 public base tables have RLS enabled; none has FORCE ROW LEVEL SECURITY enabled. The Security Advisor currently reports 40 public tables plus the private student-counter table with RLS enabled and no policies. Those tables are default-deny and must not receive blanket tenant policies merely to silence the advisor.

## 2.7 Refined migration-source classification

The evidence supports the following classification:

| Live ledger entries | Repository evidence | Classification |
|---|---|---|
| 20261121044705 through 20261121045447 (12 bootstrap entries) | Reconstructed table, constraint, index/policy and reference-seed snapshots; no original authored SQL files located in the current Git history | Historical source not recovered; catalog reconstruction available, not exact original migration source |
| 20261121052345 `v1_verified_school_owner_provisioning` | Committed file uses version `20261121051000`; live function has an extra no-op block | Source recovered with version mismatch and small body drift; do not claim byte-identical history |
| 20261215074507 `phase_2_people_permissions_and_crud_rls` | Matching committed file | Source recovered; compare final deployed definitions against it |
| 20261215074518 `phase_2_fix_school_scoped_link_checks` | Matching committed file | Source recovered; compare final deployed definitions against it |
| 20261215081432 and 20261215081534 identifier migrations | One combined file at `20261215103000` | Current-state implementation represented, but original per-migration source/version provenance is not preserved |

The four reconstructed snapshots are useful catalog evidence and largely match the pre-Phase-2 table/constraint/index baseline. They are not the complete current schema on their own. The current baseline must combine verified snapshot objects with the post-snapshot migrations and must preserve the exact live policy/function/trigger state.


## 2.8 Privilege and default-ACL inventory

A read-only ACL inspection found:

- `public` schema: `anon`, `authenticated` and `service_role` have USAGE but not CREATE.
- `private` schema: only `authenticated` has application USAGE; `anon` and `service_role` do not.
- Public table privileges are broad: `anon` and `authenticated` have table-level INSERT, UPDATE, DELETE, TRUNCATE, REFERENCES and TRIGGER on the 209 public tables; SELECT is granted on 208 tables. `service_role` has all listed table privileges on all 209 public tables. RLS remains the row-level access control.
- `staff_employment` is the exception for SELECT: table-level SELECT is revoked from `anon` and `authenticated`; authenticated users receive SELECT only on the approved non-restricted columns. `restricted_notes` is not selectable by authenticated users. This column-level restriction must survive any baseline restore.
- Public default ACLs exist for both `postgres` and `supabase_admin`. They grant broad table privileges (including PostgreSQL 17's `MAINTAIN` privilege), sequence privileges and function EXECUTE to the standard API roles. The exact default ACLs must be captured and reviewed; do not assume the restore target's defaults are identical.
- The six application functions have distinct EXECUTE grants: `private.is_school_member` and `private.has_school_permission` are executable by authenticated users; the provisioning RPC is executable by authenticated and service roles; the student-number and reassignment trigger functions have restricted grants; `public.assign_school_code` retains default PUBLIC/anon/authenticated/service-role EXECUTE.
- The live application objects are owned by `postgres`; `public` schema is owned by `pg_database_owner`, and `private` by `postgres`.

The four reconstructed snapshot SQL files contain no GRANT, REVOKE or ALTER DEFAULT PRIVILEGES statements. This is an additional reason they cannot be used alone as a clean-install baseline. The broad grants are recorded here for parity only; they are a separate P0.2 security-review item and must not be silently tightened or widened during P0.1.



## 2.9 Candidate baseline static inventory (not a runtime test)

A non-executing static review of `supabase/baselines/current-state-baseline-candidate.sql` found:

| Statement/object group | Candidate count |
|---|---:|
| Public CREATE TABLE statements | 209 |
| ADD CONSTRAINT statements | 851 |
| Explicit CREATE INDEX statements | 410 |
| CREATE POLICY statements across baseline and policy replacements | 195 |
| DROP POLICY statements for policy replacement | 12 |
| Application CREATE FUNCTION statements | 6 |
| CREATE SEQUENCE statements | 1 |
| RLS enable statements | 210 |
| Public application triggers | 7 (2 explicit plus 5 created by a controlled DO loop) |

The 410 index statements comprise the 409 reconstructed explicit indexes plus the later school-code unique index. The 195 policy creations include the six old policies being replaced and re-created in the Phase 2 sequence; the expected final live policy count is 183.

The candidate contains no `DROP TABLE`, `TRUNCATE` or production-data deletion statement. Its school-provisioning function contains INSERT statements that execute only when a user invokes the RPC after installation; they are not executed during baseline creation. The top-level seed is limited to global roles, permissions, global role-permission mappings and currency definitions. The identifier migration's counter backfill selects from schools and creates no tenant rows on a clean database.

These are static source checks only. They do not prove the SQL parses or replays successfully. The disposable CI replay and assertions must pass before the candidate is promoted.
