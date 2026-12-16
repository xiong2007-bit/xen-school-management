# P0.1 — Current-State Baseline and Migration-History Strategy

**Project:** XEN SCHOOL MANAGEMENT  
**Date:** 16 December 2026  
**Status:** Proposed technical strategy; not applied  
**Related evidence:** [P0.1 migration reconciliation report](p0-1-migration-reconciliation-report.md)  
**Production impact:** None

## 1. Decision required

The first twelve live migration entries do not have their original authored SQL files in the repository history. The existing catalog snapshots reconstruct most of the pre-Phase-2 schema, but they are not the original migration sources. The current four migration files also do not map one-to-one to the live 17-row ledger.

The project should not invent or falsely label reconstructed SQL as the original historical migrations. The proposed solution is to create a clearly labelled, reviewed **current-state baseline** for fresh installations while preserving the existing 17 live ledger entries.

## 2. Recommended approach: verified squashed baseline with transparent history bridges

Subject to a successful clean replay test:

1. Preserve the exact 17 live migration version/name pairs as historical records.
2. Keep the existing four SQL files as source evidence in an archive location; do not discard them.
3. Create clearly labelled no-op history-bridge files for the exact 17 live timestamps. Each bridge file must state that its original SQL body was not recovered and that the schema is created by the later baseline. These are not claimed to be recovered original migrations.
4. Create one versioned current-state baseline migration after the 17 historical timestamps. It must contain the complete verified current schema, RLS, policies, functions, triggers, indexes, grants/default privileges and global reference seed.
5. On a clean database, the 17 bridge files run as no-ops and the baseline builds the current schema.
6. On the existing production database, after the baseline passes a clean replay and parity review, record the baseline version as applied using the Supabase migration-history repair workflow. Do not execute the baseline SQL against production.
7. Preserve the original 17 production migration rows. Do not squash or delete remote history as part of this approach.

This is a proposal, not an instruction to perform the history repair now. The exact file layout and CLI behavior must be proven on a disposable database before approval.

## 3. Why the baseline must be built from a live schema dump

The repository snapshots are strong starting evidence:

- All 209 public table names match live.
- The 1,563 snapshot columns differ from the 1,564 live public columns only by the later `schools.school_code` column.
- The 851 constraint names/table mappings and check-constraint string literals match live.
- All 409 explicit snapshot index definitions match live; later identifier work adds the `schools_school_code_uidx` index.
- The snapshot has 171 policies, while the live database has 183 after Phase 2 replaced six broad people-table policies with 18 permission-aware policies.
- The live identifier work also adds `private.school_student_counters`, functions and seven public triggers.

However, the four snapshot files contain no GRANT/REVOKE or ALTER DEFAULT PRIVILEGES statements. The live project has broad table grants to `anon` and `authenticated`, with RLS as the row filter, and a column-restricted grant on `staff_employment`. A baseline that omits or changes these privileges can behave differently from production. The final baseline must capture and review ACLs explicitly; it must not blindly grant table-wide SELECT on `staff_employment`.

## 4. Safe schema capture procedure

Use the Supabase CLI schema dump path, not `db pull`, for the initial evidence capture:

```bash
supabase db dump --remote=pdidtgcrubfcacdlvpmx --schema public,private --file supabase/schema-snapshot/live-current-schema.sql
```

The command must be run from a properly linked Supabase CLI project with the required database connection/password and Docker available. Confirm the CLI's printed target is the intended project before accepting the output.

Important boundaries:

- `db dump` is a schema dump by default and does not mutate migration history.
- Do not use `db pull` as a casual export: its workflow can insert a new migration-history row after creating the file.
- The default dump excludes Supabase-managed schemas such as `auth` and `storage`, and extension-created schemas. The current 11 non-internal triggers in `storage` are Supabase Storage-managed triggers; no custom `auth` or `storage` RLS policies were found. Recheck managed-schema customisations before relying on the exclusion.
- The default dump does not include data or custom database roles. Do not dump production tenant data into a clean-install baseline. Rebuild only the approved global reference seed (18 global role templates, 47 permission keys, 11 currency definitions and the 127 global role-permission mappings). The two school-specific owner roles belong to tenant provisioning and must not be hard-coded into the global seed.
- Preserve/verify object ACLs and default privileges. Supabase's default privileges in a restore target can grant more access than the dump itself; review them before restoring.
- Do not include secrets, database passwords, service-role keys or user/tenant data in Git.

