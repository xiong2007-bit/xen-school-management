# Pre-reconciliation migration source archive

This directory preserves the four substantive SQL migration source files that were present in the active migration directory before the clean-install history-bridge layout was established.

The archived files are copied byte-for-byte from the pre-reconciliation branch state. Their Git blob identities are retained in the reconciliation commit history. They are archival evidence and are not executed by Supabase CLI.

The active migration directory contains 17 transparent no-op history bridges matching the existing production ledger versions, followed by `20261216190000_current_state_baseline.sql`. The bridges do not claim to reproduce the historical schema changes. The baseline reconstructs the verified current schema for clean installations.

The production migration ledger is not modified by this repository change. Do not run remote migration repair, db push, or remote reset as part of this clean-install validation.

Archived source files:
- `20261121051000_v1_verified_school_owner_provisioning.sql` (repository source version differs from production ledger version `20261121052345`)
- `20261215074507_phase_2_people_permissions_and_crud_rls.sql`
- `20261215074518_phase_2_fix_school_scoped_link_checks.sql`
- `20261215103000_generated_school_and_student_identifiers.sql` (combined source representation of the two final identifier ledger entries)
