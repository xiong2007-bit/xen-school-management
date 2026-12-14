# Milestone A — Verification and Remaining Release Gates

**Project:** XEN SCHOOL MANAGEMENT  
**Branch baseline:** `main`  
**Application commit:** `43052373cc84597543a0231f0872a04702017bd0`  
**Production deployment:** Vercel deployment for `main`, state `READY`  
**Verification date:** 2026-12-14

## Implemented in the application

- Password recovery email request.
- Password recovery screen and password update flow.
- Improved session restoration error handling.
- Clear workspace-specific state on sign-out.
- Preserve selected school only while the user remains an active member.
- Workspace switching for accounts with multiple school memberships.

The application build previously passed TypeScript and Vite production compilation on the Milestone A preview branch. The merged `main` commit is now confirmed as the source of a READY production deployment.

## Database checks performed

The following checks were run read-only or in rolled-back transactions against the configured Supabase project:

| Check | Result |
|---|---|
| Public tables with RLS enabled | 209 / 209 |
| Public tables with RLS enabled but no policy | 40 |
| Authenticated SELECT policies | 170 |
| Authenticated UPDATE policies | 1 (user profile) |
| Auth users / confirmed users | 2 / 2 |
| Security-definer school provisioning RPC | Requires authenticated user and confirmed email; uses an empty search path |
| Provisioning RPC execution grants | Authenticated and service_role; not anon/PUBLIC |
| Nonexistent/unverified user provisioning attempt | Rejected with the expected email-verification error |
| Two-account school isolation simulation | Both accounts saw their own school and zero foreign schools |

### Tenant-isolation simulation detail

Two existing confirmed accounts, each with one active membership in a different school, were simulated under the PostgreSQL `authenticated` role inside rolled-back transactions. For each account:

- Visible schools: 1
- Own school visible: 1
- Other account's school visible: 0

This is positive evidence for the current school SELECT policy. It is **not** a substitute for browser/API end-to-end testing across every tenant-scoped table and every role.

### Interpreting the 40 tables without policies

RLS is enabled on all 209 public tables. The 40 tables with no policy are default-deny under RLS; they are not automatically public. Several are operational, restricted-health, audit, safeguarding, or future-module tables. Their access policies must be designed when the corresponding workflows are implemented. Do not add a blanket membership policy to these tables.

### Security Advisor findings

1. **Leaked-password protection is disabled.** This is a project Auth setting and must be enabled in the Supabase Dashboard under Authentication password/security settings. The available project-management connection does not expose a supported action to change this Auth setting.
2. **SECURITY DEFINER provisioning RPC warning.** This function is intentionally callable by authenticated users because the app uses it for school onboarding. Inspection confirmed it checks `auth.uid()`, checks `auth.users.email_confirmed_at`, validates inputs, uses `SET search_path TO ''`, and is not executable by `anon` or `PUBLIC`. Do not revoke its authenticated EXECUTE permission without replacing the onboarding flow.
3. **Broad table grants.** Both `anon` and `authenticated` have table-level grants across the 209 public tables. RLS currently limits row access; no public-schema RLS policy targets `anon`. A grant-tightening migration should still be planned, but must be based on a complete access matrix and tested before deployment. Do not blindly revoke authenticated privileges because future and existing application paths may depend on them.

## Remaining acceptance gates — not yet verified

- [ ] Enable leaked-password protection in Supabase Auth settings.
- [ ] Confirm Supabase Auth Site URL is the production app origin and Redirect URLs include the production origin, the active Vercel Preview origin(s), and local development origin as appropriate.
- [ ] Complete browser-based registration, email verification, login, logout, session restoration, password recovery and password update tests using test accounts.
- [ ] Complete browser/API tests for workspace switching, removed-member revocation, and cross-school access to students, staff, classes, attendance, and financial data.
- [ ] Verify teacher and bursar permissions against owner-only operations once write workflows and permission checks are implemented.
- [ ] Implement and verify tamper-resistant audit-event capture and authorized audit-log access. The current `audit_logs` and `security_events` tables have RLS enabled but no policies, and no triggers were found on these tables in the current schema inspection.
- [ ] Reconstruct and verify the complete migration history. The live database reports 13 applied migrations, while the repository currently contains only the school-owner provisioning migration file. Do not reset the live database or apply reconstructed migrations until the history is reconciled.
- [ ] Re-run Supabase Security Advisor after the Auth setting and any reviewed database changes.

## Required manual Supabase Dashboard actions

1. Open the Supabase project for XEN SCHOOL MANAGEMENT.
2. Go to **Authentication → Settings** (the exact section label may vary).
3. Enable **Leaked Password Protection**.
4. Under **URL Configuration**, set the production Site URL to `https://xen-school-management.vercel.app`.
5. Add the exact active Vercel Preview URL(s) and the intended local development URL to the Redirect URLs allow-list. Avoid adding broad wildcard domains unless you have reviewed the scope.
6. Save, then test the registration confirmation and password recovery links from the production and preview environments.

## Release decision

**Milestone A is partially implemented and the production build is live, but the milestone is not yet certified complete.** The remaining gates above require Dashboard configuration, browser-level tests, and audit/migration work. No production database schema, grants, RLS policies, or Auth settings were changed during this verification.