Official CLI references:
- [Supabase database dump and diff](https://supabase.com/docs/reference/cli/global-flags)
- [Supabase database migrations and repair](https://supabase.com/docs/guides/deployment/database-migrations)
- [Supabase migration repair reference](https://supabase.com/docs/reference/cli/supabase-config)

## 5. Repository prerequisites

The current repository does not contain `supabase/config.toml` and has no root `package.json`. The web app has its own application directory, but the Supabase CLI project configuration and repeatable database replay workflow have not yet been established.

A candidate baseline now exists at `supabase/baselines/current-state-baseline-candidate.sql`, with assertions at `supabase/verification/current-state-baseline-assertions.sql` and a disposable local replay workflow at `.github/workflows/supabase-baseline-candidate.yml`. The workflow creates a temporary Supabase CLI project using `supabase init`, so no production link or secret is required. No Actions run has surfaced for this draft PR yet; clean replay remains unverified. The repository still has no committed `supabase/config.toml` and no root `package.json`. Before claiming reproducibility, ensure the workflow executes successfully and retain the following verification steps:

1. Starts a clean disposable Supabase/PostgreSQL environment.
2. Applies the baseline from an empty database.
3. Verifies all expected tables, columns, constraints, indexes, sequences, functions, triggers, RLS policies, grants and seed rows.
4. Confirms that the 40 public no-policy tables and private student-counter table remain fail-closed.
5. Runs tenant-isolation and permission tests under normal application roles, not owner/service-role bypass.
6. Compares the resulting catalog with the captured live catalog.

## 6. Production migration-history repair gate

Supabase documents that `migration repair` changes only the migration tracking table; it does not execute or revert schema SQL. This makes it suitable for recording a verified baseline as already present, but it is still a production metadata change.

Do not run this until all of the following are complete:

- [ ] Baseline SQL generated from a verified live schema dump.
- [ ] Clean replay passes on a disposable database.
- [ ] Schema parity review passes, including grants/default privileges and managed-schema customisations.
- [ ] The baseline version is confirmed not to collide with any existing migration version.
- [ ] The 17 bridge files exactly match the live ledger timestamps.
- [ ] A rollback/recovery note and independent review are recorded.
- [ ] Production row counts and migration ledger are captured immediately before the repair.
- [ ] The owner explicitly approves the production migration-history repair step.

When approved, the operation should mark only the new baseline version as applied on production. It must not remove, rewrite or relabel the 17 existing migration entries.

## 7. Prohibited shortcuts

- Do not replay the reconstructed snapshot files directly against production.
- Do not run `supabase db reset --remote`.
- Do not run `supabase db push` until local/remote migration versions are aligned and a dry-run has been reviewed.
- Do not run `supabase migration squash --remote`; it can rewrite/reset remote migration history and the original migration source is not available locally.
- Do not edit `supabase_migrations.schema_migrations` directly with SQL.
- Do not create fake historical SQL and claim it is the original source.
- Do not weaken RLS or add blanket policies to silence advisor findings.
- Do not seed real production school/student/guardian/staff/finance records into the clean-install baseline.

## 8. P0.1 exit criteria

P0.1 is accepted only when the current-state baseline can be replayed from empty state, the result matches the live catalog and intended ACLs, the migration bridge is documented and tested, the existing production ledger is preserved, and the owner-approved production history repair is completed safely.


### ACL details that the baseline must preserve or explicitly supersede

The current live ACLs are broader than the people-table RLS policy model alone might suggest:

- `anon` and `authenticated` have broad table-level write/maintenance privileges on public tables, with RLS acting as the row gate.
- `staff_employment` SELECT is deliberately column-restricted for authenticated users; `restricted_notes` must remain unreadable to them.
- `private` schema USAGE is granted to authenticated users only; not anon or service_role.
- Public default ACLs for postgres and supabase_admin grant broad table, sequence and function privileges to the standard API roles. PostgreSQL 17's `MAINTAIN` privilege appears in the table default ACL.
- Application function EXECUTE grants are not uniform and must be reproduced from catalog evidence, not a blanket `GRANT EXECUTE ON ALL FUNCTIONS`.

The baseline must either reproduce these exact ACLs or depend on a separately reviewed P0.2 security migration that intentionally changes them. Do not silently tighten or widen privileges while reconstructing migration history.
