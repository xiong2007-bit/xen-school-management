# Supabase baseline candidates

`current-state-baseline-candidate.sql` is a candidate clean-install baseline assembled from the catalog-reconstructed snapshots and the verified current migration sources.

**Status: NOT VALIDATED. NOT AN ACTIVE MIGRATION. DO NOT APPLY TO PRODUCTION.**

- It contains schema, policies, functions, triggers, grants and global reference seed only.
- It does not contain production school, student, guardian, staff, membership or enrolment records.
- The original first twelve migration SQL sources were not recovered; this candidate is a current-state reconstruction, not a claim to reproduce their historical SQL.
- It is intentionally stored outside `supabase/migrations/` until clean replay and catalog assertions pass.
- Use the disposable CI workflow to validate it. Any failed assertion or SQL error must be corrected before promoting the baseline.
- Production migration history must remain unchanged until a separate, reviewed repair step is approved.
