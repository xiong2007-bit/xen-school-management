# XEN SCHOOL MANAGEMENT Supabase

## Current live project — verified 16 December 2026

- **Project:** `xen-school`
- **Project ref:** `pdidtgcrubfcacdlvpmx`
- **Region:** `eu-west-1`
- **Database:** PostgreSQL 17
- **Status:** `ACTIVE_HEALTHY`
- **Applied migration-history entries:** 17
- **Repository SQL files in `supabase/migrations/`:** 4

### Current database inventory

| Measure | Live value |
|---|---:|
| Public tables | 209 |
| Private tables | 1 |
| Public tables with RLS enabled | 209 / 209 |
| Public RLS policies | 183 |
| Public constraints | 851 |
| Public indexes | 749 |
| Application functions in public/private | 6 |
| Public non-internal triggers | 7 |
| Installed extensions/language entries | 5 |

The 183 public policies comprise 170 SELECT, 6 INSERT and 7 UPDATE policies. Forty public tables and the private student-counter table have RLS enabled but no policies; these remain default-deny and must not receive blanket policies.

### Current records

- Schools: 2
- Students: 5
- Guardians: 5
- Staff: 4
- Student enrolments: 0
- School memberships: 2

These counts are live records, not a clean-install seed. Never copy production tenant records into a baseline or test seed.

### Reference data

- 18 global role templates
- 2 school-specific owner roles (one per current school)
- 47 permission keys
- 127 global role-permission mappings
- 72 tenant-role permission mappings
- 11 currency definitions

The two school-specific owner roles are created by tenant provisioning and must not be hard-coded into the global reference seed.

## Migration reconciliation — P0.1 in progress

The live migration ledger contains 17 entries. The current repository contains four SQL migration files:

- `20261121051000_v1_verified_school_owner_provisioning.sql`
- `20261215074507_phase_2_people_permissions_and_crud_rls.sql`
- `20261215074518_phase_2_fix_school_scoped_link_checks.sql`
- `20261215103000_generated_school_and_student_identifiers.sql`

The first twelve original bootstrap SQL sources are not present in the repository history. The provisioning migration's file timestamp differs from its live ledger version (`20261121052345`) and its function body has a small no-op drift. Two live identifier migrations are represented by one later combined source file. Do not treat the four current files as an exact mirror of all 17 applied migrations.

The four files in `supabase/schema-snapshot/` are catalog-reconstructed evidence, not validated executable migrations. Their table, constraint and index comparison results are documented in [P0.1 migration reconciliation report](../docs/database/p0-1-migration-reconciliation-report.md). The safe current-state baseline proposal is in [P0.1 baseline strategy](../docs/database/p0-1-baseline-strategy.md).

## Safety rules

- Do not run `supabase db reset --remote`.
- Do not run `supabase db push` until the local and remote migration histories are reconciled and a dry-run is reviewed.
- Do not replay reconstructed snapshot files against production.
- Do not edit `supabase_migrations.schema_migrations` directly with SQL.
- Use an explicitly remote-targeted schema dump for evidence capture; avoid `db pull` as an export shortcut because it can record a new migration-history entry.
- Preserve the existing school/student/guardian/staff data.

## Baseline candidate status

A current-state baseline candidate is stored in `supabase/baselines/current-state-baseline-candidate.sql`, outside the active migration directory. It is not yet validated and must not be applied to production. A local disposable replay workflow and catalog/ACL assertions are included in this remediation branch. The 17-entry migration-history bridge has not yet been created; production migration history remains unchanged.

## Reconstructed schema snapshot

The `schema-snapshot/` directory contains catalog-derived SQL for tables, constraints, indexes/RLS/policies, helper function and reference seed. It is useful evidence, but it is not a validated migration chain. The snapshot predates Phase 2 people policies and generated school identifiers. A clean replay has not yet been tested.

## Application and API

The web application uses React, TypeScript, Vite and Supabase Auth. The Cloudflare Worker scaffold and current application functionality are documented in the root README and live bootstrap status. Do not put service-role keys, database passwords or other secrets in browser code or Git.

## Current release decision

**The database migration chain is not yet certified reproducible. P0.1 remains open.** Milestone C remains blocked until the baseline can be replayed on a clean disposable database, compared with the live catalog, and the production history strategy is independently reviewed.
