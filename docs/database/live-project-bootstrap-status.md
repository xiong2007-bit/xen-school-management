# Current live verification update — 16 December 2026

This update supersedes conflicting live-state figures in the historical 21 November 2026 bootstrap notes below. The 21 November sections are retained as an audit trail and must not be read as the current database state.

## Verified current database state

- Supabase project `xen-school`, ref `pdidtgcrubfcacdlvpmx`, region `eu-west-1`, PostgreSQL 17, status `ACTIVE_HEALTHY`.
- Live migration ledger: **17 applied entries**.
- Public tables: **209**, all 209 with RLS enabled; one additional private table, `private.school_student_counters`.
- Public RLS policies: **183** (170 SELECT, 6 INSERT, 7 UPDATE).
- Public constraints: **851**; public indexes: **749**.
- Current records: **2 schools, 5 students, 5 guardians, 4 staff, 2 school memberships and 0 student enrolments**.
- Reference data: **18 global role templates, 47 permissions, 127 global role-permission mappings, 11 currencies**; two tenant-specific owner roles and their 72 permission mappings belong to the existing schools.
- Forty public tables plus the private student-counter table have RLS enabled and no policies. These are default-deny; do not add blanket policies.

## Migration reproducibility status

The current repository has four substantive SQL files in `supabase/migrations/`, while the live ledger has 17 entries. The original twelve bootstrap migration sources are not present in the repository history. The committed school-owner provisioning file has a version mismatch and small function-body drift. Two live identifier migrations are represented by one later combined file.

The reconstructed snapshots are not executable migrations. Catalog comparison confirms that the 209 public table names match; the snapshot is missing the later `schools.school_code` column and the private counter table. All 851 constraint names/table mappings match. The 409 explicit snapshot index definitions match live; later identifier work adds the unique school-code index. The snapshot has 171 policies; the live Phase 2 state has 183 after replacing six broad people-table policies with 18 permission-aware policies.

See:
- [P0.1 migration reconciliation report](p0-1-migration-reconciliation-report.md)
- [P0.1 current-state baseline strategy](p0-1-baseline-strategy.md)

## Current P0.1 safety status

No production schema, data, migration history, Auth setting, storage object or deployment was changed during this investigation. The proposed baseline has not yet been replayed on a clean disposable database. Do not run remote reset, push, migration repair or reconstructed snapshot SQL against production until the documented acceptance gates pass.

---

