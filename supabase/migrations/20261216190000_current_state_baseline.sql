-- Clean-install baseline generated from the verified current-state catalog.
-- XEN SCHOOL MANAGEMENT — CURRENT-STATE BASELINE CANDIDATE
-- Generated from read-only live catalog comparisons and the reviewed repository snapshots.
-- NOT AN ACTIVE MIGRATION. NOT VALIDATED BY A CLEAN REPLAY YET.
-- Apply only in a disposable local Supabase/PostgreSQL environment for verification.
-- Contains schema and approved global reference seed only; no production tenant records.
-- Supabase-managed schemas/extensions are prerequisites of the target Supabase stack.
CREATE SCHEMA IF NOT EXISTS extensions;
CREATE SCHEMA IF NOT EXISTS private;
CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA extensions;

-- Reproduce the current public-schema default privileges for migrations run as postgres.
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  GRANT ALL ON TABLES TO anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  GRANT ALL ON SEQUENCES TO anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  GRANT EXECUTE ON FUNCTIONS TO anon, authenticated, service_role;
GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;
GRANT USAGE ON SCHEMA extensions TO anon, authenticated, service_role;


-- 1. Public relational tables (209 tables; live schema adds school_code later).
-- Catalog-reconstructed table columns/defaults. Review before clean replay.
create table public.academic_calendars (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  code text not null,
  name text not null,
  timezone text not null default 'Africa/Harare'::text,
  campus_id uuid,
  programme_id uuid,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now()
);

create table public.academic_programmes (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  code text not null,
  name text not null,
  stage text,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now()
);

create table public.academic_terms (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  academic_year_id uuid not null,
  name text not null,
  term_number integer,
  start_date date not null,
  end_date date not null,
  status text not null default 'planned'::text,
  created_at timestamp with time zone not null default now()
);

create table public.academic_years (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  calendar_id uuid not null,
  name text not null,
  start_date date not null,
  end_date date not null,
  status text not null default 'planned'::text,
  created_at timestamp with time zone not null default now()
);

create table public.accounting_periods (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  name text not null,
  start_date date not null,
  end_date date not null,
  status text default 'open'::text,
  closed_at timestamp with time zone
);

create table public.activities (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  record_data jsonb not null default '{}'::jsonb,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.activity_memberships (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  record_data jsonb not null default '{}'::jsonb,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.admission_applicants (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  application_id uuid not null,
  first_name text not null,
  last_name text not null,
  date_of_birth date,
  extra_data jsonb default '{}'::jsonb
);

create table public.admission_application_fee_snapshots (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  application_id uuid not null,
  setting_id uuid not null,
  amount_minor bigint not null,
  currency character(3) not null,
  waived boolean default false,
  waiver_reason text
);

create table public.admission_applications (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  campaign_id uuid not null,
  reference text not null,
  status text not null default 'draft'::text,
  submitted_at timestamp with time zone,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now()
);

create table public.admission_campaigns (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  code text not null,
  name text not null,
  academic_year_id uuid,
  opens_on date,
  closes_on date,
  form_schema jsonb not null default '{}'::jsonb,
  status text not null default 'draft'::text,
  created_at timestamp with time zone default now()
);

create table public.admission_documents (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  application_id uuid not null,
  file_id uuid not null,
  doc_type text not null,
  scan_status text default 'pending'::text,
  review_status text default 'pending'::text
);

create table public.admission_fee_settings (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  campaign_id uuid not null,
  version integer not null,
  fee_required boolean default false,
  amount_minor bigint not null default 0,
  currency character(3) not null,
  waiver_allowed boolean default false,
  policy jsonb default '{}'::jsonb,
  effective_from date not null,
  effective_until date
);

create table public.admission_fee_snapshots (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  application_id uuid not null,
  setting_id uuid not null,
  amount_minor bigint not null,
  currency character(3) not null,
  waived boolean default false,
  waiver_reason text
);

create table public.admission_guardians (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  application_id uuid not null,
  first_name text not null,
  last_name text not null,
  relationship text,
  email text,
  phone text,
  consent_status text default 'pending'::text
);

create table public.admission_interviews (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  application_id uuid not null,
  interviewer_id uuid,
  scheduled_at timestamp with time zone,
  timezone text,
  status text default 'scheduled'::text,
  restricted_notes text
);

create table public.admission_offers (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  application_id uuid not null,
  offer_reference text not null,
  expires_at timestamp with time zone,
  decision text default 'pending'::text,
  decided_at timestamp with time zone
);

create table public.admission_payment_refunds (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  payment_id uuid not null,
  amount_minor bigint not null,
  reason text,
  status text default 'requested'::text,
  approved_by uuid,
  created_at timestamp with time zone default now()
);

create table public.admission_payments (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  application_id uuid not null,
  amount_minor bigint not null,
  currency character(3) not null,
  provider_ref text,
  idempotency_key text not null,
  status text default 'pending'::text,
  verified_by uuid,
  verified_at timestamp with time zone,
  created_at timestamp with time zone default now()
);

create table public.admission_reviews (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  application_id uuid not null,
  reviewer_id uuid,
  decision text,
  review_notes text,
  reviewed_at timestamp with time zone
);

create table public.admission_status_history (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  application_id uuid not null,
  from_status text,
  to_status text,
  actor_id uuid,
  reason text,
  occurred_at timestamp with time zone default now()
);

create table public.admissions_conversion_log (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  application_id uuid not null,
  student_id uuid not null,
  enrolment_id uuid,
  conversion_key text not null,
  converted_at timestamp with time zone default now()
);

create table public.announcement_recipients (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  announcement_id uuid not null,
  user_id uuid,
  guardian_link_id uuid,
  delivery_status text default 'queued'::text,
  delivered_at timestamp with time zone
);

create table public.announcements (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  title text not null,
  body text not null,
  audience jsonb default '{}'::jsonb,
  status text default 'draft'::text,
  published_at timestamp with time zone,
  created_by uuid,
  created_at timestamp with time zone default now()
);

create table public.assessment_categories (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  name text not null,
  weighting numeric(7,4),
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now()
);

create table public.assessment_components (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  assessment_id uuid not null,
  name text not null,
  max_score numeric(12,4) not null,
  weighting numeric(7,4),
  sort_order integer not null default 0,
  created_at timestamp with time zone not null default now()
);

create table public.assessment_periods (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  academic_year_id uuid not null,
  term_id uuid,
  name text not null,
  start_date date not null,
  end_date date not null,
  status text not null default 'planned'::text,
  created_at timestamp with time zone not null default now()
);

create table public.assessments (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  class_subject_id uuid not null,
  assessment_period_id uuid not null,
  category_id uuid,
  scheme_version_id uuid,
  title text not null,
  max_score numeric(12,4) not null,
  weighting numeric(7,4),
  due_date date,
  status text not null default 'draft'::text,
  created_by uuid,
  approved_by uuid,
  published_at timestamp with time zone,
  created_at timestamp with time zone not null default now()
);

create table public.attendance_corrections (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  attendance_record_id uuid not null,
  old_status text not null,
  new_status text not null,
  reason text not null,
  requested_by uuid,
  reviewed_by uuid,
  created_at timestamp with time zone not null default now()
);

create table public.attendance_notifications (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  attendance_record_id uuid not null,
  guardian_link_id uuid not null,
  notification_type text not null,
  delivery_status text not null default 'queued'::text,
  idempotency_key text not null,
  created_at timestamp with time zone not null default now()
);

create table public.attendance_records (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  session_id uuid not null,
  student_id uuid not null,
  status text not null,
  minutes_late integer not null default 0,
  note text,
  recorded_by uuid,
  recorded_at timestamp with time zone not null default now()
);

create table public.attendance_sessions (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  class_id uuid not null,
  stream_id uuid,
  academic_term_id uuid,
  session_date date not null,
  session_type text not null default 'daily'::text,
  period_label text,
  status text not null default 'draft'::text,
  recorded_by uuid,
  approved_by uuid,
  created_at timestamp with time zone not null default now()
);

create table public.audit_logs (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  actor_user_id uuid,
  action text not null,
  resource_type text not null,
  resource_id uuid,
  occurred_at timestamp with time zone not null default now(),
  request_id text,
  metadata jsonb not null default '{}'::jsonb
);

create table public.backup_inventory (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  record_data jsonb not null default '{}'::jsonb,
  created_at timestamp with time zone default now()
);

create table public.bank_accounts (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  account_name text not null,
  bank_name text,
  masked_account text,
  encrypted_reference text,
  currency character(3) not null,
  status text default 'active'::text
);

create table public.bank_statement_entries (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  import_id uuid not null,
  bank_account_id uuid not null,
  entry_date date not null,
  description text,
  amount_minor bigint not null,
  currency character(3) not null,
  dedupe_key text not null
);

create table public.bank_statement_imports (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  bank_account_id uuid not null,
  file_id uuid,
  status text default 'uploaded'::text,
  created_at timestamp with time zone default now()
);

create table public.billing_customers (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  contact_data jsonb default '{}'::jsonb,
  provider_ref text,
  created_at timestamp with time zone default now()
);

create table public.boarding_assignments (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  record_data jsonb not null default '{}'::jsonb,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.boarding_houses (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  record_data jsonb not null default '{}'::jsonb,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.boarding_rooms (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  record_data jsonb not null default '{}'::jsonb,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.budget_items (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  budget_id uuid not null,
  item_description text,
  amount_minor bigint not null
);

create table public.budgets (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  account_id uuid,
  period_id uuid,
  name text not null,
  amount_minor bigint not null,
  currency character(3) not null,
  status text default 'draft'::text
);

create table public.calendar_events (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  calendar_id uuid,
  campus_id uuid,
  title text not null,
  event_type text not null,
  start_date date not null,
  end_date date not null,
  is_school_day boolean not null default false,
  visibility text not null default 'internal'::text,
  created_at timestamp with time zone not null default now()
);

create table public.chart_of_accounts (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  account_code text not null,
  name text not null,
  account_type text not null,
  parent_account_id uuid,
  status text default 'active'::text
);

create table public.class_streams (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  class_id uuid not null,
  code text not null,
  name text not null,
  capacity integer,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now()
);

create table public.class_subjects (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  class_id uuid not null,
  subject_id uuid not null,
  academic_year_id uuid not null,
  stream_id uuid,
  created_at timestamp with time zone not null default now()
);

create table public.classes (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  academic_year_id uuid not null,
  grade_level_id uuid not null,
  campus_id uuid,
  code text not null,
  name text not null,
  capacity integer,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now()
);

create table public.clubs (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  record_data jsonb not null default '{}'::jsonb,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.communication_provider_logs (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  provider text,
  event_type text,
  provider_reference text,
  status text,
  received_at timestamp with time zone default now(),
  safe_payload jsonb default '{}'::jsonb
);

create table public.consent_records (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  subject_type text not null,
  subject_id uuid not null,
  purpose text not null,
  consent_version text not null,
  status text not null,
  recorded_by uuid,
  recorded_at timestamp with time zone not null default now(),
  expires_at timestamp with time zone
);

create table public.credit_notes (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  invoice_id uuid not null,
  credit_number text not null,
  amount_minor bigint not null,
  reason text,
  status text default 'draft'::text,
  created_at timestamp with time zone default now()
);

create table public.currency_conversion_snapshots (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  source_currency character(3) not null,
  target_currency character(3) not null,
  source_minor bigint not null,
  target_minor bigint not null,
  rate numeric(24,12) not null,
  rate_at timestamp with time zone not null,
  source text,
  created_at timestamp with time zone default now()
);

create table public.currency_definitions (
  currency_code character(3) not null,
  currency_name text not null,
  minor_unit_digits smallint not null,
  active boolean default true
);

create table public.data_deletion_requests (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  record_data jsonb not null default '{}'::jsonb,
  created_at timestamp with time zone default now()
);

create table public.data_export_requests (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  record_data jsonb not null default '{}'::jsonb,
  created_at timestamp with time zone default now()
);

create table public.document_access_logs (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  record_data jsonb not null default '{}'::jsonb,
  created_at timestamp with time zone default now()
);

create table public.document_categories (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  record_data jsonb not null default '{}'::jsonb,
  created_at timestamp with time zone default now()
);

create table public.document_permissions (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  record_data jsonb not null default '{}'::jsonb,
  created_at timestamp with time zone default now()
);

create table public.document_records (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  record_data jsonb not null default '{}'::jsonb,
  created_at timestamp with time zone default now()
);

create table public.document_versions (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  record_data jsonb not null default '{}'::jsonb,
  created_at timestamp with time zone default now()
);

create table public.enrolment_history (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  enrolment_id uuid not null,
  event_type text not null,
  from_status text,
  to_status text,
  actor_user_id uuid,
  reason text,
  occurred_at timestamp with time zone not null default now(),
  metadata jsonb not null default '{}'::jsonb
);

create table public.exchange_rates (
  id uuid not null default gen_random_uuid(),
  base_currency character(3) not null,
  quote_currency character(3) not null,
  rate numeric(24,12) not null,
  rate_at timestamp with time zone not null,
  source text,
  approved_by uuid
);

create table public.expense_categories (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  code text not null,
  name text not null
);

create table public.expenses (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  category_id uuid,
  supplier_id uuid,
  expense_date date not null,
  amount_minor bigint not null,
  currency character(3) not null,
  description text not null,
  status text default 'draft'::text
);

create table public.fee_assignments (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  enrolment_id uuid not null,
  structure_id uuid not null,
  override_reason text,
  created_at timestamp with time zone default now()
);

create table public.fee_categories (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  code text not null,
  name text not null,
  type text default 'tuition'::text,
  status text default 'active'::text
);

create table public.fee_structure_items (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  structure_id uuid not null,
  category_id uuid not null,
  term_id uuid,
  amount_minor bigint not null
);

create table public.fee_structures (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  academic_year_id uuid not null,
  grade_level_id uuid,
  currency character(3) not null,
  name text not null,
  status text default 'draft'::text,
  created_at timestamp with time zone default now()
);

create table public.file_metadata (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  object_key text not null,
  original_filename text,
  mime_type text,
  byte_size bigint,
  classification text not null default 'P2'::text,
  scan_status text not null default 'pending'::text,
  storage_provider text not null default 'private_object_storage'::text,
  retention_until date,
  uploaded_by uuid,
  created_at timestamp with time zone not null default now()
);

create table public.financial_approvals (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  resource_type text not null,
  resource_id uuid not null,
  approver_id uuid not null,
  decision text not null,
  reason text,
  decided_at timestamp with time zone default now()
);

create table public.grade_levels (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  code text not null,
  name text not null,
  stage text,
  sort_order integer not null default 0,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now()
);

create table public.grading_scale_items (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  scheme_version_id uuid not null,
  grade_code text not null,
  grade_label text not null,
  min_percent numeric(7,4) not null,
  max_percent numeric(7,4) not null,
  sort_order integer not null default 0
);

create table public.grading_scheme_versions (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  scheme_id uuid not null,
  version_number integer not null,
  effective_from date,
  effective_until date,
  rules_snapshot jsonb not null,
  approved_by uuid,
  approved_at timestamp with time zone,
  created_at timestamp with time zone not null default now()
);

create table public.grading_schemes (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  name text not null,
  scope jsonb not null default '{}'::jsonb,
  status text not null default 'draft'::text,
  created_at timestamp with time zone not null default now()
);

create table public.guardian_access_restrictions (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  student_id uuid not null,
  guardian_id uuid,
  link_id uuid,
  restriction_type text not null,
  scope jsonb not null default '{}'::jsonb,
  legal_basis_reference text,
  document_file_id uuid,
  verified_by uuid,
  starts_on date not null,
  ends_on date,
  review_due date,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now()
);

create table public.guardian_student_links (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  guardian_id uuid not null,
  student_id uuid not null,
  relationship text not null,
  verification_status text not null default 'pending'::text,
  can_view_academic boolean not null default false,
  can_view_attendance boolean not null default false,
  can_view_finance boolean not null default false,
  can_receive_messages boolean not null default false,
  can_pick_up boolean not null default false,
  valid_from date not null default CURRENT_DATE,
  valid_until date,
  verified_by uuid,
  verified_at timestamp with time zone,
  created_at timestamp with time zone not null default now()
);

create table public.guardians (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  profile_id uuid,
  first_name text not null,
  last_name text not null,
  email text,
  phone text,
  preferred_contact_method text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.health_visits (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  student_id uuid not null,
  visit_at timestamp with time zone default now(),
  reason text,
  notes text,
  follow_up_date date
);

create table public.invoice_adjustments (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  invoice_id uuid not null,
  amount_minor bigint not null,
  reason text not null,
  approved_by uuid,
  status text default 'draft'::text
);

create table public.invoice_items (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  invoice_id uuid not null,
  description text not null,
  qty numeric(12,4) default 1,
  unit_minor bigint not null,
  line_minor bigint not null,
  category_id uuid
);

create table public.invoices (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  enrolment_id uuid not null,
  invoice_number text not null,
  currency character(3) not null,
  issued_on date not null,
  due_on date,
  total_minor bigint not null default 0,
  status text not null default 'draft'::text,
  posted_at timestamp with time zone,
  created_at timestamp with time zone default now()
);

create table public.job_failures (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  record_data jsonb not null default '{}'::jsonb,
  created_at timestamp with time zone default now()
);

create table public.journal_entries (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  period_id uuid not null,
  entry_number text not null,
  source_type text,
  source_id uuid,
  description text,
  status text default 'draft'::text,
  posted_at timestamp with time zone,
  posted_by uuid
);

create table public.journal_lines (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  entry_id uuid not null,
  account_id uuid not null,
  debit_minor bigint not null default 0,
  credit_minor bigint not null default 0,
  currency character(3) not null,
  description text
);

create table public.library_book_copies (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  record_data jsonb not null default '{}'::jsonb,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.library_books (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  record_data jsonb not null default '{}'::jsonb,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.library_categories (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  record_data jsonb not null default '{}'::jsonb,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.library_fines (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  record_data jsonb not null default '{}'::jsonb,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.library_loans (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  record_data jsonb not null default '{}'::jsonb,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.library_reservations (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  record_data jsonb not null default '{}'::jsonb,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.mark_moderation (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  mark_id uuid not null,
  action text not null,
  previous_score numeric(12,4),
  new_score numeric(12,4),
  reason text not null,
  moderator_user_id uuid,
  created_at timestamp with time zone not null default now()
);

create table public.meal_attendance (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  record_data jsonb not null default '{}'::jsonb,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.meal_orders (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  record_data jsonb not null default '{}'::jsonb,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.meal_plans (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  record_data jsonb not null default '{}'::jsonb,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.medication_administration_events (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  medication_record_id uuid not null,
  student_id uuid not null,
  administered_at timestamp with time zone,
  administered_by uuid,
  dose_given text,
  notes text
);

create table public.medication_records (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  student_id uuid not null,
  medication_name text not null,
  dosage text,
  frequency text,
  start_date date,
  end_date date,
  status text default 'active'::text,
  authorization_file_id uuid
);

create table public.membership_roles (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  membership_id uuid not null,
  role_id uuid not null,
  campus_id uuid,
  granted_by uuid,
  valid_from timestamp with time zone not null default now(),
  valid_until timestamp with time zone,
  created_at timestamp with time zone not null default now()
);

create table public.message_attachments (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  message_id uuid not null,
  file_id uuid not null,
  created_at timestamp with time zone default now()
);

create table public.message_moderation_actions (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  message_id uuid not null,
  moderator_id uuid,
  action text not null,
  reason text,
  acted_at timestamp with time zone default now()
);

create table public.message_read_receipts (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  message_id uuid not null,
  user_id uuid not null,
  read_at timestamp with time zone default now()
);

create table public.message_recipients (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  message_id uuid not null,
  user_id uuid not null,
  delivered_at timestamp with time zone,
  status text default 'active'::text
);

create table public.message_threads (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  thread_type text default 'direct'::text,
  subject text,
  created_by uuid,
  status text default 'active'::text,
  created_at timestamp with time zone default now()
);

create table public.messages (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  thread_id uuid not null,
  sender_id uuid,
  body text,
  content_type text default 'text'::text,
  sent_at timestamp with time zone default now(),
  edited_at timestamp with time zone,
  moderation_status text default 'unreviewed'::text
);

create table public.notification_deliveries (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  notification_id uuid,
  recipient_user_id uuid,
  channel text not null,
  status text default 'queued'::text,
  provider_reference text,
  idempotency_key text not null,
  attempt_count integer default 0,
  last_attempt_at timestamp with time zone,
  created_at timestamp with time zone default now()
);

create table public.notification_preferences (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  user_id uuid not null,
  channel_preferences jsonb default '{}'::jsonb,
  updated_at timestamp with time zone default now()
);

create table public.notification_templates (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  template_key text not null,
  channel text not null,
  locale text default 'en'::text,
  body text not null,
  version integer default 1,
  status text default 'active'::text
);

create table public.payment_allocations (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  payment_id uuid not null,
  invoice_id uuid not null,
  amount_minor bigint not null,
  currency character(3) not null,
  allocated_at timestamp with time zone default now()
);

create table public.payment_methods (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  method_key text not null,
  name text not null,
  config jsonb default '{}'::jsonb,
  enabled boolean default true
);

create table public.payments (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  enrolment_id uuid,
  guardian_id uuid,
  amount_minor bigint not null,
  currency character(3) not null,
  method text,
  reference text,
  idempotency_key text not null,
  status text not null default 'pending'::text,
  received_at timestamp with time zone default now(),
  verified_by uuid,
  verified_at timestamp with time zone
);

create table public.permissions (
  id uuid not null default gen_random_uuid(),
  permission_key text not null,
  description text,
  created_at timestamp with time zone not null default now()
);

create table public.platform_access_grants (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  operator_user_id uuid not null,
  purpose text not null,
  scope jsonb not null,
  approved_by uuid,
  starts_at timestamp with time zone not null,
  ends_at timestamp with time zone not null,
  revoked_at timestamp with time zone,
  created_at timestamp with time zone not null default now()
);

create table public.platform_roles (
  id uuid not null default gen_random_uuid(),
  user_id uuid not null,
  role_key text not null,
  granted_by uuid,
  valid_from timestamp with time zone not null default now(),
  valid_until timestamp with time zone,
  created_at timestamp with time zone not null default now()
);

create table public.platform_settings (
  setting_key text not null,
  setting_value jsonb not null,
  value_version integer not null default 1,
  updated_at timestamp with time zone not null default now(),
  updated_by uuid
);

create table public.portal_access_logs (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  user_id uuid,
  event_type text not null,
  resource_type text,
  resource_id uuid,
  occurred_at timestamp with time zone default now(),
  metadata jsonb default '{}'::jsonb
);

create table public.portal_device_tokens (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  user_id uuid not null,
  token_hash text not null,
  device_label text,
  revoked_at timestamp with time zone,
  created_at timestamp with time zone default now()
);

create table public.portal_notifications (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  user_id uuid not null,
  notification_type text not null,
  title text not null,
  body text,
  related_type text,
  related_id uuid,
  read_at timestamp with time zone,
  created_at timestamp with time zone default now()
);

create table public.portal_preferences (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  user_id uuid not null,
  preferences jsonb default '{}'::jsonb,
  updated_at timestamp with time zone default now()
);

create table public.promotion_redemptions (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  promotion_id uuid not null,
  redeemed_by uuid,
  redeemed_at timestamp with time zone default now()
);

create table public.promotion_rules (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  academic_year_id uuid,
  from_grade_id uuid,
  to_grade_id uuid,
  version_no integer default 1,
  criteria jsonb not null,
  status text default 'draft'::text,
  approved_by uuid
);

create table public.promotions (
  id uuid not null default gen_random_uuid(),
  code text not null,
  terms jsonb not null,
  status text default 'active'::text,
  starts_at timestamp with time zone,
  ends_at timestamp with time zone
);

create table public.purchase_requests (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  requester_id uuid,
  supplier_id uuid,
  description text not null,
  amount_minor bigint not null,
  currency character(3) not null,
  status text default 'submitted'::text,
  created_at timestamp with time zone default now()
);

create table public.receipts (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  payment_id uuid not null,
  receipt_number text not null,
  issued_at timestamp with time zone default now(),
  status text default 'issued'::text
);

create table public.reconciliation_matches (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  statement_entry_id uuid not null,
  payment_id uuid,
  matched_amount_minor bigint not null,
  matched_by uuid,
  matched_at timestamp with time zone default now()
);

create table public.recovery_events (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  record_data jsonb not null default '{}'::jsonb,
  created_at timestamp with time zone default now()
);

create table public.refund_approvals (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  refund_id uuid not null,
  approver_id uuid not null,
  decision text not null,
  reason text,
  decided_at timestamp with time zone default now()
);

create table public.refunds (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  payment_id uuid not null,
  amount_minor bigint not null,
  reason text,
  status text default 'requested'::text,
  requested_by uuid,
  approved_by uuid,
  processed_at timestamp with time zone,
  created_at timestamp with time zone default now()
);

create table public.report_card_items (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  report_card_id uuid not null,
  subject_id uuid,
  item_snapshot jsonb not null,
  sort_order integer not null default 0,
  created_at timestamp with time zone not null default now()
);

create table public.report_card_templates (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  name text not null,
  template_version integer not null default 1,
  layout_config jsonb not null default '{}'::jsonb,
  status text not null default 'draft'::text,
  created_at timestamp with time zone not null default now()
);

create table public.report_cards (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  enrolment_id uuid not null,
  academic_year_id uuid not null,
  term_id uuid,
  template_id uuid,
  snapshot jsonb not null,
  status text not null default 'draft'::text,
  published_at timestamp with time zone,
  file_id uuid,
  created_at timestamp with time zone not null default now()
);

create table public.restricted_record_access_logs (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  record_type text not null,
  record_id uuid not null,
  actor_id uuid,
  purpose text not null,
  accessed_at timestamp with time zone default now()
);

create table public.retention_rules (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  record_data jsonb not null default '{}'::jsonb,
  created_at timestamp with time zone default now()
);

create table public.role_permissions (
  id uuid not null default gen_random_uuid(),
  role_id uuid not null,
  permission_id uuid not null,
  created_at timestamp with time zone not null default now()
);

create table public.roles (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  role_key text not null,
  display_name text not null,
  description text,
  is_system boolean not null default false,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.safeguarding_action_plans (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  incident_id uuid not null,
  plan jsonb not null,
  owner_id uuid,
  review_date date,
  status text default 'active'::text
);

create table public.safeguarding_incidents (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  student_id uuid,
  incident_reference text,
  incident_date date,
  category text,
  restricted_details text,
  reported_by uuid,
  status text default 'open'::text,
  classification text default 'restricted'::text
);

create table public.safeguarding_referrals (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  incident_id uuid not null,
  referral_type text,
  agency text,
  referral_date date,
  details text,
  status text default 'draft'::text
);

create table public.school_campuses (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  code text not null,
  name text not null,
  address jsonb not null default '{}'::jsonb,
  is_primary boolean not null default false,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.school_group_memberships (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  group_id uuid not null,
  joined_on date default CURRENT_DATE,
  left_on date,
  status text default 'active'::text
);

create table public.school_groups (
  id uuid not null default gen_random_uuid(),
  group_code text,
  name text not null,
  status text default 'active'::text,
  created_at timestamp with time zone default now()
);

create table public.school_memberships (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  user_id uuid not null,
  status text not null default 'invited'::text,
  invited_by uuid,
  joined_at timestamp with time zone,
  ended_at timestamp with time zone,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.school_rooms (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  campus_id uuid,
  room_code text not null,
  name text,
  capacity integer,
  room_type text,
  status text default 'active'::text
);

create table public.school_subscriptions (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  customer_id uuid not null,
  plan_id uuid not null,
  status text default 'trial'::text,
  starts_at timestamp with time zone,
  ends_at timestamp with time zone,
  contract_snapshot jsonb default '{}'::jsonb,
  created_at timestamp with time zone default now()
);

create table public.school_websites (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  site_name text not null,
  slug text not null,
  status text default 'draft'::text,
  created_at timestamp with time zone default now()
);

create table public.schools (
  id uuid not null default gen_random_uuid(),
  slug text not null,
  legal_name text not null,
  display_name text not null,
  country_code character(2) not null default 'ZW'::bpchar,
  default_currency character(3) not null default 'USD'::bpchar,
  timezone text not null default 'Africa/Harare'::text,
  status text not null default 'onboarding'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.security_events (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  actor_user_id uuid,
  target_user_id uuid,
  event_type text not null,
  severity text not null,
  occurred_at timestamp with time zone not null default now(),
  safe_metadata jsonb not null default '{}'::jsonb
);

create table public.service_incidents (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  record_data jsonb not null default '{}'::jsonb,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.staff (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  staff_number text not null,
  profile_id uuid,
  first_name text not null,
  last_name text not null,
  email text,
  phone text,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.staff_department_memberships (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  staff_id uuid not null,
  department_id uuid not null,
  starts_on date not null,
  ends_on date,
  created_at timestamp with time zone not null default now()
);

create table public.staff_departments (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  code text not null,
  name text not null,
  head_staff_id uuid,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now()
);

create table public.staff_documents (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  staff_id uuid not null,
  file_id uuid not null,
  document_type text not null,
  expiry_date date,
  verification_status text not null default 'pending'::text,
  created_at timestamp with time zone not null default now()
);

create table public.staff_employment (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  staff_id uuid not null,
  department_id uuid,
  job_title text not null,
  supervisor_staff_id uuid,
  start_date date not null,
  end_date date,
  employment_type text,
  restricted_notes text,
  created_at timestamp with time zone not null default now()
);

create table public.staff_qualifications (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  staff_id uuid not null,
  qualification text not null,
  institution text,
  awarded_on date,
  verification_status text not null default 'pending'::text,
  file_id uuid,
  created_at timestamp with time zone not null default now()
);

create table public.student_allergies (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  student_id uuid not null,
  allergen text not null,
  reaction text,
  severity text,
  emergency_action text,
  created_at timestamp with time zone default now()
);

create table public.student_class_assignments (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  enrolment_id uuid not null,
  class_id uuid not null,
  stream_id uuid,
  starts_on date not null,
  ends_on date,
  assignment_status text not null default 'active'::text,
  created_at timestamp with time zone not null default now()
);

create table public.student_emergency_contacts (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  student_id uuid not null,
  full_name text not null,
  relationship text,
  phone text not null,
  priority integer not null default 1,
  verified boolean not null default false,
  can_pick_up boolean not null default false,
  valid_from date not null default CURRENT_DATE,
  valid_until date,
  created_at timestamp with time zone not null default now()
);

create table public.student_enrolments (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  student_id uuid not null,
  academic_year_id uuid,
  programme_id uuid,
  status text not null default 'pending'::text,
  is_primary boolean not null default true,
  start_date date not null,
  end_date date,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.student_health_conditions (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  student_id uuid not null,
  condition_name text not null,
  details text,
  severity text,
  active boolean default true,
  created_at timestamp with time zone default now()
);

create table public.student_health_profiles (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  student_id uuid not null,
  health_summary text,
  updated_at timestamp with time zone default now()
);

create table public.student_marks (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  assessment_id uuid not null,
  component_id uuid,
  student_id uuid not null,
  score numeric(12,4),
  mark_status text not null default 'scored'::text,
  comment text,
  recorded_by uuid,
  recorded_at timestamp with time zone not null default now()
);

create table public.student_results (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  assessment_id uuid not null,
  student_id uuid not null,
  raw_score numeric(12,4),
  percentage numeric(7,4),
  grade_code text,
  calculation_version text not null,
  snapshot jsonb not null,
  status text not null default 'draft'::text,
  approved_by uuid,
  published_at timestamp with time zone,
  created_at timestamp with time zone not null default now()
);

create table public.student_transport_assignments (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  record_data jsonb not null default '{}'::jsonb,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.students (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  student_number text not null,
  legal_first_name text not null,
  legal_last_name text not null,
  preferred_name text,
  date_of_birth date,
  sex text,
  status text not null default 'applicant'::text,
  admission_date date,
  leaving_date date,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.subjects (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  code text not null,
  name text not null,
  stage text,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now()
);

create table public.subscription_events (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  subscription_id uuid,
  event_type text not null,
  payload jsonb default '{}'::jsonb,
  occurred_at timestamp with time zone default now()
);

create table public.subscription_features (
  id uuid not null default gen_random_uuid(),
  plan_id uuid not null,
  feature_key text not null,
  feature_value jsonb not null
);

create table public.subscription_invoices (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  subscription_id uuid not null,
  invoice_number text not null,
  amount_minor bigint not null,
  currency character(3) not null,
  status text default 'draft'::text,
  due_on date,
  created_at timestamp with time zone default now()
);

create table public.subscription_items (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  subscription_id uuid not null,
  feature_key text,
  quantity integer default 1,
  price_snapshot jsonb default '{}'::jsonb
);

create table public.subscription_payments (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  invoice_id uuid not null,
  amount_minor bigint not null,
  currency character(3) not null,
  provider_reference text,
  idempotency_key text not null,
  status text default 'pending'::text,
  created_at timestamp with time zone default now()
);

create table public.subscription_plans (
  id uuid not null default gen_random_uuid(),
  plan_key text not null,
  name text not null,
  description text,
  pricing jsonb default '{}'::jsonb,
  status text default 'draft'::text
);

create table public.suppliers (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  supplier_code text,
  name text not null,
  contact_data jsonb default '{}'::jsonb
);

create table public.support_ticket_assignments (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  record_data jsonb not null default '{}'::jsonb,
  created_at timestamp with time zone default now()
);

create table public.support_ticket_history (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  record_data jsonb not null default '{}'::jsonb,
  created_at timestamp with time zone default now()
);

create table public.support_ticket_messages (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  record_data jsonb not null default '{}'::jsonb,
  created_at timestamp with time zone default now()
);

create table public.support_tickets (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  record_data jsonb not null default '{}'::jsonb,
  created_at timestamp with time zone default now()
);

create table public.system_jobs (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  record_data jsonb not null default '{}'::jsonb,
  created_at timestamp with time zone default now()
);

create table public.teacher_assignments (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  staff_id uuid not null,
  class_subject_id uuid not null,
  starts_on date not null,
  ends_on date,
  created_at timestamp with time zone not null default now()
);

create table public.timetable_entries (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  timetable_id uuid not null,
  class_id uuid not null,
  subject_id uuid not null,
  teacher_id uuid,
  room_id uuid,
  period_id uuid not null,
  weekday smallint not null
);

create table public.timetable_exceptions (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  entry_id uuid not null,
  exception_date date not null,
  exception_type text not null,
  reason text,
  approved_by uuid,
  created_at timestamp with time zone default now()
);

create table public.timetable_periods (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  calendar_id uuid,
  period_code text not null,
  name text,
  start_time time without time zone not null,
  end_time time without time zone not null,
  sort_order integer default 0
);

create table public.timetables (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  academic_year_id uuid not null,
  campus_id uuid,
  version_no integer default 1,
  status text default 'draft'::text,
  effective_from date,
  effective_until date,
  approved_by uuid,
  published_at timestamp with time zone
);

create table public.transport_incidents (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  record_data jsonb not null default '{}'::jsonb,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.transport_route_stops (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  record_data jsonb not null default '{}'::jsonb,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.transport_routes (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  record_data jsonb not null default '{}'::jsonb,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.transport_vehicles (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  record_data jsonb not null default '{}'::jsonb,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.trip_attendance (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  record_data jsonb not null default '{}'::jsonb,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.trip_permissions (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  record_data jsonb not null default '{}'::jsonb,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.trips (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  record_data jsonb not null default '{}'::jsonb,
  status text not null default 'active'::text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.unallocated_credits (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  payment_id uuid not null,
  amount_minor bigint not null,
  currency character(3) not null,
  status text default 'available'::text
);

create table public.usage_records (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  feature_key text not null,
  quantity numeric(14,4) not null,
  period_start timestamp with time zone not null,
  period_end timestamp with time zone not null,
  idempotency_key text not null,
  recorded_at timestamp with time zone default now()
);

create table public.user_profiles (
  id uuid not null,
  display_name text,
  preferred_name text,
  locale text not null default 'en'::text,
  timezone text,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now()
);

create table public.webhook_events (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  record_data jsonb not null default '{}'::jsonb,
  created_at timestamp with time zone default now()
);

create table public.website_articles (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  website_id uuid not null,
  title text not null,
  slug text not null,
  summary text,
  content jsonb default '{}'::jsonb,
  status text default 'draft'::text,
  published_at timestamp with time zone
);

create table public.website_components (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  component_key text not null,
  component_schema jsonb not null,
  version integer default 1,
  status text default 'active'::text
);

create table public.website_domains (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  website_id uuid not null,
  domain_name text not null,
  verification_status text default 'pending'::text,
  verified_at timestamp with time zone
);

create table public.website_events (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  website_id uuid not null,
  title text not null,
  description text,
  start_at timestamp with time zone,
  end_at timestamp with time zone,
  timezone text,
  status text default 'draft'::text,
  visibility text default 'internal'::text
);

create table public.website_form_submissions (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  form_id uuid not null,
  submission_data jsonb not null,
  submitted_at timestamp with time zone default now(),
  review_status text default 'new'::text,
  ip_hash text
);

create table public.website_forms (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  website_id uuid not null,
  name text not null,
  form_schema jsonb not null,
  privacy_notice text,
  publication_status text default 'draft'::text
);

create table public.website_media (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  file_id uuid not null,
  alt_text text,
  rights_status text default 'unverified'::text,
  consent_metadata jsonb default '{}'::jsonb
);

create table public.website_navigation (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  website_id uuid not null,
  menu_key text not null,
  items jsonb default '[]'::jsonb,
  version integer default 1
);

create table public.website_page_versions (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  page_id uuid not null,
  version_no integer not null,
  content_snapshot jsonb not null,
  created_by uuid,
  created_at timestamp with time zone default now()
);

create table public.website_pages (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  website_id uuid not null,
  path text not null,
  title text not null,
  page_type text default 'page'::text,
  status text default 'draft'::text,
  created_at timestamp with time zone default now()
);

create table public.website_publications (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  website_id uuid not null,
  page_id uuid,
  version_id uuid,
  publication_status text not null,
  approved_by uuid,
  published_at timestamp with time zone,
  unpublished_at timestamp with time zone,
  public_snapshot jsonb
);

create table public.website_reusable_blocks (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  name text not null,
  content jsonb not null,
  version integer default 1,
  status text default 'draft'::text
);

create table public.website_sections (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  page_id uuid not null,
  section_type text not null,
  config jsonb default '{}'::jsonb,
  sort_order integer default 0
);

create table public.website_seo_settings (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  website_id uuid not null,
  resource_type text not null,
  resource_id uuid,
  meta_title text,
  meta_description text,
  canonical_url text,
  seo_config jsonb default '{}'::jsonb
);

create table public.website_starter_templates (
  id uuid not null default gen_random_uuid(),
  school_id uuid,
  template_key text not null,
  name text not null,
  config jsonb not null,
  version integer default 1,
  is_global boolean default false,
  status text default 'active'::text
);

create table public.website_themes (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  name text not null,
  theme_config jsonb default '{}'::jsonb,
  version integer default 1,
  status text default 'draft'::text
);

create table public.website_translations (
  id uuid not null default gen_random_uuid(),
  school_id uuid not null,
  website_id uuid not null,
  locale text not null,
  resource_type text not null,
  resource_id uuid,
  translation jsonb not null,
  status text default 'draft'::text
);


-- 2. Constraints (851 total).
-- Catalog-reconstructed constraints. Apply after tables exist.

alter table public.academic_calendars add constraint academic_calendars_pkey PRIMARY KEY (id);
alter table public.academic_calendars add constraint academic_calendars_school_id_code_key UNIQUE (school_id, code);
alter table public.academic_calendars add constraint academic_calendars_school_id_id_key UNIQUE (school_id, id);
alter table public.academic_programmes add constraint academic_programmes_pkey PRIMARY KEY (id);
alter table public.academic_programmes add constraint academic_programmes_school_id_code_key UNIQUE (school_id, code);
alter table public.academic_programmes add constraint academic_programmes_school_id_id_key UNIQUE (school_id, id);
alter table public.academic_terms add constraint academic_terms_check CHECK ((end_date >= start_date));
alter table public.academic_terms add constraint academic_terms_pkey PRIMARY KEY (id);
alter table public.academic_terms add constraint academic_terms_school_id_id_key UNIQUE (school_id, id);
alter table public.academic_terms add constraint academic_terms_status_check CHECK ((status = ANY (ARRAY['planned'::text, 'open'::text, 'closed'::text])));
alter table public.academic_years add constraint academic_years_check CHECK ((end_date >= start_date));
alter table public.academic_years add constraint academic_years_pkey PRIMARY KEY (id);
alter table public.academic_years add constraint academic_years_school_id_id_key UNIQUE (school_id, id);
alter table public.academic_years add constraint academic_years_status_check CHECK ((status = ANY (ARRAY['planned'::text, 'open'::text, 'closed'::text])));
alter table public.accounting_periods add constraint accounting_periods_check CHECK ((end_date >= start_date));
alter table public.accounting_periods add constraint accounting_periods_pkey PRIMARY KEY (id);
alter table public.accounting_periods add constraint accounting_periods_school_id_id_key UNIQUE (school_id, id);
alter table public.activities add constraint activities_pkey PRIMARY KEY (id);
alter table public.activity_memberships add constraint activity_memberships_pkey PRIMARY KEY (id);
alter table public.admission_applicants add constraint admission_applicants_pkey PRIMARY KEY (id);
alter table public.admission_application_fee_snapshots add constraint admission_application_fee_snapshot_school_id_application_id_key UNIQUE (school_id, application_id);
alter table public.admission_application_fee_snapshots add constraint admission_application_fee_snapshots_pkey PRIMARY KEY (id);
alter table public.admission_applications add constraint admission_applications_pkey PRIMARY KEY (id);
alter table public.admission_applications add constraint admission_applications_school_id_id_key UNIQUE (school_id, id);
alter table public.admission_applications add constraint admission_applications_school_id_reference_key UNIQUE (school_id, reference);
alter table public.admission_campaigns add constraint admission_campaigns_pkey PRIMARY KEY (id);
alter table public.admission_campaigns add constraint admission_campaigns_school_id_code_key UNIQUE (school_id, code);
alter table public.admission_campaigns add constraint admission_campaigns_school_id_id_key UNIQUE (school_id, id);
alter table public.admission_documents add constraint admission_documents_pkey PRIMARY KEY (id);
alter table public.admission_fee_settings add constraint admission_fee_settings_pkey PRIMARY KEY (id);
alter table public.admission_fee_settings add constraint admission_fee_settings_school_id_campaign_id_version_key UNIQUE (school_id, campaign_id, version);
alter table public.admission_fee_settings add constraint admission_fee_settings_school_id_id_key UNIQUE (school_id, id);
alter table public.admission_fee_snapshots add constraint admission_fee_snapshots_pkey PRIMARY KEY (id);
alter table public.admission_fee_snapshots add constraint admission_fee_snapshots_school_id_application_id_key UNIQUE (school_id, application_id);
alter table public.admission_guardians add constraint admission_guardians_pkey PRIMARY KEY (id);
alter table public.admission_interviews add constraint admission_interviews_pkey PRIMARY KEY (id);
alter table public.admission_offers add constraint admission_offers_pkey PRIMARY KEY (id);
alter table public.admission_offers add constraint admission_offers_school_id_offer_reference_key UNIQUE (school_id, offer_reference);
alter table public.admission_payment_refunds add constraint admission_payment_refunds_amount_minor_check CHECK ((amount_minor > 0));
alter table public.admission_payment_refunds add constraint admission_payment_refunds_pkey PRIMARY KEY (id);
alter table public.admission_payments add constraint admission_payments_amount_minor_check CHECK ((amount_minor > 0));
alter table public.admission_payments add constraint admission_payments_idempotency_key_key UNIQUE (idempotency_key);
alter table public.admission_payments add constraint admission_payments_pkey PRIMARY KEY (id);
alter table public.admission_payments add constraint admission_payments_school_id_id_key UNIQUE (school_id, id);
alter table public.admission_reviews add constraint admission_reviews_pkey PRIMARY KEY (id);
alter table public.admission_status_history add constraint admission_status_history_pkey PRIMARY KEY (id);
alter table public.admissions_conversion_log add constraint admissions_conversion_log_conversion_key_key UNIQUE (conversion_key);
alter table public.admissions_conversion_log add constraint admissions_conversion_log_pkey PRIMARY KEY (id);
alter table public.announcement_recipients add constraint announcement_recipients_pkey PRIMARY KEY (id);
alter table public.announcements add constraint announcements_pkey PRIMARY KEY (id);
alter table public.announcements add constraint announcements_school_id_id_key UNIQUE (school_id, id);
alter table public.assessment_categories add constraint assessment_categories_pkey PRIMARY KEY (id);
alter table public.assessment_categories add constraint assessment_categories_school_id_id_key UNIQUE (school_id, id);
alter table public.assessment_categories add constraint assessment_categories_weighting_check CHECK (((weighting IS NULL) OR (weighting >= (0)::numeric)));
alter table public.assessment_components add constraint assessment_components_max_score_check CHECK ((max_score > (0)::numeric));
alter table public.assessment_components add constraint assessment_components_pkey PRIMARY KEY (id);
alter table public.assessment_components add constraint assessment_components_school_id_id_key UNIQUE (school_id, id);
alter table public.assessment_periods add constraint assessment_periods_check CHECK ((end_date >= start_date));
alter table public.assessment_periods add constraint assessment_periods_pkey PRIMARY KEY (id);
alter table public.assessment_periods add constraint assessment_periods_school_id_id_key UNIQUE (school_id, id);
alter table public.assessments add constraint assessments_max_score_check CHECK ((max_score > (0)::numeric));
alter table public.assessments add constraint assessments_pkey PRIMARY KEY (id);
alter table public.assessments add constraint assessments_school_id_id_key UNIQUE (school_id, id);
alter table public.assessments add constraint assessments_status_check CHECK ((status = ANY (ARRAY['draft'::text, 'open'::text, 'submitted'::text, 'moderated'::text, 'approved'::text, 'published'::text, 'archived'::text])));
alter table public.attendance_corrections add constraint attendance_corrections_pkey PRIMARY KEY (id);
alter table public.attendance_notifications add constraint attendance_notifications_idempotency_key_key UNIQUE (idempotency_key);
alter table public.attendance_notifications add constraint attendance_notifications_pkey PRIMARY KEY (id);
alter table public.attendance_records add constraint attendance_records_minutes_late_check CHECK ((minutes_late >= 0));
alter table public.attendance_records add constraint attendance_records_pkey PRIMARY KEY (id);
alter table public.attendance_records add constraint attendance_records_school_id_id_key UNIQUE (school_id, id);
alter table public.attendance_records add constraint attendance_records_school_id_session_id_student_id_key UNIQUE (school_id, session_id, student_id);
alter table public.attendance_records add constraint attendance_records_status_check CHECK ((status = ANY (ARRAY['present'::text, 'absent'::text, 'late'::text, 'excused'::text, 'leave'::text, 'unknown'::text])));
alter table public.attendance_sessions add constraint attendance_sessions_pkey PRIMARY KEY (id);
alter table public.attendance_sessions add constraint attendance_sessions_school_id_id_key UNIQUE (school_id, id);
alter table public.attendance_sessions add constraint attendance_sessions_status_check CHECK ((status = ANY (ARRAY['draft'::text, 'submitted'::text, 'approved'::text, 'locked'::text])));
alter table public.audit_logs add constraint audit_logs_pkey PRIMARY KEY (id);
alter table public.backup_inventory add constraint backup_inventory_pkey PRIMARY KEY (id);
alter table public.bank_accounts add constraint bank_accounts_pkey PRIMARY KEY (id);
alter table public.bank_accounts add constraint bank_accounts_school_id_id_key UNIQUE (school_id, id);
alter table public.bank_statement_entries add constraint bank_statement_entries_pkey PRIMARY KEY (id);
alter table public.bank_statement_entries add constraint bank_statement_entries_school_id_dedupe_key_key UNIQUE (school_id, dedupe_key);
alter table public.bank_statement_entries add constraint bank_statement_entries_school_id_id_key UNIQUE (school_id, id);
alter table public.bank_statement_imports add constraint bank_statement_imports_pkey PRIMARY KEY (id);
alter table public.bank_statement_imports add constraint bank_statement_imports_school_id_id_key UNIQUE (school_id, id);
alter table public.billing_customers add constraint billing_customers_pkey PRIMARY KEY (id);
alter table public.billing_customers add constraint billing_customers_school_id_id_key UNIQUE (school_id, id);
alter table public.boarding_assignments add constraint boarding_assignments_pkey PRIMARY KEY (id);
alter table public.boarding_houses add constraint boarding_houses_pkey PRIMARY KEY (id);
alter table public.boarding_rooms add constraint boarding_rooms_pkey PRIMARY KEY (id);
alter table public.budget_items add constraint budget_items_amount_minor_check CHECK ((amount_minor >= 0));
alter table public.budget_items add constraint budget_items_pkey PRIMARY KEY (id);
alter table public.budgets add constraint budgets_amount_minor_check CHECK ((amount_minor >= 0));
alter table public.budgets add constraint budgets_pkey PRIMARY KEY (id);
alter table public.budgets add constraint budgets_school_id_id_key UNIQUE (school_id, id);
alter table public.calendar_events add constraint calendar_events_check CHECK ((end_date >= start_date));
alter table public.calendar_events add constraint calendar_events_pkey PRIMARY KEY (id);
alter table public.calendar_events add constraint calendar_events_visibility_check CHECK ((visibility = ANY (ARRAY['internal'::text, 'guardian'::text, 'public'::text])));
alter table public.chart_of_accounts add constraint chart_of_accounts_pkey PRIMARY KEY (id);
alter table public.chart_of_accounts add constraint chart_of_accounts_school_id_account_code_key UNIQUE (school_id, account_code);
alter table public.chart_of_accounts add constraint chart_of_accounts_school_id_id_key UNIQUE (school_id, id);
alter table public.class_streams add constraint class_streams_capacity_check CHECK (((capacity IS NULL) OR (capacity > 0)));
alter table public.class_streams add constraint class_streams_pkey PRIMARY KEY (id);
alter table public.class_streams add constraint class_streams_school_id_class_id_code_key UNIQUE (school_id, class_id, code);
alter table public.class_streams add constraint class_streams_school_id_id_key UNIQUE (school_id, id);
alter table public.class_subjects add constraint class_subjects_pkey PRIMARY KEY (id);
alter table public.class_subjects add constraint class_subjects_school_id_id_key UNIQUE (school_id, id);
alter table public.classes add constraint classes_capacity_check CHECK (((capacity IS NULL) OR (capacity > 0)));
alter table public.classes add constraint classes_pkey PRIMARY KEY (id);
alter table public.classes add constraint classes_school_id_academic_year_id_code_key UNIQUE (school_id, academic_year_id, code);
alter table public.classes add constraint classes_school_id_id_key UNIQUE (school_id, id);
alter table public.clubs add constraint clubs_pkey PRIMARY KEY (id);
alter table public.communication_provider_logs add constraint communication_provider_logs_pkey PRIMARY KEY (id);
alter table public.consent_records add constraint consent_records_pkey PRIMARY KEY (id);
alter table public.consent_records add constraint consent_records_status_check CHECK ((status = ANY (ARRAY['granted'::text, 'withdrawn'::text, 'expired'::text, 'denied'::text])));
alter table public.credit_notes add constraint credit_notes_amount_minor_check CHECK ((amount_minor > 0));
alter table public.credit_notes add constraint credit_notes_pkey PRIMARY KEY (id);
alter table public.credit_notes add constraint credit_notes_school_id_credit_number_key UNIQUE (school_id, credit_number);
alter table public.currency_conversion_snapshots add constraint currency_conversion_snapshots_pkey PRIMARY KEY (id);
alter table public.currency_conversion_snapshots add constraint currency_conversion_snapshots_school_id_id_key UNIQUE (school_id, id);
alter table public.currency_definitions add constraint currency_definitions_minor_unit_digits_check CHECK (((minor_unit_digits >= 0) AND (minor_unit_digits <= 4)));
alter table public.currency_definitions add constraint currency_definitions_pkey PRIMARY KEY (currency_code);
alter table public.data_deletion_requests add constraint data_deletion_requests_pkey PRIMARY KEY (id);
alter table public.data_export_requests add constraint data_export_requests_pkey PRIMARY KEY (id);
alter table public.document_access_logs add constraint document_access_logs_pkey PRIMARY KEY (id);
alter table public.document_categories add constraint document_categories_pkey PRIMARY KEY (id);
alter table public.document_permissions add constraint document_permissions_pkey PRIMARY KEY (id);
alter table public.document_records add constraint document_records_pkey PRIMARY KEY (id);
alter table public.document_versions add constraint document_versions_pkey PRIMARY KEY (id);
alter table public.enrolment_history add constraint enrolment_history_pkey PRIMARY KEY (id);
alter table public.exchange_rates add constraint exchange_rates_base_currency_quote_currency_rate_at_key UNIQUE (base_currency, quote_currency, rate_at);
alter table public.exchange_rates add constraint exchange_rates_pkey PRIMARY KEY (id);
alter table public.exchange_rates add constraint exchange_rates_rate_check CHECK ((rate > (0)::numeric));
alter table public.expense_categories add constraint expense_categories_pkey PRIMARY KEY (id);
alter table public.expense_categories add constraint expense_categories_school_id_code_key UNIQUE (school_id, code);
alter table public.expense_categories add constraint expense_categories_school_id_id_key UNIQUE (school_id, id);
alter table public.expenses add constraint expenses_amount_minor_check CHECK ((amount_minor > 0));
alter table public.expenses add constraint expenses_pkey PRIMARY KEY (id);
alter table public.fee_assignments add constraint fee_assignments_pkey PRIMARY KEY (id);
alter table public.fee_categories add constraint fee_categories_pkey PRIMARY KEY (id);
alter table public.fee_categories add constraint fee_categories_school_id_code_key UNIQUE (school_id, code);
alter table public.fee_categories add constraint fee_categories_school_id_id_key UNIQUE (school_id, id);
alter table public.fee_structure_items add constraint fee_structure_items_amount_minor_check CHECK ((amount_minor >= 0));
alter table public.fee_structure_items add constraint fee_structure_items_pkey PRIMARY KEY (id);
alter table public.fee_structures add constraint fee_structures_pkey PRIMARY KEY (id);
alter table public.fee_structures add constraint fee_structures_school_id_id_key UNIQUE (school_id, id);
alter table public.file_metadata add constraint file_metadata_byte_size_check CHECK (((byte_size IS NULL) OR (byte_size >= 0)));
alter table public.file_metadata add constraint file_metadata_classification_check CHECK ((classification = ANY (ARRAY['P0'::text, 'P1'::text, 'P2'::text, 'P3'::text])));
alter table public.file_metadata add constraint file_metadata_object_key_key UNIQUE (object_key);
alter table public.file_metadata add constraint file_metadata_pkey PRIMARY KEY (id);
alter table public.file_metadata add constraint file_metadata_scan_status_check CHECK ((scan_status = ANY (ARRAY['pending'::text, 'quarantined'::text, 'clean'::text, 'rejected'::text])));
alter table public.financial_approvals add constraint financial_approvals_pkey PRIMARY KEY (id);
alter table public.grade_levels add constraint grade_levels_pkey PRIMARY KEY (id);
alter table public.grade_levels add constraint grade_levels_school_id_code_key UNIQUE (school_id, code);
alter table public.grade_levels add constraint grade_levels_school_id_id_key UNIQUE (school_id, id);
alter table public.grading_scale_items add constraint grading_scale_items_check CHECK (((min_percent >= (0)::numeric) AND (max_percent <= (100)::numeric) AND (max_percent >= min_percent)));
alter table public.grading_scale_items add constraint grading_scale_items_pkey PRIMARY KEY (id);
alter table public.grading_scale_items add constraint grading_scale_items_school_id_id_key UNIQUE (school_id, id);
alter table public.grading_scale_items add constraint grading_scale_items_school_id_scheme_version_id_grade_code_key UNIQUE (school_id, scheme_version_id, grade_code);
alter table public.grading_scheme_versions add constraint grading_scheme_versions_pkey PRIMARY KEY (id);
alter table public.grading_scheme_versions add constraint grading_scheme_versions_school_id_id_key UNIQUE (school_id, id);
alter table public.grading_scheme_versions add constraint grading_scheme_versions_school_id_scheme_id_version_number_key UNIQUE (school_id, scheme_id, version_number);
alter table public.grading_schemes add constraint grading_schemes_pkey PRIMARY KEY (id);
alter table public.grading_schemes add constraint grading_schemes_school_id_id_key UNIQUE (school_id, id);
alter table public.guardian_access_restrictions add constraint guardian_access_restrictions_check CHECK (((ends_on IS NULL) OR (ends_on >= starts_on)));
alter table public.guardian_access_restrictions add constraint guardian_access_restrictions_pkey PRIMARY KEY (id);
alter table public.guardian_access_restrictions add constraint guardian_access_restrictions_status_check CHECK ((status = ANY (ARRAY['active'::text, 'review'::text, 'expired'::text, 'revoked'::text])));
alter table public.guardian_student_links add constraint guardian_student_links_check CHECK (((valid_until IS NULL) OR (valid_until >= valid_from)));
alter table public.guardian_student_links add constraint guardian_student_links_pkey PRIMARY KEY (id);
alter table public.guardian_student_links add constraint guardian_student_links_school_id_id_key UNIQUE (school_id, id);
alter table public.guardian_student_links add constraint guardian_student_links_verification_status_check CHECK ((verification_status = ANY (ARRAY['pending'::text, 'verified'::text, 'rejected'::text, 'revoked'::text])));
alter table public.guardians add constraint guardians_pkey PRIMARY KEY (id);
alter table public.guardians add constraint guardians_school_id_id_key UNIQUE (school_id, id);
alter table public.health_visits add constraint health_visits_pkey PRIMARY KEY (id);
alter table public.invoice_adjustments add constraint invoice_adjustments_pkey PRIMARY KEY (id);
alter table public.invoice_items add constraint invoice_items_pkey PRIMARY KEY (id);
alter table public.invoices add constraint invoices_pkey PRIMARY KEY (id);
alter table public.invoices add constraint invoices_school_id_id_key UNIQUE (school_id, id);
alter table public.invoices add constraint invoices_school_id_invoice_number_key UNIQUE (school_id, invoice_number);
alter table public.invoices add constraint invoices_status_check CHECK ((status = ANY (ARRAY['draft'::text, 'posted'::text, 'part_paid'::text, 'paid'::text, 'void'::text])));
alter table public.job_failures add constraint job_failures_pkey PRIMARY KEY (id);
alter table public.journal_entries add constraint journal_entries_pkey PRIMARY KEY (id);
alter table public.journal_entries add constraint journal_entries_school_id_entry_number_key UNIQUE (school_id, entry_number);
alter table public.journal_entries add constraint journal_entries_school_id_id_key UNIQUE (school_id, id);
alter table public.journal_lines add constraint journal_lines_check CHECK (((debit_minor = 0) <> (credit_minor = 0)));
alter table public.journal_lines add constraint journal_lines_credit_minor_check CHECK ((credit_minor >= 0));
alter table public.journal_lines add constraint journal_lines_debit_minor_check CHECK ((debit_minor >= 0));
alter table public.journal_lines add constraint journal_lines_pkey PRIMARY KEY (id);
alter table public.library_book_copies add constraint library_book_copies_pkey PRIMARY KEY (id);
alter table public.library_books add constraint library_books_pkey PRIMARY KEY (id);
alter table public.library_categories add constraint library_categories_pkey PRIMARY KEY (id);
alter table public.library_fines add constraint library_fines_pkey PRIMARY KEY (id);
alter table public.library_loans add constraint library_loans_pkey PRIMARY KEY (id);
alter table public.library_reservations add constraint library_reservations_pkey PRIMARY KEY (id);
alter table public.mark_moderation add constraint mark_moderation_pkey PRIMARY KEY (id);
alter table public.meal_attendance add constraint meal_attendance_pkey PRIMARY KEY (id);
alter table public.meal_orders add constraint meal_orders_pkey PRIMARY KEY (id);
alter table public.meal_plans add constraint meal_plans_pkey PRIMARY KEY (id);
alter table public.medication_administration_events add constraint medication_administration_events_pkey PRIMARY KEY (id);
alter table public.medication_records add constraint medication_records_pkey PRIMARY KEY (id);
alter table public.membership_roles add constraint membership_roles_check CHECK (((valid_until IS NULL) OR (valid_until > valid_from)));
alter table public.membership_roles add constraint membership_roles_pkey PRIMARY KEY (id);
alter table public.membership_roles add constraint membership_roles_school_id_id_key UNIQUE (school_id, id);
alter table public.message_attachments add constraint message_attachments_pkey PRIMARY KEY (id);
alter table public.message_moderation_actions add constraint message_moderation_actions_pkey PRIMARY KEY (id);
alter table public.message_read_receipts add constraint message_read_receipts_pkey PRIMARY KEY (id);
alter table public.message_read_receipts add constraint message_read_receipts_school_id_message_id_user_id_key UNIQUE (school_id, message_id, user_id);
alter table public.message_recipients add constraint message_recipients_pkey PRIMARY KEY (id);
alter table public.message_recipients add constraint message_recipients_school_id_message_id_user_id_key UNIQUE (school_id, message_id, user_id);
alter table public.message_threads add constraint message_threads_pkey PRIMARY KEY (id);
alter table public.message_threads add constraint message_threads_school_id_id_key UNIQUE (school_id, id);
alter table public.messages add constraint messages_pkey PRIMARY KEY (id);
alter table public.messages add constraint messages_school_id_id_key UNIQUE (school_id, id);
alter table public.notification_deliveries add constraint notification_deliveries_idempotency_key_key UNIQUE (idempotency_key);
alter table public.notification_deliveries add constraint notification_deliveries_pkey PRIMARY KEY (id);
alter table public.notification_preferences add constraint notification_preferences_pkey PRIMARY KEY (id);
alter table public.notification_preferences add constraint notification_preferences_school_id_user_id_key UNIQUE (school_id, user_id);
alter table public.notification_templates add constraint notification_templates_pkey PRIMARY KEY (id);
alter table public.payment_allocations add constraint payment_allocations_amount_minor_check CHECK ((amount_minor > 0));
alter table public.payment_allocations add constraint payment_allocations_pkey PRIMARY KEY (id);
alter table public.payment_methods add constraint payment_methods_pkey PRIMARY KEY (id);
alter table public.payments add constraint payments_amount_minor_check CHECK ((amount_minor > 0));
alter table public.payments add constraint payments_idempotency_key_key UNIQUE (idempotency_key);
alter table public.payments add constraint payments_pkey PRIMARY KEY (id);
alter table public.payments add constraint payments_school_id_id_key UNIQUE (school_id, id);
alter table public.payments add constraint payments_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'verified'::text, 'rejected'::text, 'reversed'::text])));
alter table public.permissions add constraint permissions_permission_key_key UNIQUE (permission_key);
alter table public.permissions add constraint permissions_pkey PRIMARY KEY (id);
alter table public.platform_access_grants add constraint platform_access_grants_check CHECK ((ends_at > starts_at));
alter table public.platform_access_grants add constraint platform_access_grants_pkey PRIMARY KEY (id);
alter table public.platform_roles add constraint platform_roles_check CHECK (((valid_until IS NULL) OR (valid_until > valid_from)));
alter table public.platform_roles add constraint platform_roles_pkey PRIMARY KEY (id);
alter table public.platform_settings add constraint platform_settings_pkey PRIMARY KEY (setting_key);
alter table public.portal_access_logs add constraint portal_access_logs_pkey PRIMARY KEY (id);
alter table public.portal_device_tokens add constraint portal_device_tokens_pkey PRIMARY KEY (id);
alter table public.portal_device_tokens add constraint portal_device_tokens_token_hash_key UNIQUE (token_hash);
alter table public.portal_notifications add constraint portal_notifications_pkey PRIMARY KEY (id);
alter table public.portal_notifications add constraint portal_notifications_school_id_id_key UNIQUE (school_id, id);
alter table public.portal_preferences add constraint portal_preferences_pkey PRIMARY KEY (id);
alter table public.portal_preferences add constraint portal_preferences_school_id_user_id_key UNIQUE (school_id, user_id);
alter table public.promotion_redemptions add constraint promotion_redemptions_pkey PRIMARY KEY (id);
alter table public.promotion_redemptions add constraint promotion_redemptions_school_id_promotion_id_key UNIQUE (school_id, promotion_id);
alter table public.promotion_rules add constraint promotion_rules_pkey PRIMARY KEY (id);
alter table public.promotions add constraint promotions_code_key UNIQUE (code);
alter table public.promotions add constraint promotions_pkey PRIMARY KEY (id);
alter table public.purchase_requests add constraint purchase_requests_amount_minor_check CHECK ((amount_minor > 0));
alter table public.purchase_requests add constraint purchase_requests_pkey PRIMARY KEY (id);
alter table public.receipts add constraint receipts_pkey PRIMARY KEY (id);
alter table public.receipts add constraint receipts_school_id_receipt_number_key UNIQUE (school_id, receipt_number);
alter table public.reconciliation_matches add constraint reconciliation_matches_matched_amount_minor_check CHECK ((matched_amount_minor > 0));
alter table public.reconciliation_matches add constraint reconciliation_matches_pkey PRIMARY KEY (id);
alter table public.recovery_events add constraint recovery_events_pkey PRIMARY KEY (id);
alter table public.refund_approvals add constraint refund_approvals_pkey PRIMARY KEY (id);
alter table public.refunds add constraint refunds_amount_minor_check CHECK ((amount_minor > 0));
alter table public.refunds add constraint refunds_pkey PRIMARY KEY (id);
alter table public.refunds add constraint refunds_school_id_id_key UNIQUE (school_id, id);
alter table public.report_card_items add constraint report_card_items_pkey PRIMARY KEY (id);
alter table public.report_card_templates add constraint report_card_templates_pkey PRIMARY KEY (id);
alter table public.report_card_templates add constraint report_card_templates_school_id_id_key UNIQUE (school_id, id);
alter table public.report_cards add constraint report_cards_pkey PRIMARY KEY (id);
alter table public.report_cards add constraint report_cards_school_id_id_key UNIQUE (school_id, id);
alter table public.restricted_record_access_logs add constraint restricted_record_access_logs_pkey PRIMARY KEY (id);
alter table public.retention_rules add constraint retention_rules_pkey PRIMARY KEY (id);
alter table public.role_permissions add constraint role_permissions_pkey PRIMARY KEY (id);
alter table public.role_permissions add constraint role_permissions_role_id_permission_id_key UNIQUE (role_id, permission_id);
alter table public.roles add constraint roles_pkey PRIMARY KEY (id);
alter table public.safeguarding_action_plans add constraint safeguarding_action_plans_pkey PRIMARY KEY (id);
alter table public.safeguarding_incidents add constraint safeguarding_incidents_pkey PRIMARY KEY (id);
alter table public.safeguarding_referrals add constraint safeguarding_referrals_pkey PRIMARY KEY (id);
alter table public.school_campuses add constraint school_campuses_pkey PRIMARY KEY (id);
alter table public.school_campuses add constraint school_campuses_school_id_code_key UNIQUE (school_id, code);
alter table public.school_campuses add constraint school_campuses_school_id_id_key UNIQUE (school_id, id);
alter table public.school_group_memberships add constraint school_group_memberships_check CHECK (((left_on IS NULL) OR (left_on >= joined_on)));
alter table public.school_group_memberships add constraint school_group_memberships_pkey PRIMARY KEY (id);
alter table public.school_group_memberships add constraint school_group_memberships_school_id_group_id_key UNIQUE (school_id, group_id);
alter table public.school_groups add constraint school_groups_group_code_key UNIQUE (group_code);
alter table public.school_groups add constraint school_groups_pkey PRIMARY KEY (id);
alter table public.school_memberships add constraint school_memberships_pkey PRIMARY KEY (id);
alter table public.school_memberships add constraint school_memberships_school_id_id_key UNIQUE (school_id, id);
alter table public.school_memberships add constraint school_memberships_status_check CHECK ((status = ANY (ARRAY['invited'::text, 'active'::text, 'suspended'::text, 'ended'::text])));
alter table public.school_rooms add constraint school_rooms_pkey PRIMARY KEY (id);
alter table public.school_rooms add constraint school_rooms_school_id_id_key UNIQUE (school_id, id);
alter table public.school_rooms add constraint school_rooms_school_id_room_code_key UNIQUE (school_id, room_code);
alter table public.school_subscriptions add constraint school_subscriptions_pkey PRIMARY KEY (id);
alter table public.school_subscriptions add constraint school_subscriptions_school_id_id_key UNIQUE (school_id, id);
alter table public.school_websites add constraint school_websites_pkey PRIMARY KEY (id);
alter table public.school_websites add constraint school_websites_school_id_id_key UNIQUE (school_id, id);
alter table public.school_websites add constraint school_websites_school_id_slug_key UNIQUE (school_id, slug);
alter table public.schools add constraint schools_pkey PRIMARY KEY (id);
alter table public.schools add constraint schools_slug_key UNIQUE (slug);
alter table public.schools add constraint schools_status_check CHECK ((status = ANY (ARRAY['onboarding'::text, 'trial'::text, 'active'::text, 'suspended'::text, 'closed'::text])));
alter table public.security_events add constraint security_events_pkey PRIMARY KEY (id);
alter table public.security_events add constraint security_events_severity_check CHECK ((severity = ANY (ARRAY['info'::text, 'warning'::text, 'high'::text, 'critical'::text])));
alter table public.service_incidents add constraint service_incidents_pkey PRIMARY KEY (id);
alter table public.staff add constraint staff_pkey PRIMARY KEY (id);
alter table public.staff add constraint staff_school_id_id_key UNIQUE (school_id, id);
alter table public.staff add constraint staff_school_id_staff_number_key UNIQUE (school_id, staff_number);
alter table public.staff add constraint staff_status_check CHECK ((status = ANY (ARRAY['active'::text, 'inactive'::text, 'leave'::text, 'terminated'::text])));
alter table public.staff_department_memberships add constraint staff_department_memberships_check CHECK (((ends_on IS NULL) OR (ends_on >= starts_on)));
alter table public.staff_department_memberships add constraint staff_department_memberships_pkey PRIMARY KEY (id);
alter table public.staff_departments add constraint staff_departments_pkey PRIMARY KEY (id);
alter table public.staff_departments add constraint staff_departments_school_id_code_key UNIQUE (school_id, code);
alter table public.staff_departments add constraint staff_departments_school_id_id_key UNIQUE (school_id, id);
alter table public.staff_documents add constraint staff_documents_pkey PRIMARY KEY (id);
alter table public.staff_employment add constraint staff_employment_check CHECK (((end_date IS NULL) OR (end_date >= start_date)));
alter table public.staff_employment add constraint staff_employment_pkey PRIMARY KEY (id);
alter table public.staff_employment add constraint staff_employment_school_id_id_key UNIQUE (school_id, id);
alter table public.staff_qualifications add constraint staff_qualifications_pkey PRIMARY KEY (id);
alter table public.student_allergies add constraint student_allergies_pkey PRIMARY KEY (id);
alter table public.student_class_assignments add constraint student_class_assignments_check CHECK (((ends_on IS NULL) OR (ends_on >= starts_on)));
alter table public.student_class_assignments add constraint student_class_assignments_pkey PRIMARY KEY (id);
alter table public.student_class_assignments add constraint student_class_assignments_school_id_id_key UNIQUE (school_id, id);
alter table public.student_emergency_contacts add constraint student_emergency_contacts_check CHECK (((valid_until IS NULL) OR (valid_until >= valid_from)));
alter table public.student_emergency_contacts add constraint student_emergency_contacts_pkey PRIMARY KEY (id);
alter table public.student_emergency_contacts add constraint student_emergency_contacts_priority_check CHECK ((priority > 0));
alter table public.student_enrolments add constraint student_enrolments_check CHECK (((end_date IS NULL) OR (end_date >= start_date)));
alter table public.student_enrolments add constraint student_enrolments_pkey PRIMARY KEY (id);
alter table public.student_enrolments add constraint student_enrolments_school_id_id_key UNIQUE (school_id, id);
alter table public.student_enrolments add constraint student_enrolments_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'active'::text, 'paused'::text, 'transferred'::text, 'completed'::text, 'withdrawn'::text])));
alter table public.student_health_conditions add constraint student_health_conditions_pkey PRIMARY KEY (id);
alter table public.student_health_profiles add constraint student_health_profiles_pkey PRIMARY KEY (id);
alter table public.student_marks add constraint student_marks_mark_status_check CHECK ((mark_status = ANY (ARRAY['scored'::text, 'absent'::text, 'excused'::text, 'exempt'::text, 'pending'::text])));
alter table public.student_marks add constraint student_marks_pkey PRIMARY KEY (id);
alter table public.student_marks add constraint student_marks_school_id_id_key UNIQUE (school_id, id);
alter table public.student_results add constraint student_results_pkey PRIMARY KEY (id);
alter table public.student_results add constraint student_results_school_id_assessment_id_student_id_key UNIQUE (school_id, assessment_id, student_id);
alter table public.student_results add constraint student_results_school_id_id_key UNIQUE (school_id, id);
alter table public.student_transport_assignments add constraint student_transport_assignments_pkey PRIMARY KEY (id);
alter table public.students add constraint students_check CHECK (((leaving_date IS NULL) OR (admission_date IS NULL) OR (leaving_date >= admission_date)));
alter table public.students add constraint students_pkey PRIMARY KEY (id);
alter table public.students add constraint students_school_id_id_key UNIQUE (school_id, id);
alter table public.students add constraint students_school_id_student_number_key UNIQUE (school_id, student_number);
alter table public.students add constraint students_status_check CHECK ((status = ANY (ARRAY['applicant'::text, 'enrolled'::text, 'withdrawn'::text, 'graduated'::text, 'archived'::text])));
alter table public.subjects add constraint subjects_pkey PRIMARY KEY (id);
alter table public.subjects add constraint subjects_school_id_code_key UNIQUE (school_id, code);
alter table public.subjects add constraint subjects_school_id_id_key UNIQUE (school_id, id);
alter table public.subscription_events add constraint subscription_events_pkey PRIMARY KEY (id);
alter table public.subscription_features add constraint subscription_features_pkey PRIMARY KEY (id);
alter table public.subscription_features add constraint subscription_features_plan_id_feature_key_key UNIQUE (plan_id, feature_key);
alter table public.subscription_invoices add constraint subscription_invoices_pkey PRIMARY KEY (id);
alter table public.subscription_invoices add constraint subscription_invoices_school_id_id_key UNIQUE (school_id, id);
alter table public.subscription_invoices add constraint subscription_invoices_school_id_invoice_number_key UNIQUE (school_id, invoice_number);
alter table public.subscription_items add constraint subscription_items_pkey PRIMARY KEY (id);
alter table public.subscription_payments add constraint subscription_payments_idempotency_key_key UNIQUE (idempotency_key);
alter table public.subscription_payments add constraint subscription_payments_pkey PRIMARY KEY (id);
alter table public.subscription_plans add constraint subscription_plans_pkey PRIMARY KEY (id);
alter table public.subscription_plans add constraint subscription_plans_plan_key_key UNIQUE (plan_key);
alter table public.suppliers add constraint suppliers_pkey PRIMARY KEY (id);
alter table public.suppliers add constraint suppliers_school_id_id_key UNIQUE (school_id, id);
alter table public.suppliers add constraint suppliers_school_id_supplier_code_key UNIQUE (school_id, supplier_code);
alter table public.support_ticket_assignments add constraint support_ticket_assignments_pkey PRIMARY KEY (id);
alter table public.support_ticket_history add constraint support_ticket_history_pkey PRIMARY KEY (id);
alter table public.support_ticket_messages add constraint support_ticket_messages_pkey PRIMARY KEY (id);
alter table public.support_tickets add constraint support_tickets_pkey PRIMARY KEY (id);
alter table public.system_jobs add constraint system_jobs_pkey PRIMARY KEY (id);
alter table public.teacher_assignments add constraint teacher_assignments_check CHECK (((ends_on IS NULL) OR (ends_on >= starts_on)));
alter table public.teacher_assignments add constraint teacher_assignments_pkey PRIMARY KEY (id);
alter table public.timetable_entries add constraint timetable_entries_pkey PRIMARY KEY (id);
alter table public.timetable_entries add constraint timetable_entries_school_id_id_key UNIQUE (school_id, id);
alter table public.timetable_entries add constraint timetable_entries_weekday_check CHECK (((weekday >= 1) AND (weekday <= 7)));
alter table public.timetable_exceptions add constraint timetable_exceptions_pkey PRIMARY KEY (id);
alter table public.timetable_periods add constraint timetable_periods_check CHECK ((end_time > start_time));
alter table public.timetable_periods add constraint timetable_periods_pkey PRIMARY KEY (id);
alter table public.timetable_periods add constraint timetable_periods_school_id_id_key UNIQUE (school_id, id);
alter table public.timetable_periods add constraint timetable_periods_school_id_period_code_key UNIQUE (school_id, period_code);
alter table public.timetables add constraint timetables_pkey PRIMARY KEY (id);
alter table public.timetables add constraint timetables_school_id_id_key UNIQUE (school_id, id);
alter table public.transport_incidents add constraint transport_incidents_pkey PRIMARY KEY (id);
alter table public.transport_route_stops add constraint transport_route_stops_pkey PRIMARY KEY (id);
alter table public.transport_routes add constraint transport_routes_pkey PRIMARY KEY (id);
alter table public.transport_vehicles add constraint transport_vehicles_pkey PRIMARY KEY (id);
alter table public.trip_attendance add constraint trip_attendance_pkey PRIMARY KEY (id);
alter table public.trip_permissions add constraint trip_permissions_pkey PRIMARY KEY (id);
alter table public.trips add constraint trips_pkey PRIMARY KEY (id);
alter table public.unallocated_credits add constraint unallocated_credits_amount_minor_check CHECK ((amount_minor >= 0));
alter table public.unallocated_credits add constraint unallocated_credits_pkey PRIMARY KEY (id);
alter table public.usage_records add constraint usage_records_idempotency_key_key UNIQUE (idempotency_key);
alter table public.usage_records add constraint usage_records_pkey PRIMARY KEY (id);
alter table public.user_profiles add constraint user_profiles_pkey PRIMARY KEY (id);
alter table public.webhook_events add constraint webhook_events_pkey PRIMARY KEY (id);
alter table public.website_articles add constraint website_articles_pkey PRIMARY KEY (id);
alter table public.website_articles add constraint website_articles_school_id_id_key UNIQUE (school_id, id);
alter table public.website_articles add constraint website_articles_school_id_website_id_slug_key UNIQUE (school_id, website_id, slug);
alter table public.website_components add constraint website_components_pkey PRIMARY KEY (id);
alter table public.website_components add constraint website_components_school_id_component_key_key UNIQUE (school_id, component_key);
alter table public.website_domains add constraint website_domains_domain_name_key UNIQUE (domain_name);
alter table public.website_domains add constraint website_domains_pkey PRIMARY KEY (id);
alter table public.website_events add constraint website_events_pkey PRIMARY KEY (id);
alter table public.website_form_submissions add constraint website_form_submissions_pkey PRIMARY KEY (id);
alter table public.website_forms add constraint website_forms_pkey PRIMARY KEY (id);
alter table public.website_forms add constraint website_forms_school_id_id_key UNIQUE (school_id, id);
alter table public.website_media add constraint website_media_pkey PRIMARY KEY (id);
alter table public.website_navigation add constraint website_navigation_pkey PRIMARY KEY (id);
alter table public.website_page_versions add constraint website_page_versions_pkey PRIMARY KEY (id);
alter table public.website_page_versions add constraint website_page_versions_school_id_id_key UNIQUE (school_id, id);
alter table public.website_page_versions add constraint website_page_versions_school_id_page_id_version_no_key UNIQUE (school_id, page_id, version_no);
alter table public.website_pages add constraint website_pages_pkey PRIMARY KEY (id);
alter table public.website_pages add constraint website_pages_school_id_id_key UNIQUE (school_id, id);
alter table public.website_pages add constraint website_pages_school_id_website_id_path_key UNIQUE (school_id, website_id, path);
alter table public.website_publications add constraint website_publications_pkey PRIMARY KEY (id);
alter table public.website_reusable_blocks add constraint website_reusable_blocks_pkey PRIMARY KEY (id);
alter table public.website_sections add constraint website_sections_pkey PRIMARY KEY (id);
alter table public.website_seo_settings add constraint website_seo_settings_pkey PRIMARY KEY (id);
alter table public.website_starter_templates add constraint website_starter_templates_pkey PRIMARY KEY (id);
alter table public.website_themes add constraint website_themes_pkey PRIMARY KEY (id);
alter table public.website_themes add constraint website_themes_school_id_id_key UNIQUE (school_id, id);
alter table public.website_translations add constraint website_translations_pkey PRIMARY KEY (id);

-- Add foreign keys only after all referenced primary/unique constraints exist.
alter table public.academic_calendars add constraint academic_calendars_school_id_campus_id_fkey FOREIGN KEY (school_id, campus_id) REFERENCES school_campuses(school_id, id);
alter table public.academic_calendars add constraint academic_calendars_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.academic_calendars add constraint academic_calendars_school_id_programme_id_fkey FOREIGN KEY (school_id, programme_id) REFERENCES academic_programmes(school_id, id);
alter table public.academic_programmes add constraint academic_programmes_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.academic_terms add constraint academic_terms_school_id_academic_year_id_fkey FOREIGN KEY (school_id, academic_year_id) REFERENCES academic_years(school_id, id);
alter table public.academic_terms add constraint academic_terms_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.academic_years add constraint academic_years_school_id_calendar_id_fkey FOREIGN KEY (school_id, calendar_id) REFERENCES academic_calendars(school_id, id);
alter table public.academic_years add constraint academic_years_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.accounting_periods add constraint accounting_periods_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.activities add constraint activities_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.activity_memberships add constraint activity_memberships_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.admission_applicants add constraint admission_applicants_school_id_application_id_fkey FOREIGN KEY (school_id, application_id) REFERENCES admission_applications(school_id, id);
alter table public.admission_applicants add constraint admission_applicants_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.admission_application_fee_snapshots add constraint admission_application_fee_snapsho_school_id_application_id_fkey FOREIGN KEY (school_id, application_id) REFERENCES admission_applications(school_id, id);
alter table public.admission_application_fee_snapshots add constraint admission_application_fee_snapshots_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.admission_application_fee_snapshots add constraint admission_application_fee_snapshots_school_id_setting_id_fkey FOREIGN KEY (school_id, setting_id) REFERENCES admission_fee_settings(school_id, id);
alter table public.admission_applications add constraint admission_applications_school_id_campaign_id_fkey FOREIGN KEY (school_id, campaign_id) REFERENCES admission_campaigns(school_id, id);
alter table public.admission_applications add constraint admission_applications_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.admission_campaigns add constraint admission_campaigns_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.admission_documents add constraint admission_documents_file_id_fkey FOREIGN KEY (file_id) REFERENCES file_metadata(id);
alter table public.admission_documents add constraint admission_documents_school_id_application_id_fkey FOREIGN KEY (school_id, application_id) REFERENCES admission_applications(school_id, id);
alter table public.admission_documents add constraint admission_documents_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.admission_fee_settings add constraint admission_fee_settings_school_id_campaign_id_fkey FOREIGN KEY (school_id, campaign_id) REFERENCES admission_campaigns(school_id, id);
alter table public.admission_fee_settings add constraint admission_fee_settings_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.admission_fee_snapshots add constraint admission_fee_snapshots_school_id_application_id_fkey FOREIGN KEY (school_id, application_id) REFERENCES admission_applications(school_id, id);
alter table public.admission_fee_snapshots add constraint admission_fee_snapshots_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.admission_fee_snapshots add constraint admission_fee_snapshots_school_id_setting_id_fkey FOREIGN KEY (school_id, setting_id) REFERENCES admission_fee_settings(school_id, id);
alter table public.admission_guardians add constraint admission_guardians_school_id_application_id_fkey FOREIGN KEY (school_id, application_id) REFERENCES admission_applications(school_id, id);
alter table public.admission_guardians add constraint admission_guardians_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.admission_interviews add constraint admission_interviews_interviewer_id_fkey FOREIGN KEY (interviewer_id) REFERENCES auth.users(id);
alter table public.admission_interviews add constraint admission_interviews_school_id_application_id_fkey FOREIGN KEY (school_id, application_id) REFERENCES admission_applications(school_id, id);
alter table public.admission_interviews add constraint admission_interviews_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.admission_offers add constraint admission_offers_school_id_application_id_fkey FOREIGN KEY (school_id, application_id) REFERENCES admission_applications(school_id, id);
alter table public.admission_offers add constraint admission_offers_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.admission_payment_refunds add constraint admission_payment_refunds_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES auth.users(id);
alter table public.admission_payment_refunds add constraint admission_payment_refunds_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.admission_payment_refunds add constraint admission_payment_refunds_school_id_payment_id_fkey FOREIGN KEY (school_id, payment_id) REFERENCES admission_payments(school_id, id);
alter table public.admission_payments add constraint admission_payments_school_id_application_id_fkey FOREIGN KEY (school_id, application_id) REFERENCES admission_applications(school_id, id);
alter table public.admission_payments add constraint admission_payments_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.admission_payments add constraint admission_payments_verified_by_fkey FOREIGN KEY (verified_by) REFERENCES auth.users(id);
alter table public.admission_reviews add constraint admission_reviews_reviewer_id_fkey FOREIGN KEY (reviewer_id) REFERENCES auth.users(id);
alter table public.admission_reviews add constraint admission_reviews_school_id_application_id_fkey FOREIGN KEY (school_id, application_id) REFERENCES admission_applications(school_id, id);
alter table public.admission_reviews add constraint admission_reviews_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.admission_status_history add constraint admission_status_history_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES auth.users(id);
alter table public.admission_status_history add constraint admission_status_history_school_id_application_id_fkey FOREIGN KEY (school_id, application_id) REFERENCES admission_applications(school_id, id);
alter table public.admission_status_history add constraint admission_status_history_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.admissions_conversion_log add constraint admissions_conversion_log_school_id_application_id_fkey FOREIGN KEY (school_id, application_id) REFERENCES admission_applications(school_id, id);
alter table public.admissions_conversion_log add constraint admissions_conversion_log_school_id_enrolment_id_fkey FOREIGN KEY (school_id, enrolment_id) REFERENCES student_enrolments(school_id, id);
alter table public.admissions_conversion_log add constraint admissions_conversion_log_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.admissions_conversion_log add constraint admissions_conversion_log_school_id_student_id_fkey FOREIGN KEY (school_id, student_id) REFERENCES students(school_id, id);
alter table public.announcement_recipients add constraint announcement_recipients_school_id_announcement_id_fkey FOREIGN KEY (school_id, announcement_id) REFERENCES announcements(school_id, id);
alter table public.announcement_recipients add constraint announcement_recipients_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.announcement_recipients add constraint announcement_recipients_school_id_guardian_link_id_fkey FOREIGN KEY (school_id, guardian_link_id) REFERENCES guardian_student_links(school_id, id);
alter table public.announcement_recipients add constraint announcement_recipients_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id);
alter table public.announcements add constraint announcements_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id);
alter table public.announcements add constraint announcements_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.assessment_categories add constraint assessment_categories_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.assessment_components add constraint assessment_components_school_id_assessment_id_fkey FOREIGN KEY (school_id, assessment_id) REFERENCES assessments(school_id, id);
alter table public.assessment_components add constraint assessment_components_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.assessment_periods add constraint assessment_periods_school_id_academic_year_id_fkey FOREIGN KEY (school_id, academic_year_id) REFERENCES academic_years(school_id, id);
alter table public.assessment_periods add constraint assessment_periods_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.assessment_periods add constraint assessment_periods_school_id_term_id_fkey FOREIGN KEY (school_id, term_id) REFERENCES academic_terms(school_id, id);
alter table public.assessments add constraint assessments_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES auth.users(id);
alter table public.assessments add constraint assessments_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id);
alter table public.assessments add constraint assessments_school_id_assessment_period_id_fkey FOREIGN KEY (school_id, assessment_period_id) REFERENCES assessment_periods(school_id, id);
alter table public.assessments add constraint assessments_school_id_category_id_fkey FOREIGN KEY (school_id, category_id) REFERENCES assessment_categories(school_id, id);
alter table public.assessments add constraint assessments_school_id_class_subject_id_fkey FOREIGN KEY (school_id, class_subject_id) REFERENCES class_subjects(school_id, id);
alter table public.assessments add constraint assessments_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.assessments add constraint assessments_school_id_scheme_version_id_fkey FOREIGN KEY (school_id, scheme_version_id) REFERENCES grading_scheme_versions(school_id, id);
alter table public.attendance_corrections add constraint attendance_corrections_requested_by_fkey FOREIGN KEY (requested_by) REFERENCES auth.users(id);
alter table public.attendance_corrections add constraint attendance_corrections_reviewed_by_fkey FOREIGN KEY (reviewed_by) REFERENCES auth.users(id);
alter table public.attendance_corrections add constraint attendance_corrections_school_id_attendance_record_id_fkey FOREIGN KEY (school_id, attendance_record_id) REFERENCES attendance_records(school_id, id);
alter table public.attendance_corrections add constraint attendance_corrections_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.attendance_notifications add constraint attendance_notifications_school_id_attendance_record_id_fkey FOREIGN KEY (school_id, attendance_record_id) REFERENCES attendance_records(school_id, id);
alter table public.attendance_notifications add constraint attendance_notifications_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.attendance_notifications add constraint attendance_notifications_school_id_guardian_link_id_fkey FOREIGN KEY (school_id, guardian_link_id) REFERENCES guardian_student_links(school_id, id);
alter table public.attendance_records add constraint attendance_records_recorded_by_fkey FOREIGN KEY (recorded_by) REFERENCES auth.users(id);
alter table public.attendance_records add constraint attendance_records_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.attendance_records add constraint attendance_records_school_id_session_id_fkey FOREIGN KEY (school_id, session_id) REFERENCES attendance_sessions(school_id, id);
alter table public.attendance_records add constraint attendance_records_school_id_student_id_fkey FOREIGN KEY (school_id, student_id) REFERENCES students(school_id, id);
alter table public.attendance_sessions add constraint attendance_sessions_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES auth.users(id);
alter table public.attendance_sessions add constraint attendance_sessions_recorded_by_fkey FOREIGN KEY (recorded_by) REFERENCES auth.users(id);
alter table public.attendance_sessions add constraint attendance_sessions_school_id_academic_term_id_fkey FOREIGN KEY (school_id, academic_term_id) REFERENCES academic_terms(school_id, id);
alter table public.attendance_sessions add constraint attendance_sessions_school_id_class_id_fkey FOREIGN KEY (school_id, class_id) REFERENCES classes(school_id, id);
alter table public.attendance_sessions add constraint attendance_sessions_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.attendance_sessions add constraint attendance_sessions_school_id_stream_id_fkey FOREIGN KEY (school_id, stream_id) REFERENCES class_streams(school_id, id);
alter table public.audit_logs add constraint audit_logs_actor_user_id_fkey FOREIGN KEY (actor_user_id) REFERENCES auth.users(id);
alter table public.audit_logs add constraint audit_logs_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.backup_inventory add constraint backup_inventory_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.bank_accounts add constraint bank_accounts_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.bank_statement_entries add constraint bank_statement_entries_school_id_bank_account_id_fkey FOREIGN KEY (school_id, bank_account_id) REFERENCES bank_accounts(school_id, id);
alter table public.bank_statement_entries add constraint bank_statement_entries_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.bank_statement_entries add constraint bank_statement_entries_school_id_import_id_fkey FOREIGN KEY (school_id, import_id) REFERENCES bank_statement_imports(school_id, id);
alter table public.bank_statement_imports add constraint bank_statement_imports_file_id_fkey FOREIGN KEY (file_id) REFERENCES file_metadata(id);
alter table public.bank_statement_imports add constraint bank_statement_imports_school_id_bank_account_id_fkey FOREIGN KEY (school_id, bank_account_id) REFERENCES bank_accounts(school_id, id);
alter table public.bank_statement_imports add constraint bank_statement_imports_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.billing_customers add constraint billing_customers_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.boarding_assignments add constraint boarding_assignments_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.boarding_houses add constraint boarding_houses_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.boarding_rooms add constraint boarding_rooms_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.budget_items add constraint budget_items_school_id_budget_id_fkey FOREIGN KEY (school_id, budget_id) REFERENCES budgets(school_id, id);
alter table public.budget_items add constraint budget_items_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.budgets add constraint budgets_school_id_account_id_fkey FOREIGN KEY (school_id, account_id) REFERENCES chart_of_accounts(school_id, id);
alter table public.budgets add constraint budgets_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.budgets add constraint budgets_school_id_period_id_fkey FOREIGN KEY (school_id, period_id) REFERENCES accounting_periods(school_id, id);
alter table public.calendar_events add constraint calendar_events_school_id_calendar_id_fkey FOREIGN KEY (school_id, calendar_id) REFERENCES academic_calendars(school_id, id);
alter table public.calendar_events add constraint calendar_events_school_id_campus_id_fkey FOREIGN KEY (school_id, campus_id) REFERENCES school_campuses(school_id, id);
alter table public.calendar_events add constraint calendar_events_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.chart_of_accounts add constraint chart_of_accounts_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.chart_of_accounts add constraint chart_of_accounts_school_id_parent_account_id_fkey FOREIGN KEY (school_id, parent_account_id) REFERENCES chart_of_accounts(school_id, id);
alter table public.class_streams add constraint class_streams_school_id_class_id_fkey FOREIGN KEY (school_id, class_id) REFERENCES classes(school_id, id);
alter table public.class_streams add constraint class_streams_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.class_subjects add constraint class_subjects_school_id_academic_year_id_fkey FOREIGN KEY (school_id, academic_year_id) REFERENCES academic_years(school_id, id);
alter table public.class_subjects add constraint class_subjects_school_id_class_id_fkey FOREIGN KEY (school_id, class_id) REFERENCES classes(school_id, id);
alter table public.class_subjects add constraint class_subjects_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.class_subjects add constraint class_subjects_school_id_stream_id_fkey FOREIGN KEY (school_id, stream_id) REFERENCES class_streams(school_id, id);
alter table public.class_subjects add constraint class_subjects_school_id_subject_id_fkey FOREIGN KEY (school_id, subject_id) REFERENCES subjects(school_id, id);
alter table public.classes add constraint classes_school_id_academic_year_id_fkey FOREIGN KEY (school_id, academic_year_id) REFERENCES academic_years(school_id, id);
alter table public.classes add constraint classes_school_id_campus_id_fkey FOREIGN KEY (school_id, campus_id) REFERENCES school_campuses(school_id, id);
alter table public.classes add constraint classes_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.classes add constraint classes_school_id_grade_level_id_fkey FOREIGN KEY (school_id, grade_level_id) REFERENCES grade_levels(school_id, id);
alter table public.clubs add constraint clubs_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.communication_provider_logs add constraint communication_provider_logs_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.consent_records add constraint consent_records_recorded_by_fkey FOREIGN KEY (recorded_by) REFERENCES auth.users(id);
alter table public.consent_records add constraint consent_records_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.credit_notes add constraint credit_notes_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.credit_notes add constraint credit_notes_school_id_invoice_id_fkey FOREIGN KEY (school_id, invoice_id) REFERENCES invoices(school_id, id);
alter table public.currency_conversion_snapshots add constraint currency_conversion_snapshots_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.currency_conversion_snapshots add constraint currency_conversion_snapshots_source_currency_fkey FOREIGN KEY (source_currency) REFERENCES currency_definitions(currency_code);
alter table public.currency_conversion_snapshots add constraint currency_conversion_snapshots_target_currency_fkey FOREIGN KEY (target_currency) REFERENCES currency_definitions(currency_code);
alter table public.data_deletion_requests add constraint data_deletion_requests_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.data_export_requests add constraint data_export_requests_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.document_access_logs add constraint document_access_logs_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.document_categories add constraint document_categories_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.document_permissions add constraint document_permissions_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.document_records add constraint document_records_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.document_versions add constraint document_versions_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.enrolment_history add constraint enrolment_history_actor_user_id_fkey FOREIGN KEY (actor_user_id) REFERENCES auth.users(id);
alter table public.enrolment_history add constraint enrolment_history_school_id_enrolment_id_fkey FOREIGN KEY (school_id, enrolment_id) REFERENCES student_enrolments(school_id, id);
alter table public.enrolment_history add constraint enrolment_history_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.exchange_rates add constraint exchange_rates_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES auth.users(id);
alter table public.exchange_rates add constraint exchange_rates_base_currency_fkey FOREIGN KEY (base_currency) REFERENCES currency_definitions(currency_code);
alter table public.exchange_rates add constraint exchange_rates_quote_currency_fkey FOREIGN KEY (quote_currency) REFERENCES currency_definitions(currency_code);
alter table public.expense_categories add constraint expense_categories_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.expenses add constraint expenses_school_id_category_id_fkey FOREIGN KEY (school_id, category_id) REFERENCES expense_categories(school_id, id);
alter table public.expenses add constraint expenses_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.expenses add constraint expenses_school_id_supplier_id_fkey FOREIGN KEY (school_id, supplier_id) REFERENCES suppliers(school_id, id);
alter table public.fee_assignments add constraint fee_assignments_school_id_enrolment_id_fkey FOREIGN KEY (school_id, enrolment_id) REFERENCES student_enrolments(school_id, id);
alter table public.fee_assignments add constraint fee_assignments_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.fee_assignments add constraint fee_assignments_school_id_structure_id_fkey FOREIGN KEY (school_id, structure_id) REFERENCES fee_structures(school_id, id);
alter table public.fee_categories add constraint fee_categories_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.fee_structure_items add constraint fee_structure_items_school_id_category_id_fkey FOREIGN KEY (school_id, category_id) REFERENCES fee_categories(school_id, id);
alter table public.fee_structure_items add constraint fee_structure_items_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.fee_structure_items add constraint fee_structure_items_school_id_structure_id_fkey FOREIGN KEY (school_id, structure_id) REFERENCES fee_structures(school_id, id);
alter table public.fee_structure_items add constraint fee_structure_items_school_id_term_id_fkey FOREIGN KEY (school_id, term_id) REFERENCES academic_terms(school_id, id);
alter table public.fee_structures add constraint fee_structures_school_id_academic_year_id_fkey FOREIGN KEY (school_id, academic_year_id) REFERENCES academic_years(school_id, id);
alter table public.fee_structures add constraint fee_structures_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.fee_structures add constraint fee_structures_school_id_grade_level_id_fkey FOREIGN KEY (school_id, grade_level_id) REFERENCES grade_levels(school_id, id);
alter table public.file_metadata add constraint file_metadata_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.file_metadata add constraint file_metadata_uploaded_by_fkey FOREIGN KEY (uploaded_by) REFERENCES auth.users(id);
alter table public.financial_approvals add constraint financial_approvals_approver_id_fkey FOREIGN KEY (approver_id) REFERENCES auth.users(id);
alter table public.financial_approvals add constraint financial_approvals_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.grade_levels add constraint grade_levels_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.grading_scale_items add constraint grading_scale_items_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.grading_scale_items add constraint grading_scale_items_school_id_scheme_version_id_fkey FOREIGN KEY (school_id, scheme_version_id) REFERENCES grading_scheme_versions(school_id, id);
alter table public.grading_scheme_versions add constraint grading_scheme_versions_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES auth.users(id);
alter table public.grading_scheme_versions add constraint grading_scheme_versions_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.grading_scheme_versions add constraint grading_scheme_versions_school_id_scheme_id_fkey FOREIGN KEY (school_id, scheme_id) REFERENCES grading_schemes(school_id, id);
alter table public.grading_schemes add constraint grading_schemes_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.guardian_access_restrictions add constraint guardian_access_restrictions_document_file_id_fkey FOREIGN KEY (document_file_id) REFERENCES file_metadata(id);
alter table public.guardian_access_restrictions add constraint guardian_access_restrictions_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.guardian_access_restrictions add constraint guardian_access_restrictions_school_id_guardian_id_fkey FOREIGN KEY (school_id, guardian_id) REFERENCES guardians(school_id, id);
alter table public.guardian_access_restrictions add constraint guardian_access_restrictions_school_id_link_id_fkey FOREIGN KEY (school_id, link_id) REFERENCES guardian_student_links(school_id, id);
alter table public.guardian_access_restrictions add constraint guardian_access_restrictions_school_id_student_id_fkey FOREIGN KEY (school_id, student_id) REFERENCES students(school_id, id);
alter table public.guardian_access_restrictions add constraint guardian_access_restrictions_verified_by_fkey FOREIGN KEY (verified_by) REFERENCES auth.users(id);
alter table public.guardian_student_links add constraint guardian_student_links_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.guardian_student_links add constraint guardian_student_links_school_id_guardian_id_fkey FOREIGN KEY (school_id, guardian_id) REFERENCES guardians(school_id, id);
alter table public.guardian_student_links add constraint guardian_student_links_school_id_student_id_fkey FOREIGN KEY (school_id, student_id) REFERENCES students(school_id, id);
alter table public.guardian_student_links add constraint guardian_student_links_verified_by_fkey FOREIGN KEY (verified_by) REFERENCES auth.users(id);
alter table public.guardians add constraint guardians_profile_id_fkey FOREIGN KEY (profile_id) REFERENCES user_profiles(id);
alter table public.guardians add constraint guardians_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.health_visits add constraint health_visits_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.invoice_adjustments add constraint invoice_adjustments_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES auth.users(id);
alter table public.invoice_adjustments add constraint invoice_adjustments_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.invoice_adjustments add constraint invoice_adjustments_school_id_invoice_id_fkey FOREIGN KEY (school_id, invoice_id) REFERENCES invoices(school_id, id);
alter table public.invoice_items add constraint invoice_items_school_id_category_id_fkey FOREIGN KEY (school_id, category_id) REFERENCES fee_categories(school_id, id);
alter table public.invoice_items add constraint invoice_items_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.invoice_items add constraint invoice_items_school_id_invoice_id_fkey FOREIGN KEY (school_id, invoice_id) REFERENCES invoices(school_id, id);
alter table public.invoices add constraint invoices_school_id_enrolment_id_fkey FOREIGN KEY (school_id, enrolment_id) REFERENCES student_enrolments(school_id, id);
alter table public.invoices add constraint invoices_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.job_failures add constraint job_failures_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.journal_entries add constraint journal_entries_posted_by_fkey FOREIGN KEY (posted_by) REFERENCES auth.users(id);
alter table public.journal_entries add constraint journal_entries_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.journal_entries add constraint journal_entries_school_id_period_id_fkey FOREIGN KEY (school_id, period_id) REFERENCES accounting_periods(school_id, id);
alter table public.journal_lines add constraint journal_lines_school_id_account_id_fkey FOREIGN KEY (school_id, account_id) REFERENCES chart_of_accounts(school_id, id);
alter table public.journal_lines add constraint journal_lines_school_id_entry_id_fkey FOREIGN KEY (school_id, entry_id) REFERENCES journal_entries(school_id, id);
alter table public.journal_lines add constraint journal_lines_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.library_book_copies add constraint library_book_copies_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.library_books add constraint library_books_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.library_categories add constraint library_categories_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.library_fines add constraint library_fines_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.library_loans add constraint library_loans_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.library_reservations add constraint library_reservations_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.mark_moderation add constraint mark_moderation_moderator_user_id_fkey FOREIGN KEY (moderator_user_id) REFERENCES auth.users(id);
alter table public.mark_moderation add constraint mark_moderation_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.mark_moderation add constraint mark_moderation_school_id_mark_id_fkey FOREIGN KEY (school_id, mark_id) REFERENCES student_marks(school_id, id);
alter table public.meal_attendance add constraint meal_attendance_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.meal_orders add constraint meal_orders_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.meal_plans add constraint meal_plans_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.medication_administration_events add constraint medication_administration_events_administered_by_fkey FOREIGN KEY (administered_by) REFERENCES auth.users(id);
alter table public.medication_administration_events add constraint medication_administration_events_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.medication_records add constraint medication_records_authorization_file_id_fkey FOREIGN KEY (authorization_file_id) REFERENCES file_metadata(id);
alter table public.medication_records add constraint medication_records_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.membership_roles add constraint membership_roles_granted_by_fkey FOREIGN KEY (granted_by) REFERENCES auth.users(id);
alter table public.membership_roles add constraint membership_roles_role_id_fkey FOREIGN KEY (role_id) REFERENCES roles(id);
alter table public.membership_roles add constraint membership_roles_school_id_campus_id_fkey FOREIGN KEY (school_id, campus_id) REFERENCES school_campuses(school_id, id);
alter table public.membership_roles add constraint membership_roles_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.membership_roles add constraint membership_roles_school_id_membership_id_fkey FOREIGN KEY (school_id, membership_id) REFERENCES school_memberships(school_id, id);
alter table public.message_attachments add constraint message_attachments_file_id_fkey FOREIGN KEY (file_id) REFERENCES file_metadata(id);
alter table public.message_attachments add constraint message_attachments_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.message_attachments add constraint message_attachments_school_id_message_id_fkey FOREIGN KEY (school_id, message_id) REFERENCES messages(school_id, id);
alter table public.message_moderation_actions add constraint message_moderation_actions_moderator_id_fkey FOREIGN KEY (moderator_id) REFERENCES auth.users(id);
alter table public.message_moderation_actions add constraint message_moderation_actions_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.message_moderation_actions add constraint message_moderation_actions_school_id_message_id_fkey FOREIGN KEY (school_id, message_id) REFERENCES messages(school_id, id);
alter table public.message_read_receipts add constraint message_read_receipts_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.message_read_receipts add constraint message_read_receipts_school_id_message_id_fkey FOREIGN KEY (school_id, message_id) REFERENCES messages(school_id, id);
alter table public.message_read_receipts add constraint message_read_receipts_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id);
alter table public.message_recipients add constraint message_recipients_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.message_recipients add constraint message_recipients_school_id_message_id_fkey FOREIGN KEY (school_id, message_id) REFERENCES messages(school_id, id);
alter table public.message_recipients add constraint message_recipients_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id);
alter table public.message_threads add constraint message_threads_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id);
alter table public.message_threads add constraint message_threads_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.messages add constraint messages_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.messages add constraint messages_school_id_thread_id_fkey FOREIGN KEY (school_id, thread_id) REFERENCES message_threads(school_id, id);
alter table public.messages add constraint messages_sender_id_fkey FOREIGN KEY (sender_id) REFERENCES auth.users(id);
alter table public.notification_deliveries add constraint notification_deliveries_notification_id_fkey FOREIGN KEY (notification_id) REFERENCES portal_notifications(id);
alter table public.notification_deliveries add constraint notification_deliveries_recipient_user_id_fkey FOREIGN KEY (recipient_user_id) REFERENCES auth.users(id);
alter table public.notification_deliveries add constraint notification_deliveries_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.notification_preferences add constraint notification_preferences_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.notification_preferences add constraint notification_preferences_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id);
alter table public.notification_templates add constraint notification_templates_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.payment_allocations add constraint payment_allocations_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.payment_allocations add constraint payment_allocations_school_id_invoice_id_fkey FOREIGN KEY (school_id, invoice_id) REFERENCES invoices(school_id, id);
alter table public.payment_allocations add constraint payment_allocations_school_id_payment_id_fkey FOREIGN KEY (school_id, payment_id) REFERENCES payments(school_id, id);
alter table public.payment_methods add constraint payment_methods_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.payments add constraint payments_school_id_enrolment_id_fkey FOREIGN KEY (school_id, enrolment_id) REFERENCES student_enrolments(school_id, id);
alter table public.payments add constraint payments_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.payments add constraint payments_school_id_guardian_id_fkey FOREIGN KEY (school_id, guardian_id) REFERENCES guardians(school_id, id);
alter table public.payments add constraint payments_verified_by_fkey FOREIGN KEY (verified_by) REFERENCES auth.users(id);
alter table public.platform_access_grants add constraint platform_access_grants_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES auth.users(id);
alter table public.platform_access_grants add constraint platform_access_grants_operator_user_id_fkey FOREIGN KEY (operator_user_id) REFERENCES auth.users(id);
alter table public.platform_access_grants add constraint platform_access_grants_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.platform_roles add constraint platform_roles_granted_by_fkey FOREIGN KEY (granted_by) REFERENCES auth.users(id);
alter table public.platform_roles add constraint platform_roles_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id);
alter table public.platform_settings add constraint platform_settings_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES auth.users(id);
alter table public.portal_access_logs add constraint portal_access_logs_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.portal_access_logs add constraint portal_access_logs_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id);
alter table public.portal_device_tokens add constraint portal_device_tokens_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.portal_device_tokens add constraint portal_device_tokens_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id);
alter table public.portal_notifications add constraint portal_notifications_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.portal_notifications add constraint portal_notifications_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id);
alter table public.portal_preferences add constraint portal_preferences_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.portal_preferences add constraint portal_preferences_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id);
alter table public.promotion_redemptions add constraint promotion_redemptions_promotion_id_fkey FOREIGN KEY (promotion_id) REFERENCES promotions(id);
alter table public.promotion_redemptions add constraint promotion_redemptions_redeemed_by_fkey FOREIGN KEY (redeemed_by) REFERENCES auth.users(id);
alter table public.promotion_redemptions add constraint promotion_redemptions_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.promotion_rules add constraint promotion_rules_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES auth.users(id);
alter table public.promotion_rules add constraint promotion_rules_school_id_academic_year_id_fkey FOREIGN KEY (school_id, academic_year_id) REFERENCES academic_years(school_id, id);
alter table public.promotion_rules add constraint promotion_rules_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.promotion_rules add constraint promotion_rules_school_id_from_grade_id_fkey FOREIGN KEY (school_id, from_grade_id) REFERENCES grade_levels(school_id, id);
alter table public.promotion_rules add constraint promotion_rules_school_id_to_grade_id_fkey FOREIGN KEY (school_id, to_grade_id) REFERENCES grade_levels(school_id, id);
alter table public.purchase_requests add constraint purchase_requests_requester_id_fkey FOREIGN KEY (requester_id) REFERENCES auth.users(id);
alter table public.purchase_requests add constraint purchase_requests_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.purchase_requests add constraint purchase_requests_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES suppliers(id);
alter table public.receipts add constraint receipts_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.receipts add constraint receipts_school_id_payment_id_fkey FOREIGN KEY (school_id, payment_id) REFERENCES payments(school_id, id);
alter table public.reconciliation_matches add constraint reconciliation_matches_matched_by_fkey FOREIGN KEY (matched_by) REFERENCES auth.users(id);
alter table public.reconciliation_matches add constraint reconciliation_matches_payment_id_fkey FOREIGN KEY (payment_id) REFERENCES payments(id);
alter table public.reconciliation_matches add constraint reconciliation_matches_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.reconciliation_matches add constraint reconciliation_matches_statement_entry_id_fkey FOREIGN KEY (statement_entry_id) REFERENCES bank_statement_entries(id);
alter table public.recovery_events add constraint recovery_events_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.refund_approvals add constraint refund_approvals_approver_id_fkey FOREIGN KEY (approver_id) REFERENCES auth.users(id);
alter table public.refund_approvals add constraint refund_approvals_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.refund_approvals add constraint refund_approvals_school_id_refund_id_fkey FOREIGN KEY (school_id, refund_id) REFERENCES refunds(school_id, id);
alter table public.refunds add constraint refunds_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES auth.users(id);
alter table public.refunds add constraint refunds_requested_by_fkey FOREIGN KEY (requested_by) REFERENCES auth.users(id);
alter table public.refunds add constraint refunds_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.refunds add constraint refunds_school_id_payment_id_fkey FOREIGN KEY (school_id, payment_id) REFERENCES payments(school_id, id);
alter table public.report_card_items add constraint report_card_items_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.report_card_items add constraint report_card_items_school_id_report_card_id_fkey FOREIGN KEY (school_id, report_card_id) REFERENCES report_cards(school_id, id);
alter table public.report_card_items add constraint report_card_items_school_id_subject_id_fkey FOREIGN KEY (school_id, subject_id) REFERENCES subjects(school_id, id);
alter table public.report_card_templates add constraint report_card_templates_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.report_cards add constraint report_cards_file_id_fkey FOREIGN KEY (file_id) REFERENCES file_metadata(id);
alter table public.report_cards add constraint report_cards_school_id_academic_year_id_fkey FOREIGN KEY (school_id, academic_year_id) REFERENCES academic_years(school_id, id);
alter table public.report_cards add constraint report_cards_school_id_enrolment_id_fkey FOREIGN KEY (school_id, enrolment_id) REFERENCES student_enrolments(school_id, id);
alter table public.report_cards add constraint report_cards_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.report_cards add constraint report_cards_school_id_template_id_fkey FOREIGN KEY (school_id, template_id) REFERENCES report_card_templates(school_id, id);
alter table public.report_cards add constraint report_cards_school_id_term_id_fkey FOREIGN KEY (school_id, term_id) REFERENCES academic_terms(school_id, id);
alter table public.restricted_record_access_logs add constraint restricted_record_access_logs_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES auth.users(id);
alter table public.restricted_record_access_logs add constraint restricted_record_access_logs_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.retention_rules add constraint retention_rules_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.role_permissions add constraint role_permissions_permission_id_fkey FOREIGN KEY (permission_id) REFERENCES permissions(id) ON DELETE CASCADE;
alter table public.role_permissions add constraint role_permissions_role_id_fkey FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE CASCADE;
alter table public.roles add constraint roles_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.safeguarding_action_plans add constraint safeguarding_action_plans_owner_id_fkey FOREIGN KEY (owner_id) REFERENCES auth.users(id);
alter table public.safeguarding_action_plans add constraint safeguarding_action_plans_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.safeguarding_incidents add constraint safeguarding_incidents_reported_by_fkey FOREIGN KEY (reported_by) REFERENCES auth.users(id);
alter table public.safeguarding_incidents add constraint safeguarding_incidents_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.safeguarding_referrals add constraint safeguarding_referrals_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.school_campuses add constraint school_campuses_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.school_group_memberships add constraint school_group_memberships_group_id_fkey FOREIGN KEY (group_id) REFERENCES school_groups(id);
alter table public.school_group_memberships add constraint school_group_memberships_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.school_memberships add constraint school_memberships_invited_by_fkey FOREIGN KEY (invited_by) REFERENCES auth.users(id);
alter table public.school_memberships add constraint school_memberships_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.school_memberships add constraint school_memberships_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id);
alter table public.school_rooms add constraint school_rooms_school_id_campus_id_fkey FOREIGN KEY (school_id, campus_id) REFERENCES school_campuses(school_id, id);
alter table public.school_rooms add constraint school_rooms_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.school_subscriptions add constraint school_subscriptions_plan_id_fkey FOREIGN KEY (plan_id) REFERENCES subscription_plans(id);
alter table public.school_subscriptions add constraint school_subscriptions_school_id_customer_id_fkey FOREIGN KEY (school_id, customer_id) REFERENCES billing_customers(school_id, id);
alter table public.school_subscriptions add constraint school_subscriptions_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.school_websites add constraint school_websites_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.security_events add constraint security_events_actor_user_id_fkey FOREIGN KEY (actor_user_id) REFERENCES auth.users(id);
alter table public.security_events add constraint security_events_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.security_events add constraint security_events_target_user_id_fkey FOREIGN KEY (target_user_id) REFERENCES auth.users(id);
alter table public.service_incidents add constraint service_incidents_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.staff add constraint staff_profile_id_fkey FOREIGN KEY (profile_id) REFERENCES user_profiles(id);
alter table public.staff add constraint staff_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.staff_department_memberships add constraint staff_department_memberships_school_id_department_id_fkey FOREIGN KEY (school_id, department_id) REFERENCES staff_departments(school_id, id);
alter table public.staff_department_memberships add constraint staff_department_memberships_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.staff_department_memberships add constraint staff_department_memberships_school_id_staff_id_fkey FOREIGN KEY (school_id, staff_id) REFERENCES staff(school_id, id);
alter table public.staff_departments add constraint staff_departments_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.staff_departments add constraint staff_departments_school_id_head_staff_id_fkey FOREIGN KEY (school_id, head_staff_id) REFERENCES staff(school_id, id);
alter table public.staff_documents add constraint staff_documents_file_id_fkey FOREIGN KEY (file_id) REFERENCES file_metadata(id);
alter table public.staff_documents add constraint staff_documents_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.staff_documents add constraint staff_documents_school_id_staff_id_fkey FOREIGN KEY (school_id, staff_id) REFERENCES staff(school_id, id);
alter table public.staff_employment add constraint staff_employment_school_id_department_id_fkey FOREIGN KEY (school_id, department_id) REFERENCES staff_departments(school_id, id);
alter table public.staff_employment add constraint staff_employment_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.staff_employment add constraint staff_employment_school_id_staff_id_fkey FOREIGN KEY (school_id, staff_id) REFERENCES staff(school_id, id);
alter table public.staff_employment add constraint staff_employment_school_id_supervisor_staff_id_fkey FOREIGN KEY (school_id, supervisor_staff_id) REFERENCES staff(school_id, id);
alter table public.staff_qualifications add constraint staff_qualifications_file_id_fkey FOREIGN KEY (file_id) REFERENCES file_metadata(id);
alter table public.staff_qualifications add constraint staff_qualifications_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.staff_qualifications add constraint staff_qualifications_school_id_staff_id_fkey FOREIGN KEY (school_id, staff_id) REFERENCES staff(school_id, id);
alter table public.student_allergies add constraint student_allergies_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.student_class_assignments add constraint student_class_assignments_school_id_class_id_fkey FOREIGN KEY (school_id, class_id) REFERENCES classes(school_id, id);
alter table public.student_class_assignments add constraint student_class_assignments_school_id_enrolment_id_fkey FOREIGN KEY (school_id, enrolment_id) REFERENCES student_enrolments(school_id, id);
alter table public.student_class_assignments add constraint student_class_assignments_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.student_class_assignments add constraint student_class_assignments_school_id_stream_id_fkey FOREIGN KEY (school_id, stream_id) REFERENCES class_streams(school_id, id);
alter table public.student_emergency_contacts add constraint student_emergency_contacts_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.student_emergency_contacts add constraint student_emergency_contacts_school_id_student_id_fkey FOREIGN KEY (school_id, student_id) REFERENCES students(school_id, id);
alter table public.student_enrolments add constraint student_enrolments_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.student_enrolments add constraint student_enrolments_school_id_student_id_fkey FOREIGN KEY (school_id, student_id) REFERENCES students(school_id, id);
alter table public.student_health_conditions add constraint student_health_conditions_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.student_health_profiles add constraint student_health_profiles_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.student_marks add constraint student_marks_recorded_by_fkey FOREIGN KEY (recorded_by) REFERENCES auth.users(id);
alter table public.student_marks add constraint student_marks_school_id_assessment_id_fkey FOREIGN KEY (school_id, assessment_id) REFERENCES assessments(school_id, id);
alter table public.student_marks add constraint student_marks_school_id_component_id_fkey FOREIGN KEY (school_id, component_id) REFERENCES assessment_components(school_id, id);
alter table public.student_marks add constraint student_marks_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.student_marks add constraint student_marks_school_id_student_id_fkey FOREIGN KEY (school_id, student_id) REFERENCES students(school_id, id);
alter table public.student_results add constraint student_results_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES auth.users(id);
alter table public.student_results add constraint student_results_school_id_assessment_id_fkey FOREIGN KEY (school_id, assessment_id) REFERENCES assessments(school_id, id);
alter table public.student_results add constraint student_results_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.student_results add constraint student_results_school_id_student_id_fkey FOREIGN KEY (school_id, student_id) REFERENCES students(school_id, id);
alter table public.student_transport_assignments add constraint student_transport_assignments_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.students add constraint students_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.subjects add constraint subjects_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.subscription_events add constraint subscription_events_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.subscription_events add constraint subscription_events_subscription_id_fkey FOREIGN KEY (subscription_id) REFERENCES school_subscriptions(id);
alter table public.subscription_features add constraint subscription_features_plan_id_fkey FOREIGN KEY (plan_id) REFERENCES subscription_plans(id);
alter table public.subscription_invoices add constraint subscription_invoices_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.subscription_invoices add constraint subscription_invoices_school_id_subscription_id_fkey FOREIGN KEY (school_id, subscription_id) REFERENCES school_subscriptions(school_id, id);
alter table public.subscription_items add constraint subscription_items_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.subscription_items add constraint subscription_items_school_id_subscription_id_fkey FOREIGN KEY (school_id, subscription_id) REFERENCES school_subscriptions(school_id, id);
alter table public.subscription_payments add constraint subscription_payments_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.subscription_payments add constraint subscription_payments_school_id_invoice_id_fkey FOREIGN KEY (school_id, invoice_id) REFERENCES subscription_invoices(school_id, id);
alter table public.suppliers add constraint suppliers_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.support_ticket_assignments add constraint support_ticket_assignments_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.support_ticket_history add constraint support_ticket_history_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.support_ticket_messages add constraint support_ticket_messages_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.support_tickets add constraint support_tickets_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.system_jobs add constraint system_jobs_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.teacher_assignments add constraint teacher_assignments_school_id_class_subject_id_fkey FOREIGN KEY (school_id, class_subject_id) REFERENCES class_subjects(school_id, id);
alter table public.teacher_assignments add constraint teacher_assignments_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.teacher_assignments add constraint teacher_assignments_school_id_staff_id_fkey FOREIGN KEY (school_id, staff_id) REFERENCES staff(school_id, id);
alter table public.timetable_entries add constraint timetable_entries_school_id_class_id_fkey FOREIGN KEY (school_id, class_id) REFERENCES classes(school_id, id);
alter table public.timetable_entries add constraint timetable_entries_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.timetable_entries add constraint timetable_entries_school_id_period_id_fkey FOREIGN KEY (school_id, period_id) REFERENCES timetable_periods(school_id, id);
alter table public.timetable_entries add constraint timetable_entries_school_id_room_id_fkey FOREIGN KEY (school_id, room_id) REFERENCES school_rooms(school_id, id);
alter table public.timetable_entries add constraint timetable_entries_school_id_subject_id_fkey FOREIGN KEY (school_id, subject_id) REFERENCES subjects(school_id, id);
alter table public.timetable_entries add constraint timetable_entries_school_id_teacher_id_fkey FOREIGN KEY (school_id, teacher_id) REFERENCES staff(school_id, id);
alter table public.timetable_entries add constraint timetable_entries_school_id_timetable_id_fkey FOREIGN KEY (school_id, timetable_id) REFERENCES timetables(school_id, id);
alter table public.timetable_exceptions add constraint timetable_exceptions_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES auth.users(id);
alter table public.timetable_exceptions add constraint timetable_exceptions_entry_id_fkey FOREIGN KEY (entry_id) REFERENCES timetable_entries(id);
alter table public.timetable_exceptions add constraint timetable_exceptions_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.timetable_periods add constraint timetable_periods_school_id_calendar_id_fkey FOREIGN KEY (school_id, calendar_id) REFERENCES academic_calendars(school_id, id);
alter table public.timetable_periods add constraint timetable_periods_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.timetables add constraint timetables_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES auth.users(id);
alter table public.timetables add constraint timetables_school_id_academic_year_id_fkey FOREIGN KEY (school_id, academic_year_id) REFERENCES academic_years(school_id, id);
alter table public.timetables add constraint timetables_school_id_campus_id_fkey FOREIGN KEY (school_id, campus_id) REFERENCES school_campuses(school_id, id);
alter table public.timetables add constraint timetables_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.transport_incidents add constraint transport_incidents_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.transport_route_stops add constraint transport_route_stops_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.transport_routes add constraint transport_routes_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.transport_vehicles add constraint transport_vehicles_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.trip_attendance add constraint trip_attendance_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.trip_permissions add constraint trip_permissions_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.trips add constraint trips_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.unallocated_credits add constraint unallocated_credits_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.unallocated_credits add constraint unallocated_credits_school_id_payment_id_fkey FOREIGN KEY (school_id, payment_id) REFERENCES payments(school_id, id);
alter table public.usage_records add constraint usage_records_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.user_profiles add constraint user_profiles_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE;
alter table public.webhook_events add constraint webhook_events_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.website_articles add constraint website_articles_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.website_articles add constraint website_articles_school_id_website_id_fkey FOREIGN KEY (school_id, website_id) REFERENCES school_websites(school_id, id);
alter table public.website_components add constraint website_components_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.website_domains add constraint website_domains_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.website_domains add constraint website_domains_school_id_website_id_fkey FOREIGN KEY (school_id, website_id) REFERENCES school_websites(school_id, id);
alter table public.website_events add constraint website_events_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.website_events add constraint website_events_school_id_website_id_fkey FOREIGN KEY (school_id, website_id) REFERENCES school_websites(school_id, id);
alter table public.website_form_submissions add constraint website_form_submissions_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.website_form_submissions add constraint website_form_submissions_school_id_form_id_fkey FOREIGN KEY (school_id, form_id) REFERENCES website_forms(school_id, id);
alter table public.website_forms add constraint website_forms_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.website_forms add constraint website_forms_school_id_website_id_fkey FOREIGN KEY (school_id, website_id) REFERENCES school_websites(school_id, id);
alter table public.website_media add constraint website_media_file_id_fkey FOREIGN KEY (file_id) REFERENCES file_metadata(id);
alter table public.website_media add constraint website_media_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.website_navigation add constraint website_navigation_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.website_navigation add constraint website_navigation_school_id_website_id_fkey FOREIGN KEY (school_id, website_id) REFERENCES school_websites(school_id, id);
alter table public.website_page_versions add constraint website_page_versions_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id);
alter table public.website_page_versions add constraint website_page_versions_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.website_page_versions add constraint website_page_versions_school_id_page_id_fkey FOREIGN KEY (school_id, page_id) REFERENCES website_pages(school_id, id);
alter table public.website_pages add constraint website_pages_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.website_pages add constraint website_pages_school_id_website_id_fkey FOREIGN KEY (school_id, website_id) REFERENCES school_websites(school_id, id);
alter table public.website_publications add constraint website_publications_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES auth.users(id);
alter table public.website_publications add constraint website_publications_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.website_publications add constraint website_publications_school_id_page_id_fkey FOREIGN KEY (school_id, page_id) REFERENCES website_pages(school_id, id);
alter table public.website_publications add constraint website_publications_school_id_version_id_fkey FOREIGN KEY (school_id, version_id) REFERENCES website_page_versions(school_id, id);
alter table public.website_publications add constraint website_publications_school_id_website_id_fkey FOREIGN KEY (school_id, website_id) REFERENCES school_websites(school_id, id);
alter table public.website_reusable_blocks add constraint website_reusable_blocks_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.website_sections add constraint website_sections_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.website_sections add constraint website_sections_school_id_page_id_fkey FOREIGN KEY (school_id, page_id) REFERENCES website_pages(school_id, id);
alter table public.website_seo_settings add constraint website_seo_settings_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.website_seo_settings add constraint website_seo_settings_school_id_website_id_fkey FOREIGN KEY (school_id, website_id) REFERENCES school_websites(school_id, id);
alter table public.website_starter_templates add constraint website_starter_templates_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.website_themes add constraint website_themes_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.website_translations add constraint website_translations_school_id_fkey FOREIGN KEY (school_id) REFERENCES schools(id);
alter table public.website_translations add constraint website_translations_school_id_website_id_fkey FOREIGN KEY (school_id, website_id) REFERENCES school_websites(school_id, id);

-- 3. Private tenant-membership helper required by the original RLS policies.
CREATE OR REPLACE FUNCTION private.is_school_member(p_school_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
 select exists (
   select 1 from public.school_memberships sm
   where sm.school_id = p_school_id
     and sm.user_id = (select auth.uid())
     and sm.status = 'active'
 );
$function$;
REVOKE ALL ON FUNCTION private.is_school_member(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION private.is_school_member(uuid) TO authenticated;

-- 4. Explicit table grants. The Phase 2 migration below narrows staff_employment SELECT.
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO anon, authenticated, service_role;

-- 5. Baseline indexes and RLS policies (171 pre-Phase-2 policies).
-- Catalog-reconstructed indexes, RLS and policies.
CREATE INDEX xidx_academic_calendars_school_id_campus_id_d081726454e ON public.academic_calendars USING btree (school_id, campus_id);
CREATE INDEX xidx_academic_calendars_school_id_25dfd27edea564ac1918a ON public.academic_calendars USING btree (school_id);
CREATE INDEX xidx_academic_calendars_school_id_programme_id_3027a5cc ON public.academic_calendars USING btree (school_id, programme_id);
CREATE INDEX xidx_academic_programmes_school_id_ec13c1dd6641384141c2 ON public.academic_programmes USING btree (school_id);
CREATE INDEX xidx_academic_terms_school_id_academic_year_id_66a01459 ON public.academic_terms USING btree (school_id, academic_year_id);
CREATE INDEX xidx_academic_terms_school_id_dac291e0703bc76855a7627f6 ON public.academic_terms USING btree (school_id);
CREATE UNIQUE INDEX academic_year_current_uq ON public.academic_years USING btree (school_id, calendar_id) WHERE (status = 'open'::text);
CREATE INDEX xidx_academic_years_school_id_calendar_id_4742116b2bd1b ON public.academic_years USING btree (school_id, calendar_id);
CREATE INDEX xidx_academic_years_school_id_661d33dbc6b99536dbd1ab50b ON public.academic_years USING btree (school_id);
CREATE INDEX xidx_accounting_periods_school_id_7aab1a3ddc83eb6301f7d ON public.accounting_periods USING btree (school_id);
CREATE INDEX xidx_activities_school_id_6e87da16410ddf2bb9a75a7309abc ON public.activities USING btree (school_id);
CREATE INDEX xidx_activity_memberships_school_id_78711af7eafcf0236dd ON public.activity_memberships USING btree (school_id);
CREATE INDEX xidx_admission_applicants_school_id_application_id_b524 ON public.admission_applicants USING btree (school_id, application_id);
CREATE INDEX xidx_admission_applicants_school_id_c76b767e6e850f16069 ON public.admission_applicants USING btree (school_id);
CREATE INDEX xidx_admission_applications_school_id_campaign_id_b189a ON public.admission_applications USING btree (school_id, campaign_id);
CREATE INDEX xidx_admission_applications_school_id_acb8e8c6820883e1e ON public.admission_applications USING btree (school_id);
CREATE INDEX xidx_admission_campaigns_school_id_1d9792b6c0507bcab8ec ON public.admission_campaigns USING btree (school_id);
CREATE INDEX xidx_admission_documents_file_id_ecf8d8f1260fddaab9b94e ON public.admission_documents USING btree (file_id);
CREATE INDEX xidx_admission_documents_school_id_application_id_f920c ON public.admission_documents USING btree (school_id, application_id);
CREATE INDEX xidx_admission_documents_school_id_5d57f89061bd1b7401ae ON public.admission_documents USING btree (school_id);
CREATE INDEX xidx_admission_fee_settings_school_id_campaign_id_e378d ON public.admission_fee_settings USING btree (school_id, campaign_id);
CREATE INDEX xidx_admission_fee_settings_school_id_dc1d83effb817c7c0 ON public.admission_fee_settings USING btree (school_id);
CREATE INDEX xidx_admission_fee_snapshots_school_id_application_id_d ON public.admission_fee_snapshots USING btree (school_id, application_id);
CREATE INDEX xidx_admission_fee_snapshots_school_id_7695944c487a0a5f ON public.admission_fee_snapshots USING btree (school_id);
CREATE INDEX xidx_admission_fee_snapshots_school_id_setting_id_2c3eb ON public.admission_fee_snapshots USING btree (school_id, setting_id);
CREATE INDEX xidx_admission_guardians_school_id_application_id_334d6 ON public.admission_guardians USING btree (school_id, application_id);
CREATE INDEX xidx_admission_guardians_school_id_ff0b8d920cd07f9fb20a ON public.admission_guardians USING btree (school_id);
CREATE INDEX xidx_admission_offers_school_id_application_id_64fd6da8 ON public.admission_offers USING btree (school_id, application_id);
CREATE INDEX xidx_admission_offers_school_id_839a60988207b5acf58de47 ON public.admission_offers USING btree (school_id);
CREATE INDEX xidx_admission_payment_refunds_approved_by_00af2e11d6e7 ON public.admission_payment_refunds USING btree (approved_by);
CREATE INDEX xidx_admission_payment_refunds_school_id_333203dae63f4a ON public.admission_payment_refunds USING btree (school_id);
CREATE INDEX xidx_admission_payment_refunds_school_id_payment_id_a1a ON public.admission_payment_refunds USING btree (school_id, payment_id);
CREATE INDEX xidx_admission_payments_school_id_application_id_ab57ab ON public.admission_payments USING btree (school_id, application_id);
CREATE INDEX xidx_admission_payments_school_id_3586300469b54b1b6dd5c ON public.admission_payments USING btree (school_id);
CREATE INDEX xidx_admission_payments_verified_by_d87b8509cc97a9eebdb ON public.admission_payments USING btree (verified_by);
CREATE INDEX xidx_admission_reviews_reviewer_id_d6c9ec426504fc1e80bd ON public.admission_reviews USING btree (reviewer_id);
CREATE INDEX xidx_admission_reviews_school_id_application_id_cb09007 ON public.admission_reviews USING btree (school_id, application_id);
CREATE INDEX xidx_admission_reviews_school_id_1f1b94304c5f3f3e74b94b ON public.admission_reviews USING btree (school_id);
CREATE INDEX xidx_admission_status_history_actor_id_4a28288dadc98c79 ON public.admission_status_history USING btree (actor_id);
CREATE INDEX xidx_admission_status_history_school_id_application_id_ ON public.admission_status_history USING btree (school_id, application_id);
CREATE INDEX xidx_admission_status_history_school_id_435aa5b78f2e6d8 ON public.admission_status_history USING btree (school_id);
CREATE INDEX xidx_admissions_conversion_log_school_id_application_id ON public.admissions_conversion_log USING btree (school_id, application_id);
CREATE INDEX xidx_admissions_conversion_log_school_id_enrolment_id_8 ON public.admissions_conversion_log USING btree (school_id, enrolment_id);
CREATE INDEX xidx_admissions_conversion_log_school_id_ae1528ffab594b ON public.admissions_conversion_log USING btree (school_id);
CREATE INDEX xidx_admissions_conversion_log_school_id_student_id_ba5 ON public.admissions_conversion_log USING btree (school_id, student_id);
CREATE INDEX xidx_announcement_recipients_school_id_announcement_id_ ON public.announcement_recipients USING btree (school_id, announcement_id);
CREATE INDEX xidx_announcement_recipients_school_id_442666b83f25cdf4 ON public.announcement_recipients USING btree (school_id);
CREATE INDEX xidx_announcement_recipients_school_id_guardian_link_id ON public.announcement_recipients USING btree (school_id, guardian_link_id);
CREATE INDEX xidx_announcement_recipients_user_id_fb8a5b441fce745fb0 ON public.announcement_recipients USING btree (user_id);
CREATE INDEX xidx_announcements_created_by_6ec69c77347cbf68cbd8bdd8d ON public.announcements USING btree (created_by);
CREATE INDEX xidx_announcements_school_id_1e94241d009b0b41ab045f0f62 ON public.announcements USING btree (school_id);
CREATE INDEX xidx_assessment_categories_school_id_fb1d45e7114cdbcb32 ON public.assessment_categories USING btree (school_id);
CREATE INDEX xidx_assessment_components_school_id_assessment_id_8b03 ON public.assessment_components USING btree (school_id, assessment_id);
CREATE INDEX xidx_assessment_components_school_id_ad5063158c7ea74ae6 ON public.assessment_components USING btree (school_id);
CREATE INDEX xidx_assessment_periods_school_id_academic_year_id_7772 ON public.assessment_periods USING btree (school_id, academic_year_id);
CREATE INDEX xidx_assessment_periods_school_id_9b73b0e951f6c6e2ef397 ON public.assessment_periods USING btree (school_id);
CREATE INDEX xidx_assessment_periods_school_id_term_id_1f2cacfeae0ec ON public.assessment_periods USING btree (school_id, term_id);
CREATE INDEX xidx_assessments_approved_by_a209eefb76fa98e615f8075343 ON public.assessments USING btree (approved_by);
CREATE INDEX xidx_assessments_created_by_1b0aa9e561cb3e770528e60f649 ON public.assessments USING btree (created_by);
CREATE INDEX xidx_assessments_school_id_assessment_period_id_f23624f ON public.assessments USING btree (school_id, assessment_period_id);
CREATE INDEX xidx_assessments_school_id_category_id_ce0edfe065fb53dd ON public.assessments USING btree (school_id, category_id);
CREATE INDEX xidx_assessments_school_id_class_subject_id_6589d9d9e4a ON public.assessments USING btree (school_id, class_subject_id);
CREATE INDEX xidx_assessments_school_id_4bd8c9c0d3c4f3dc6242b9385f28 ON public.assessments USING btree (school_id);
CREATE INDEX xidx_assessments_school_id_scheme_version_id_8e956578e5 ON public.assessments USING btree (school_id, scheme_version_id);
CREATE INDEX xidx_attendance_corrections_requested_by_fadd03511c2435 ON public.attendance_corrections USING btree (requested_by);
CREATE INDEX xidx_attendance_corrections_reviewed_by_a5c966846b8d6ca ON public.attendance_corrections USING btree (reviewed_by);
CREATE INDEX xidx_attendance_corrections_school_id_attendance_record ON public.attendance_corrections USING btree (school_id, attendance_record_id);
CREATE INDEX xidx_attendance_corrections_school_id_a44ce2064033129d2 ON public.attendance_corrections USING btree (school_id);
CREATE INDEX xidx_attendance_notifications_school_id_attendance_reco ON public.attendance_notifications USING btree (school_id, attendance_record_id);
CREATE INDEX xidx_attendance_notifications_school_id_232307fa5b3a640 ON public.attendance_notifications USING btree (school_id);
CREATE INDEX xidx_attendance_notifications_school_id_guardian_link_i ON public.attendance_notifications USING btree (school_id, guardian_link_id);
CREATE INDEX xidx_attendance_records_recorded_by_e5105cd0e42218267d6 ON public.attendance_records USING btree (recorded_by);
CREATE INDEX xidx_attendance_records_school_id_c486d5c11d2bc15da384c ON public.attendance_records USING btree (school_id);
CREATE INDEX xidx_attendance_records_school_id_session_id_7ee69343ac ON public.attendance_records USING btree (school_id, session_id);
CREATE INDEX xidx_attendance_records_school_id_student_id_af910fbdd0 ON public.attendance_records USING btree (school_id, student_id);
CREATE UNIQUE INDEX attendance_session_key ON public.attendance_sessions USING btree (school_id, class_id, COALESCE(stream_id, '00000000-0000-0000-0000-000000000000'::uuid), session_date, session_type, COALESCE(period_label, ''::text));
CREATE INDEX xidx_attendance_sessions_approved_by_b0d9efa00cea230d21 ON public.attendance_sessions USING btree (approved_by);
CREATE INDEX xidx_attendance_sessions_recorded_by_e576bf7705cc7188f0 ON public.attendance_sessions USING btree (recorded_by);
CREATE INDEX xidx_attendance_sessions_school_id_academic_term_id_5a4 ON public.attendance_sessions USING btree (school_id, academic_term_id);
CREATE INDEX xidx_attendance_sessions_school_id_class_id_09d8887c7d5 ON public.attendance_sessions USING btree (school_id, class_id);
CREATE INDEX xidx_attendance_sessions_school_id_98f086b4f39157695039 ON public.attendance_sessions USING btree (school_id);
CREATE INDEX xidx_attendance_sessions_school_id_stream_id_83349831eb ON public.attendance_sessions USING btree (school_id, stream_id);
CREATE INDEX audit_logs_tenant_time ON public.audit_logs USING btree (school_id, occurred_at DESC);
CREATE INDEX xidx_audit_logs_actor_user_id_cd0a261eead071daa1182237d ON public.audit_logs USING btree (actor_user_id);
CREATE INDEX xidx_audit_logs_school_id_43f1a2c7578b5ac691e0c0503fb1d ON public.audit_logs USING btree (school_id);
CREATE INDEX xidx_backup_inventory_school_id_7a05a1662a3833e62f7ba14 ON public.backup_inventory USING btree (school_id);
CREATE INDEX xidx_bank_accounts_school_id_a5593680b05657a2d123257c83 ON public.bank_accounts USING btree (school_id);
CREATE INDEX xidx_bank_statement_entries_school_id_bank_account_id_0 ON public.bank_statement_entries USING btree (school_id, bank_account_id);
CREATE INDEX xidx_bank_statement_entries_school_id_946ea970cacdf4733 ON public.bank_statement_entries USING btree (school_id);
CREATE INDEX xidx_bank_statement_entries_school_id_import_id_47aa970 ON public.bank_statement_entries USING btree (school_id, import_id);
CREATE INDEX xidx_bank_statement_imports_file_id_88fcb03d4f7f761ab25 ON public.bank_statement_imports USING btree (file_id);
CREATE INDEX xidx_bank_statement_imports_school_id_bank_account_id_0 ON public.bank_statement_imports USING btree (school_id, bank_account_id);
CREATE INDEX xidx_bank_statement_imports_school_id_20b1725d2d1ba8e54 ON public.bank_statement_imports USING btree (school_id);
CREATE INDEX xidx_billing_customers_school_id_370fe1679cd4f045df5ebc ON public.billing_customers USING btree (school_id);
CREATE INDEX xidx_boarding_assignments_school_id_3155f7ea34a61aa446d ON public.boarding_assignments USING btree (school_id);
CREATE INDEX xidx_boarding_houses_school_id_ab5005afe5cd96a224c47876 ON public.boarding_houses USING btree (school_id);
CREATE INDEX xidx_boarding_rooms_school_id_5d9d4317ac3cd08835f66ec28 ON public.boarding_rooms USING btree (school_id);
CREATE INDEX xidx_budget_items_school_id_budget_id_73cdd972961be110d ON public.budget_items USING btree (school_id, budget_id);
CREATE INDEX xidx_budget_items_school_id_53e6f80756c22ae1691b0d2be74 ON public.budget_items USING btree (school_id);
CREATE INDEX xidx_budgets_school_id_account_id_3ca9f82c6f348af117f82 ON public.budgets USING btree (school_id, account_id);
CREATE INDEX xidx_budgets_school_id_a0bf49616f7423cb8dc5b96d47dfa927 ON public.budgets USING btree (school_id);
CREATE INDEX xidx_budgets_school_id_period_id_2b20c7040effc4d0cdc353 ON public.budgets USING btree (school_id, period_id);
CREATE INDEX xidx_calendar_events_school_id_calendar_id_6f0adb4a4551 ON public.calendar_events USING btree (school_id, calendar_id);
CREATE INDEX xidx_calendar_events_school_id_campus_id_b7386bc9bd0a01 ON public.calendar_events USING btree (school_id, campus_id);
CREATE INDEX xidx_calendar_events_school_id_97a8a8be570606e7a518a126 ON public.calendar_events USING btree (school_id);
CREATE INDEX xidx_chart_of_accounts_school_id_e1115ca6d04fb04b43f30b ON public.chart_of_accounts USING btree (school_id);
CREATE INDEX xidx_chart_of_accounts_school_id_parent_account_id_4fbe ON public.chart_of_accounts USING btree (school_id, parent_account_id);
CREATE INDEX xidx_class_streams_school_id_class_id_643e5689666e3bae0 ON public.class_streams USING btree (school_id, class_id);
CREATE INDEX xidx_class_streams_school_id_65f9ef2bd824fcafa3e1bc3cae ON public.class_streams USING btree (school_id);
CREATE INDEX xidx_class_subjects_school_id_academic_year_id_1b0b1407 ON public.class_subjects USING btree (school_id, academic_year_id);
CREATE INDEX xidx_class_subjects_school_id_class_id_b15a8c4d8f932d54 ON public.class_subjects USING btree (school_id, class_id);
CREATE INDEX xidx_class_subjects_school_id_d228025faaf16052a96c1ab2e ON public.class_subjects USING btree (school_id);
CREATE INDEX xidx_class_subjects_school_id_stream_id_7052708277cdd47 ON public.class_subjects USING btree (school_id, stream_id);
CREATE INDEX xidx_class_subjects_school_id_subject_id_2396e62bea6a25 ON public.class_subjects USING btree (school_id, subject_id);
CREATE INDEX xidx_classes_school_id_academic_year_id_91e3a4f44ca0bed ON public.classes USING btree (school_id, academic_year_id);
CREATE INDEX xidx_classes_school_id_campus_id_81cc6e378d6c9889d8920c ON public.classes USING btree (school_id, campus_id);
CREATE INDEX xidx_classes_school_id_0e248e5116e6968bdb0e6be51f8a39af ON public.classes USING btree (school_id);
CREATE INDEX xidx_classes_school_id_grade_level_id_25e5e5d587f6b3467 ON public.classes USING btree (school_id, grade_level_id);
CREATE INDEX xidx_clubs_school_id_b37faad5233ae43ba50335a6bdd25cfe ON public.clubs USING btree (school_id);
CREATE INDEX xidx_communication_provider_logs_school_id_a2c51217cd82 ON public.communication_provider_logs USING btree (school_id);
CREATE INDEX xidx_consent_records_recorded_by_a9e990aff9363d3168493a ON public.consent_records USING btree (recorded_by);
CREATE INDEX xidx_consent_records_school_id_431e49b95443136317807ff1 ON public.consent_records USING btree (school_id);
CREATE INDEX xidx_credit_notes_school_id_3684f157b351e6760f2445be1c9 ON public.credit_notes USING btree (school_id);
CREATE INDEX xidx_credit_notes_school_id_invoice_id_7a55e8d10e530c09 ON public.credit_notes USING btree (school_id, invoice_id);
CREATE INDEX xidx_currency_conversion_snapshots_school_id_6f5afee071 ON public.currency_conversion_snapshots USING btree (school_id);
CREATE INDEX xidx_currency_conversion_snapshots_source_currency_6c38 ON public.currency_conversion_snapshots USING btree (source_currency);
CREATE INDEX xidx_currency_conversion_snapshots_target_currency_b17d ON public.currency_conversion_snapshots USING btree (target_currency);
CREATE INDEX xidx_data_deletion_requests_school_id_435f0f9872bb4fd04 ON public.data_deletion_requests USING btree (school_id);
CREATE INDEX xidx_data_export_requests_school_id_2aecf7434084e0ada56 ON public.data_export_requests USING btree (school_id);
CREATE INDEX xidx_document_access_logs_school_id_0ba2aeac4bf5df7a864 ON public.document_access_logs USING btree (school_id);
CREATE INDEX xidx_document_categories_school_id_9acbeb4dedd92bb5804c ON public.document_categories USING btree (school_id);
CREATE INDEX xidx_document_permissions_school_id_aec310be0a622e658e8 ON public.document_permissions USING btree (school_id);
CREATE INDEX xidx_document_records_school_id_ecfe779016ff30ae8e788ac ON public.document_records USING btree (school_id);
CREATE INDEX xidx_document_versions_school_id_d24592e4a66bf3d801c50a ON public.document_versions USING btree (school_id);
CREATE INDEX xidx_enrolment_history_actor_user_id_510a465c27edcf3aed ON public.enrolment_history USING btree (actor_user_id);
CREATE INDEX xidx_enrolment_history_school_id_enrolment_id_2ba98451e ON public.enrolment_history USING btree (school_id, enrolment_id);
CREATE INDEX xidx_enrolment_history_school_id_a357cdeded6f9447cc0494 ON public.enrolment_history USING btree (school_id);
CREATE INDEX xidx_exchange_rates_approved_by_38f099db11324070e438b35 ON public.exchange_rates USING btree (approved_by);
CREATE INDEX xidx_exchange_rates_base_currency_6b63d71af4998d3d5bd41 ON public.exchange_rates USING btree (base_currency);
CREATE INDEX xidx_exchange_rates_quote_currency_2d87836cdfbbf6d308c1 ON public.exchange_rates USING btree (quote_currency);
CREATE INDEX xidx_expense_categories_school_id_c46c1fb2f36358023dd70 ON public.expense_categories USING btree (school_id);
CREATE INDEX xidx_expenses_school_id_category_id_16cb8d9c9b7fc652829 ON public.expenses USING btree (school_id, category_id);
CREATE INDEX xidx_expenses_school_id_de5c5fd76701a33e535ac44ff34454a ON public.expenses USING btree (school_id);
CREATE INDEX xidx_expenses_school_id_supplier_id_9d4d5e4ded58cc407d0 ON public.expenses USING btree (school_id, supplier_id);
CREATE INDEX xidx_fee_assignments_school_id_enrolment_id_e9f088152de ON public.fee_assignments USING btree (school_id, enrolment_id);
CREATE INDEX xidx_fee_assignments_school_id_44a8c1ffc65e184f17d38e11 ON public.fee_assignments USING btree (school_id);
CREATE INDEX xidx_fee_assignments_school_id_structure_id_18437ebe156 ON public.fee_assignments USING btree (school_id, structure_id);
CREATE INDEX xidx_fee_categories_school_id_03004375446ba91494bc199a4 ON public.fee_categories USING btree (school_id);
CREATE INDEX xidx_fee_structure_items_school_id_category_id_015e0b99 ON public.fee_structure_items USING btree (school_id, category_id);
CREATE INDEX xidx_fee_structure_items_school_id_4da93a639558a8375cc7 ON public.fee_structure_items USING btree (school_id);
CREATE INDEX xidx_fee_structure_items_school_id_structure_id_c88c700 ON public.fee_structure_items USING btree (school_id, structure_id);
CREATE INDEX xidx_fee_structure_items_school_id_term_id_c23329d76e49 ON public.fee_structure_items USING btree (school_id, term_id);
CREATE INDEX xidx_fee_structures_school_id_academic_year_id_b498ece2 ON public.fee_structures USING btree (school_id, academic_year_id);
CREATE INDEX xidx_fee_structures_school_id_a025bb203253513e34e7358d3 ON public.fee_structures USING btree (school_id);
CREATE INDEX xidx_fee_structures_school_id_grade_level_id_b812474aef ON public.fee_structures USING btree (school_id, grade_level_id);
CREATE INDEX xidx_file_metadata_school_id_a0b0004f7c8302ca390ee3bad6 ON public.file_metadata USING btree (school_id);
CREATE INDEX xidx_file_metadata_uploaded_by_069ea94ea943912dbadb23a9 ON public.file_metadata USING btree (uploaded_by);
CREATE INDEX xidx_financial_approvals_approver_id_b54c92af9e21cfc8c1 ON public.financial_approvals USING btree (approver_id);
CREATE INDEX xidx_financial_approvals_school_id_e7bf52a9a37a7c0abbb3 ON public.financial_approvals USING btree (school_id);
CREATE INDEX xidx_grade_levels_school_id_666fdfee1fdbbb314d8c737cc22 ON public.grade_levels USING btree (school_id);
CREATE INDEX xidx_grading_scale_items_school_id_56e3b73d8dabaf088115 ON public.grading_scale_items USING btree (school_id);
CREATE INDEX xidx_grading_scale_items_school_id_scheme_version_id_de ON public.grading_scale_items USING btree (school_id, scheme_version_id);
CREATE INDEX xidx_grading_scheme_versions_approved_by_e57865ac8f95a3 ON public.grading_scheme_versions USING btree (approved_by);
CREATE INDEX xidx_grading_scheme_versions_school_id_206a6e747bf2b591 ON public.grading_scheme_versions USING btree (school_id);
CREATE INDEX xidx_grading_scheme_versions_school_id_scheme_id_c6736b ON public.grading_scheme_versions USING btree (school_id, scheme_id);
CREATE INDEX xidx_grading_schemes_school_id_ed636ac7afc88e174e3bf8a0 ON public.grading_schemes USING btree (school_id);
CREATE INDEX xidx_guardian_access_restrictions_document_file_id_246d ON public.guardian_access_restrictions USING btree (document_file_id);
CREATE INDEX xidx_guardian_access_restrictions_school_id_96c8b6e0e10 ON public.guardian_access_restrictions USING btree (school_id);
CREATE INDEX xidx_guardian_access_restrictions_school_id_guardian_id ON public.guardian_access_restrictions USING btree (school_id, guardian_id);
CREATE INDEX xidx_guardian_access_restrictions_school_id_link_id_2b7 ON public.guardian_access_restrictions USING btree (school_id, link_id);
CREATE INDEX xidx_guardian_access_restrictions_school_id_student_id_ ON public.guardian_access_restrictions USING btree (school_id, student_id);
CREATE INDEX xidx_guardian_access_restrictions_verified_by_c1ae41762 ON public.guardian_access_restrictions USING btree (verified_by);
CREATE INDEX xidx_guardian_student_links_school_id_717b05ccb77bbcc83 ON public.guardian_student_links USING btree (school_id);
CREATE INDEX xidx_guardian_student_links_school_id_guardian_id_158f9 ON public.guardian_student_links USING btree (school_id, guardian_id);
CREATE INDEX xidx_guardian_student_links_school_id_student_id_b4b6a0 ON public.guardian_student_links USING btree (school_id, student_id);
CREATE INDEX xidx_guardian_student_links_verified_by_1aca347d106cd1b ON public.guardian_student_links USING btree (verified_by);
CREATE INDEX xidx_guardians_profile_id_a8f14e572baabb588701039cbaf7b ON public.guardians USING btree (profile_id);
CREATE INDEX xidx_guardians_school_id_47852aa2cb91d92a3d2d4bb460d846 ON public.guardians USING btree (school_id);
CREATE INDEX xidx_health_visits_school_id_d9b7db33f9b6a30e5f7968bebc ON public.health_visits USING btree (school_id);
CREATE INDEX xidx_invoice_items_school_id_category_id_8d69de244787d1 ON public.invoice_items USING btree (school_id, category_id);
CREATE INDEX xidx_invoice_items_school_id_75233d9db27eae3e22c9d41aec ON public.invoice_items USING btree (school_id);
CREATE INDEX xidx_invoice_items_school_id_invoice_id_6e81a91b3e5c084 ON public.invoice_items USING btree (school_id, invoice_id);
CREATE INDEX xidx_invoices_school_id_enrolment_id_2ef167a1c126c60fee ON public.invoices USING btree (school_id, enrolment_id);
CREATE INDEX xidx_invoices_school_id_88c0eda86a69325a4b065793a41c904 ON public.invoices USING btree (school_id);
CREATE INDEX xidx_job_failures_school_id_3070931f962e722a76a642bf0bd ON public.job_failures USING btree (school_id);
CREATE INDEX xidx_journal_entries_posted_by_91af59abbf4c728dab53be44 ON public.journal_entries USING btree (posted_by);
CREATE INDEX xidx_journal_entries_school_id_49e5d9539053aee30e4e17c4 ON public.journal_entries USING btree (school_id);
CREATE INDEX xidx_journal_entries_school_id_period_id_d9d013535dd95a ON public.journal_entries USING btree (school_id, period_id);
CREATE INDEX xidx_journal_lines_school_id_account_id_d83c1bbf29bec8a ON public.journal_lines USING btree (school_id, account_id);
CREATE INDEX xidx_journal_lines_school_id_entry_id_d8659debdff7afbd4 ON public.journal_lines USING btree (school_id, entry_id);
CREATE INDEX xidx_journal_lines_school_id_da9d681bb8739b891852b6633b ON public.journal_lines USING btree (school_id);
CREATE INDEX xidx_library_book_copies_school_id_48bd162bd73aeab9258a ON public.library_book_copies USING btree (school_id);
CREATE INDEX xidx_library_books_school_id_41ca46cef0cb30e05e5ade0e5c ON public.library_books USING btree (school_id);
CREATE INDEX xidx_library_categories_school_id_b14716d89139911a39339 ON public.library_categories USING btree (school_id);
CREATE INDEX xidx_library_fines_school_id_89de50c1d75216202e9709c621 ON public.library_fines USING btree (school_id);
CREATE INDEX xidx_library_loans_school_id_f264904645d0ec1952d32513c6 ON public.library_loans USING btree (school_id);
CREATE INDEX xidx_library_reservations_school_id_dc990c4b599aecfead3 ON public.library_reservations USING btree (school_id);
CREATE INDEX xidx_mark_moderation_moderator_user_id_7b49dbd500f5a4f5 ON public.mark_moderation USING btree (moderator_user_id);
CREATE INDEX xidx_mark_moderation_school_id_758c35360722aef55c2aaf7a ON public.mark_moderation USING btree (school_id);
CREATE INDEX xidx_mark_moderation_school_id_mark_id_99a4fb67a5791a66 ON public.mark_moderation USING btree (school_id, mark_id);
CREATE INDEX xidx_meal_attendance_school_id_fa15bae343226178755bfb2a ON public.meal_attendance USING btree (school_id);
CREATE INDEX xidx_meal_orders_school_id_40ccc5db5d7dd255b367fba39978 ON public.meal_orders USING btree (school_id);
CREATE INDEX xidx_meal_plans_school_id_8411c85a77d32281d6ccc98634cfd ON public.meal_plans USING btree (school_id);
CREATE INDEX xidx_medication_administration_events_administered_by_2 ON public.medication_administration_events USING btree (administered_by);
CREATE INDEX xidx_medication_administration_events_school_id_c2eae21 ON public.medication_administration_events USING btree (school_id);
CREATE INDEX xidx_medication_records_authorization_file_id_f1aa1f040 ON public.medication_records USING btree (authorization_file_id);
CREATE INDEX xidx_medication_records_school_id_b5bc0d746b75334f21b06 ON public.medication_records USING btree (school_id);
CREATE INDEX xidx_membership_roles_granted_by_82c77795ccbbd3b847aad4 ON public.membership_roles USING btree (granted_by);
CREATE INDEX xidx_membership_roles_role_id_bde84f90ac865e02a8aaa30e8 ON public.membership_roles USING btree (role_id);
CREATE INDEX xidx_membership_roles_school_id_campus_id_d075d1abd5bce ON public.membership_roles USING btree (school_id, campus_id);
CREATE INDEX xidx_membership_roles_school_id_7f92f362d86cdfb877f62d0 ON public.membership_roles USING btree (school_id);
CREATE INDEX xidx_membership_roles_school_id_membership_id_8900ed4d0 ON public.membership_roles USING btree (school_id, membership_id);
CREATE INDEX xidx_message_attachments_file_id_23dfbbfd836e615aca7630 ON public.message_attachments USING btree (file_id);
CREATE INDEX xidx_message_attachments_school_id_f6a29f09228d57813bc6 ON public.message_attachments USING btree (school_id);
CREATE INDEX xidx_message_attachments_school_id_message_id_0ee982828 ON public.message_attachments USING btree (school_id, message_id);
CREATE INDEX xidx_message_moderation_actions_moderator_id_f774ff639f ON public.message_moderation_actions USING btree (moderator_id);
CREATE INDEX xidx_message_moderation_actions_school_id_46cecfaabc218 ON public.message_moderation_actions USING btree (school_id);
CREATE INDEX xidx_message_moderation_actions_school_id_message_id_65 ON public.message_moderation_actions USING btree (school_id, message_id);
CREATE INDEX xidx_message_read_receipts_school_id_064caac758605855fc ON public.message_read_receipts USING btree (school_id);
CREATE INDEX xidx_message_read_receipts_school_id_message_id_e79f139 ON public.message_read_receipts USING btree (school_id, message_id);
CREATE INDEX xidx_message_read_receipts_user_id_fdd141a0afa63fe73627 ON public.message_read_receipts USING btree (user_id);
CREATE INDEX xidx_message_recipients_school_id_a7807290138530a4c0556 ON public.message_recipients USING btree (school_id);
CREATE INDEX xidx_message_recipients_school_id_message_id_1dd55abe60 ON public.message_recipients USING btree (school_id, message_id);
CREATE INDEX xidx_message_recipients_user_id_2d8ea7c5b52e91f8395a1fe ON public.message_recipients USING btree (user_id);
CREATE INDEX xidx_message_threads_created_by_e8e06044eb651b2faa9af41 ON public.message_threads USING btree (created_by);
CREATE INDEX xidx_message_threads_school_id_3b6a3c81a8a39ccf4524dda5 ON public.message_threads USING btree (school_id);
CREATE INDEX xidx_messages_school_id_1cb7734b21af3bbdee3e6d352eac477 ON public.messages USING btree (school_id);
CREATE INDEX xidx_messages_school_id_thread_id_c01b439d94442bdd1d6fd ON public.messages USING btree (school_id, thread_id);
CREATE INDEX xidx_messages_sender_id_f2c43aeaac7934feffe10f6a92ebfb5 ON public.messages USING btree (sender_id);
CREATE INDEX xidx_notification_deliveries_notification_id_30586db20a ON public.notification_deliveries USING btree (notification_id);
CREATE INDEX xidx_notification_deliveries_recipient_user_id_95c87c39 ON public.notification_deliveries USING btree (recipient_user_id);
CREATE INDEX xidx_notification_deliveries_school_id_b62c3c603f9b555d ON public.notification_deliveries USING btree (school_id);
CREATE INDEX xidx_notification_preferences_school_id_dfecc79061350a3 ON public.notification_preferences USING btree (school_id);
CREATE INDEX xidx_notification_preferences_user_id_330c3e3c7cf24e871 ON public.notification_preferences USING btree (user_id);
CREATE INDEX xidx_notification_templates_school_id_cd4ceca35de8afcfc ON public.notification_templates USING btree (school_id);
CREATE INDEX xidx_payment_allocations_school_id_061f4145e2497abc2897 ON public.payment_allocations USING btree (school_id);
CREATE INDEX xidx_payment_allocations_school_id_invoice_id_9fc486b30 ON public.payment_allocations USING btree (school_id, invoice_id);
CREATE INDEX xidx_payment_allocations_school_id_payment_id_70a52af76 ON public.payment_allocations USING btree (school_id, payment_id);
CREATE INDEX xidx_payments_school_id_enrolment_id_a42e719cd25c92a673 ON public.payments USING btree (school_id, enrolment_id);
CREATE INDEX xidx_payments_school_id_78e218edcadb62d24512feb1bcb299f ON public.payments USING btree (school_id);
CREATE INDEX xidx_payments_school_id_guardian_id_1219bb96b72e7738fa0 ON public.payments USING btree (school_id, guardian_id);
CREATE INDEX xidx_payments_verified_by_d68ad955e77dd7606249f8629c856 ON public.payments USING btree (verified_by);
CREATE INDEX xidx_platform_access_grants_approved_by_f11f3eae4c9e154 ON public.platform_access_grants USING btree (approved_by);
CREATE INDEX xidx_platform_access_grants_operator_user_id_58a0a8ebeb ON public.platform_access_grants USING btree (operator_user_id);
CREATE INDEX xidx_platform_access_grants_school_id_39001891d0aa35b4d ON public.platform_access_grants USING btree (school_id);
CREATE INDEX xidx_platform_roles_granted_by_8ca5a2b357393d96f06d1b4a ON public.platform_roles USING btree (granted_by);
CREATE INDEX xidx_platform_roles_user_id_ff66807340a68363c95baa219f0 ON public.platform_roles USING btree (user_id);
CREATE INDEX xidx_platform_settings_updated_by_3af882ba4146956fb3f47 ON public.platform_settings USING btree (updated_by);
CREATE INDEX xidx_portal_access_logs_school_id_8de14b2cd45fbbe86afb4 ON public.portal_access_logs USING btree (school_id);
CREATE INDEX xidx_portal_access_logs_user_id_79bb68bd6835cf37fabb335 ON public.portal_access_logs USING btree (user_id);
CREATE INDEX xidx_portal_device_tokens_school_id_9c2bd3153be4968c775 ON public.portal_device_tokens USING btree (school_id);
CREATE INDEX xidx_portal_device_tokens_user_id_b59ac789d6a4ab70b9200 ON public.portal_device_tokens USING btree (user_id);
CREATE INDEX xidx_portal_notifications_school_id_116773f6a90d687ec3b ON public.portal_notifications USING btree (school_id);
CREATE INDEX xidx_portal_notifications_user_id_4e62174a733c861752fa3 ON public.portal_notifications USING btree (user_id);
CREATE INDEX xidx_portal_preferences_school_id_b9e36aee1bdb89d20d75d ON public.portal_preferences USING btree (school_id);
CREATE INDEX xidx_portal_preferences_user_id_dfc641647c0fa3db8ed088d ON public.portal_preferences USING btree (user_id);
CREATE INDEX xidx_promotion_redemptions_promotion_id_2722901ec5194d7 ON public.promotion_redemptions USING btree (promotion_id);
CREATE INDEX xidx_promotion_redemptions_redeemed_by_405f787c9b8add3e ON public.promotion_redemptions USING btree (redeemed_by);
CREATE INDEX xidx_promotion_redemptions_school_id_1b6e583afff2bdffd9 ON public.promotion_redemptions USING btree (school_id);
CREATE INDEX xidx_receipts_school_id_3c88d183b57239332d09d35effc971e ON public.receipts USING btree (school_id);
CREATE INDEX xidx_receipts_school_id_payment_id_16098acd1eba685941b2 ON public.receipts USING btree (school_id, payment_id);
CREATE INDEX xidx_recovery_events_school_id_ba84e71518ce72c0a03a3696 ON public.recovery_events USING btree (school_id);
CREATE INDEX xidx_refund_approvals_approver_id_9d958f622952b90decb8f ON public.refund_approvals USING btree (approver_id);
CREATE INDEX xidx_refund_approvals_school_id_a1a2c9099f6bccc7e908a46 ON public.refund_approvals USING btree (school_id);
CREATE INDEX xidx_refund_approvals_school_id_refund_id_b7598ed500825 ON public.refund_approvals USING btree (school_id, refund_id);
CREATE INDEX xidx_refunds_approved_by_f005c1d03bcbe6df7a3fb6987bd725 ON public.refunds USING btree (approved_by);
CREATE INDEX xidx_refunds_requested_by_aa3408dcc534b88fcf947f143a6e5 ON public.refunds USING btree (requested_by);
CREATE INDEX xidx_refunds_school_id_bff19ff524b0780ad246260773e73fb5 ON public.refunds USING btree (school_id);
CREATE INDEX xidx_refunds_school_id_payment_id_f40b69dfe6fa516b682cf ON public.refunds USING btree (school_id, payment_id);
CREATE INDEX xidx_report_card_items_school_id_ee64e7abcf29e5dc63a4fe ON public.report_card_items USING btree (school_id);
CREATE INDEX xidx_report_card_items_school_id_report_card_id_16329d8 ON public.report_card_items USING btree (school_id, report_card_id);
CREATE INDEX xidx_report_card_items_school_id_subject_id_4b782204c9b ON public.report_card_items USING btree (school_id, subject_id);
CREATE INDEX xidx_report_card_templates_school_id_2190df1adb7c2e1878 ON public.report_card_templates USING btree (school_id);
CREATE INDEX xidx_report_cards_file_id_0d3a47fbd59f6d5163ce81c55fb96 ON public.report_cards USING btree (file_id);
CREATE INDEX xidx_report_cards_school_id_academic_year_id_3442ada74c ON public.report_cards USING btree (school_id, academic_year_id);
CREATE INDEX xidx_report_cards_school_id_enrolment_id_443f8998f284fc ON public.report_cards USING btree (school_id, enrolment_id);
CREATE INDEX xidx_report_cards_school_id_83c68a5a984ec38a2c547242fe2 ON public.report_cards USING btree (school_id);
CREATE INDEX xidx_report_cards_school_id_template_id_6da26cff09338d5 ON public.report_cards USING btree (school_id, template_id);
CREATE INDEX xidx_report_cards_school_id_term_id_3ebbd2484a4d74da4f0 ON public.report_cards USING btree (school_id, term_id);
CREATE INDEX xidx_restricted_record_access_logs_actor_id_cabc56adf51 ON public.restricted_record_access_logs USING btree (actor_id);
CREATE INDEX xidx_restricted_record_access_logs_school_id_618da14dc0 ON public.restricted_record_access_logs USING btree (school_id);
CREATE INDEX xidx_retention_rules_school_id_27c462f98c018c1e95919600 ON public.retention_rules USING btree (school_id);
CREATE INDEX xidx_role_permissions_permission_id_7557ca12b2f63ab77e6 ON public.role_permissions USING btree (permission_id);
CREATE INDEX xidx_role_permissions_role_id_20e81c089f52dc3eab144bfb0 ON public.role_permissions USING btree (role_id);
CREATE UNIQUE INDEX roles_global_unique ON public.roles USING btree (role_key) WHERE (school_id IS NULL);
CREATE UNIQUE INDEX roles_tenant_unique ON public.roles USING btree (school_id, role_key) WHERE (school_id IS NOT NULL);
CREATE INDEX xidx_roles_school_id_4c8fcba7fb0136c26182868754f102bf ON public.roles USING btree (school_id);
CREATE INDEX xidx_safeguarding_action_plans_owner_id_9f019d3b761c395 ON public.safeguarding_action_plans USING btree (owner_id);
CREATE INDEX xidx_safeguarding_action_plans_school_id_4f05e128a372cc ON public.safeguarding_action_plans USING btree (school_id);
CREATE INDEX xidx_safeguarding_incidents_reported_by_f3eb9218acdf170 ON public.safeguarding_incidents USING btree (reported_by);
CREATE INDEX xidx_safeguarding_incidents_school_id_789490c8946a9bb6c ON public.safeguarding_incidents USING btree (school_id);
CREATE INDEX xidx_safeguarding_referrals_school_id_aff38a16d1dea92b5 ON public.safeguarding_referrals USING btree (school_id);
CREATE UNIQUE INDEX one_primary_campus ON public.school_campuses USING btree (school_id) WHERE is_primary;
CREATE INDEX xidx_school_campuses_school_id_c176b29a658c6b59bfb05b53 ON public.school_campuses USING btree (school_id);
CREATE UNIQUE INDEX membership_active_unique ON public.school_memberships USING btree (school_id, user_id) WHERE (status = ANY (ARRAY['invited'::text, 'active'::text]));
CREATE INDEX membership_user_active ON public.school_memberships USING btree (user_id, school_id) WHERE (status = 'active'::text);
CREATE INDEX xidx_school_memberships_invited_by_ecef603a8e82f053c562 ON public.school_memberships USING btree (invited_by);
CREATE INDEX xidx_school_memberships_school_id_64858ccd15cbb8912ba45 ON public.school_memberships USING btree (school_id);
CREATE INDEX xidx_school_memberships_user_id_7c9afcb11b430d85f9a24c3 ON public.school_memberships USING btree (user_id);
CREATE INDEX xidx_school_subscriptions_plan_id_34507a4d122a93308faf8 ON public.school_subscriptions USING btree (plan_id);
CREATE INDEX xidx_school_subscriptions_school_id_customer_id_11388a2 ON public.school_subscriptions USING btree (school_id, customer_id);
CREATE INDEX xidx_school_subscriptions_school_id_451520a78bf029b9089 ON public.school_subscriptions USING btree (school_id);
CREATE INDEX xidx_school_websites_school_id_7c1c69be6d2c30d1e853c3e0 ON public.school_websites USING btree (school_id);
CREATE INDEX xidx_security_events_actor_user_id_821753e1aafe5115cef5 ON public.security_events USING btree (actor_user_id);
CREATE INDEX xidx_security_events_school_id_648162d3627b6c622ef80601 ON public.security_events USING btree (school_id);
CREATE INDEX xidx_security_events_target_user_id_d9a7d9c925c19a2d28b ON public.security_events USING btree (target_user_id);
CREATE INDEX xidx_service_incidents_school_id_04b9caa895e39a7c300c62 ON public.service_incidents USING btree (school_id);
CREATE INDEX xidx_staff_profile_id_d64f7f5c73f4bcaadde11e76412844b8 ON public.staff USING btree (profile_id);
CREATE INDEX xidx_staff_school_id_9743f8b8d71ce88582bed186520179d8 ON public.staff USING btree (school_id);
CREATE INDEX xidx_staff_department_memberships_school_id_department_ ON public.staff_department_memberships USING btree (school_id, department_id);
CREATE INDEX xidx_staff_department_memberships_school_id_bec5fc5ed28 ON public.staff_department_memberships USING btree (school_id);
CREATE INDEX xidx_staff_department_memberships_school_id_staff_id_50 ON public.staff_department_memberships USING btree (school_id, staff_id);
CREATE INDEX xidx_staff_departments_school_id_ccea599d2bcc0291e13937 ON public.staff_departments USING btree (school_id);
CREATE INDEX xidx_staff_departments_school_id_head_staff_id_779a1355 ON public.staff_departments USING btree (school_id, head_staff_id);
CREATE INDEX xidx_staff_documents_file_id_315a82d42d2984e9772cf4dfe8 ON public.staff_documents USING btree (file_id);
CREATE INDEX xidx_staff_documents_school_id_0d9f067615a11157b2a78307 ON public.staff_documents USING btree (school_id);
CREATE INDEX xidx_staff_documents_school_id_staff_id_738f030501997f9 ON public.staff_documents USING btree (school_id, staff_id);
CREATE INDEX xidx_staff_employment_school_id_department_id_bc7183b9e ON public.staff_employment USING btree (school_id, department_id);
CREATE INDEX xidx_staff_employment_school_id_5611ab18e27c808834642fb ON public.staff_employment USING btree (school_id);
CREATE INDEX xidx_staff_employment_school_id_staff_id_bc863a00c6e60b ON public.staff_employment USING btree (school_id, staff_id);
CREATE INDEX xidx_staff_employment_school_id_supervisor_staff_id_fe3 ON public.staff_employment USING btree (school_id, supervisor_staff_id);
CREATE INDEX xidx_staff_qualifications_file_id_92f8145c835da41373fef ON public.staff_qualifications USING btree (file_id);
CREATE INDEX xidx_staff_qualifications_school_id_30716f1a6be81e5789b ON public.staff_qualifications USING btree (school_id);
CREATE INDEX xidx_staff_qualifications_school_id_staff_id_882f2110c9 ON public.staff_qualifications USING btree (school_id, staff_id);
CREATE INDEX xidx_student_allergies_school_id_311ab01671c4ba041d8806 ON public.student_allergies USING btree (school_id);
CREATE INDEX xidx_student_class_assignments_school_id_class_id_d1223 ON public.student_class_assignments USING btree (school_id, class_id);
CREATE INDEX xidx_student_class_assignments_school_id_enrolment_id_f ON public.student_class_assignments USING btree (school_id, enrolment_id);
CREATE INDEX xidx_student_class_assignments_school_id_8107a66a1fb120 ON public.student_class_assignments USING btree (school_id);
CREATE INDEX xidx_student_class_assignments_school_id_stream_id_58a5 ON public.student_class_assignments USING btree (school_id, stream_id);
CREATE INDEX xidx_student_emergency_contacts_school_id_52f2fd0c41a4b ON public.student_emergency_contacts USING btree (school_id);
CREATE INDEX xidx_student_emergency_contacts_school_id_student_id_6d ON public.student_emergency_contacts USING btree (school_id, student_id);
CREATE INDEX xidx_student_enrolments_school_id_68a89edaed2bd6e1c6353 ON public.student_enrolments USING btree (school_id);
CREATE INDEX xidx_student_enrolments_school_id_student_id_48751f8041 ON public.student_enrolments USING btree (school_id, student_id);
CREATE INDEX xidx_student_health_conditions_school_id_6684dde29895e5 ON public.student_health_conditions USING btree (school_id);
CREATE INDEX xidx_student_health_profiles_school_id_c063425f51a8de98 ON public.student_health_profiles USING btree (school_id);
CREATE INDEX xidx_student_marks_recorded_by_d5a51678bd9c1d15c9c5c2c8 ON public.student_marks USING btree (recorded_by);
CREATE INDEX xidx_student_marks_school_id_assessment_id_50d98c322d24 ON public.student_marks USING btree (school_id, assessment_id);
CREATE INDEX xidx_student_marks_school_id_component_id_b4d307bf58502 ON public.student_marks USING btree (school_id, component_id);
CREATE INDEX xidx_student_marks_school_id_c36d03b9d30b29e2db24fbe0be ON public.student_marks USING btree (school_id);
CREATE INDEX xidx_student_marks_school_id_student_id_17d7bf223746817 ON public.student_marks USING btree (school_id, student_id);
CREATE INDEX xidx_student_results_approved_by_79db3847cab099cb7f4f9b ON public.student_results USING btree (approved_by);
CREATE INDEX xidx_student_results_school_id_assessment_id_c0a1caabc9 ON public.student_results USING btree (school_id, assessment_id);
CREATE INDEX xidx_student_results_school_id_a03ada2d0d06c73a72e11b0a ON public.student_results USING btree (school_id);
CREATE INDEX xidx_student_results_school_id_student_id_fdddc003018d2 ON public.student_results USING btree (school_id, student_id);
CREATE INDEX xidx_student_transport_assignments_school_id_7015544dd6 ON public.student_transport_assignments USING btree (school_id);
CREATE INDEX xidx_students_school_id_24637d82ebba8b4b526a1b54e54e180 ON public.students USING btree (school_id);
CREATE INDEX xidx_subjects_school_id_1bde2255691f4f76e924bdb36bcad00 ON public.subjects USING btree (school_id);
CREATE INDEX xidx_subscription_events_school_id_8f7a29f3383398d012fb ON public.subscription_events USING btree (school_id);
CREATE INDEX xidx_subscription_events_subscription_id_b26df35da2fdb5 ON public.subscription_events USING btree (subscription_id);
CREATE INDEX xidx_subscription_features_plan_id_28233d4d978542e9d9e0 ON public.subscription_features USING btree (plan_id);
CREATE INDEX xidx_subscription_invoices_school_id_10472cd0ec17651a0c ON public.subscription_invoices USING btree (school_id);
CREATE INDEX xidx_subscription_invoices_school_id_subscription_id_2b ON public.subscription_invoices USING btree (school_id, subscription_id);
CREATE INDEX xidx_subscription_items_school_id_4b8275f37f4c6a203ffd8 ON public.subscription_items USING btree (school_id);
CREATE INDEX xidx_subscription_items_school_id_subscription_id_77f32 ON public.subscription_items USING btree (school_id, subscription_id);
CREATE INDEX xidx_subscription_payments_school_id_004f930c481707eab9 ON public.subscription_payments USING btree (school_id);
CREATE INDEX xidx_subscription_payments_school_id_invoice_id_846ef83 ON public.subscription_payments USING btree (school_id, invoice_id);
CREATE INDEX xidx_suppliers_school_id_560139f7d5d6ff18cfd4e576ffca0b ON public.suppliers USING btree (school_id);
CREATE INDEX xidx_support_ticket_assignments_school_id_72a39ac26bff8 ON public.support_ticket_assignments USING btree (school_id);
CREATE INDEX xidx_support_ticket_history_school_id_cea71e4f69e6d7143 ON public.support_ticket_history USING btree (school_id);
CREATE INDEX xidx_support_ticket_messages_school_id_4797d19c093592c0 ON public.support_ticket_messages USING btree (school_id);
CREATE INDEX xidx_support_tickets_school_id_436711c22b2f3aaaf67a5910 ON public.support_tickets USING btree (school_id);
CREATE INDEX xidx_system_jobs_school_id_e27d30a421bd5878340aef6b5dca ON public.system_jobs USING btree (school_id);
CREATE INDEX xidx_teacher_assignments_school_id_class_subject_id_f0a ON public.teacher_assignments USING btree (school_id, class_subject_id);
CREATE INDEX xidx_teacher_assignments_school_id_386738c6f7250859c4bd ON public.teacher_assignments USING btree (school_id);
CREATE INDEX xidx_teacher_assignments_school_id_staff_id_8cd5c3487e9 ON public.teacher_assignments USING btree (school_id, staff_id);
CREATE INDEX xidx_transport_incidents_school_id_4fe192170086eb22974c ON public.transport_incidents USING btree (school_id);
CREATE INDEX xidx_transport_route_stops_school_id_e67390f432632db0d0 ON public.transport_route_stops USING btree (school_id);
CREATE INDEX xidx_transport_routes_school_id_12cf93d1ae4747390582849 ON public.transport_routes USING btree (school_id);
CREATE INDEX xidx_transport_vehicles_school_id_a1d0c88ef9fd8f438b4e9 ON public.transport_vehicles USING btree (school_id);
CREATE INDEX xidx_trip_attendance_school_id_5f84fe07afbfdfdf99cd57b2 ON public.trip_attendance USING btree (school_id);
CREATE INDEX xidx_trip_permissions_school_id_2f175776c62e60a49f6db74 ON public.trip_permissions USING btree (school_id);
CREATE INDEX xidx_trips_school_id_50b37fffdc95c3c506047ee44cdbff49 ON public.trips USING btree (school_id);
CREATE INDEX xidx_usage_records_school_id_25642a012423a9b63b57b0538e ON public.usage_records USING btree (school_id);
CREATE INDEX xidx_user_profiles_id_0161f72688132c52ba0a09bcaccda83a ON public.user_profiles USING btree (id);
CREATE INDEX xidx_webhook_events_school_id_edf92d609dc48eed1e4174bd3 ON public.webhook_events USING btree (school_id);
CREATE INDEX xidx_website_articles_school_id_7d99ca0520c1e85f238875f ON public.website_articles USING btree (school_id);
CREATE INDEX xidx_website_articles_school_id_website_id_8a74b8a24a0b ON public.website_articles USING btree (school_id, website_id);
CREATE INDEX xidx_website_components_school_id_a53ebd70b4cab7c1bb8a0 ON public.website_components USING btree (school_id);
CREATE INDEX xidx_website_domains_school_id_4589571a9b278accd8665265 ON public.website_domains USING btree (school_id);
CREATE INDEX xidx_website_domains_school_id_website_id_937318cceb892 ON public.website_domains USING btree (school_id, website_id);
CREATE INDEX xidx_website_events_school_id_2066e3b7accf1768499f3c71b ON public.website_events USING btree (school_id);
CREATE INDEX xidx_website_events_school_id_website_id_7839b299a1a0df ON public.website_events USING btree (school_id, website_id);
CREATE INDEX xidx_website_form_submissions_school_id_c672974aff252de ON public.website_form_submissions USING btree (school_id);
CREATE INDEX xidx_website_form_submissions_school_id_form_id_8bfd364 ON public.website_form_submissions USING btree (school_id, form_id);
CREATE INDEX xidx_website_forms_school_id_2b54d1c16d9f31a6a3db36192a ON public.website_forms USING btree (school_id);
CREATE INDEX xidx_website_forms_school_id_website_id_09b98f366eec48d ON public.website_forms USING btree (school_id, website_id);
CREATE INDEX xidx_website_media_file_id_f6e7920fbd598931e3964be6516e ON public.website_media USING btree (file_id);
CREATE INDEX xidx_website_media_school_id_7bacf9115f95e01688fe8f12cd ON public.website_media USING btree (school_id);
CREATE INDEX xidx_website_navigation_school_id_00d3b2ead7d6c5a53075b ON public.website_navigation USING btree (school_id);
CREATE INDEX xidx_website_navigation_school_id_website_id_15caad2a47 ON public.website_navigation USING btree (school_id, website_id);
CREATE INDEX xidx_website_page_versions_created_by_dffb9504bf0004e09 ON public.website_page_versions USING btree (created_by);
CREATE INDEX xidx_website_page_versions_school_id_daaf26ca198be3d9e4 ON public.website_page_versions USING btree (school_id);
CREATE INDEX xidx_website_page_versions_school_id_page_id_98e641fc99 ON public.website_page_versions USING btree (school_id, page_id);
CREATE INDEX xidx_website_pages_school_id_36bcb056f19146fd7a73c1cc6f ON public.website_pages USING btree (school_id);
CREATE INDEX xidx_website_pages_school_id_website_id_7f98fd47d62fb8b ON public.website_pages USING btree (school_id, website_id);
CREATE INDEX xidx_website_publications_approved_by_2142753bc0a953c08 ON public.website_publications USING btree (approved_by);
CREATE INDEX xidx_website_publications_school_id_482ac7a6b992c9454af ON public.website_publications USING btree (school_id);
CREATE INDEX xidx_website_publications_school_id_page_id_9bcd07bb4c1 ON public.website_publications USING btree (school_id, page_id);
CREATE INDEX xidx_website_publications_school_id_version_id_1b1011bf ON public.website_publications USING btree (school_id, version_id);
CREATE INDEX xidx_website_publications_school_id_website_id_4c0314a3 ON public.website_publications USING btree (school_id, website_id);
CREATE INDEX xidx_website_reusable_blocks_school_id_998dbe054f384cfa ON public.website_reusable_blocks USING btree (school_id);
CREATE INDEX xidx_website_sections_school_id_61e9600d622430be8ecc584 ON public.website_sections USING btree (school_id);
CREATE INDEX xidx_website_sections_school_id_page_id_2f1f3fdc26242c5 ON public.website_sections USING btree (school_id, page_id);
CREATE INDEX xidx_website_seo_settings_school_id_325865ba03c2ec629ac ON public.website_seo_settings USING btree (school_id);
CREATE INDEX xidx_website_seo_settings_school_id_website_id_c2c8d515 ON public.website_seo_settings USING btree (school_id, website_id);
CREATE INDEX xidx_website_starter_templates_school_id_b8677f17a1bee5 ON public.website_starter_templates USING btree (school_id);
CREATE INDEX xidx_website_themes_school_id_2d11190713b8e014198482f7e ON public.website_themes USING btree (school_id);
CREATE INDEX xidx_website_translations_school_id_9e94fe517a0349c8144 ON public.website_translations USING btree (school_id);
CREATE INDEX xidx_website_translations_school_id_website_id_929e609a ON public.website_translations USING btree (school_id, website_id);
alter table public.academic_calendars enable row level security;
alter table public.academic_programmes enable row level security;
alter table public.academic_terms enable row level security;
alter table public.academic_years enable row level security;
alter table public.accounting_periods enable row level security;
alter table public.activities enable row level security;
alter table public.activity_memberships enable row level security;
alter table public.admission_applicants enable row level security;
alter table public.admission_application_fee_snapshots enable row level security;
alter table public.admission_applications enable row level security;
alter table public.admission_campaigns enable row level security;
alter table public.admission_documents enable row level security;
alter table public.admission_fee_settings enable row level security;
alter table public.admission_fee_snapshots enable row level security;
alter table public.admission_guardians enable row level security;
alter table public.admission_interviews enable row level security;
alter table public.admission_offers enable row level security;
alter table public.admission_payment_refunds enable row level security;
alter table public.admission_payments enable row level security;
alter table public.admission_reviews enable row level security;
alter table public.admission_status_history enable row level security;
alter table public.admissions_conversion_log enable row level security;
alter table public.announcement_recipients enable row level security;
alter table public.announcements enable row level security;
alter table public.assessment_categories enable row level security;
alter table public.assessment_components enable row level security;
alter table public.assessment_periods enable row level security;
alter table public.assessments enable row level security;
alter table public.attendance_corrections enable row level security;
alter table public.attendance_notifications enable row level security;
alter table public.attendance_records enable row level security;
alter table public.attendance_sessions enable row level security;
alter table public.audit_logs enable row level security;
alter table public.backup_inventory enable row level security;
alter table public.bank_accounts enable row level security;
alter table public.bank_statement_entries enable row level security;
alter table public.bank_statement_imports enable row level security;
alter table public.billing_customers enable row level security;
alter table public.boarding_assignments enable row level security;
alter table public.boarding_houses enable row level security;
alter table public.boarding_rooms enable row level security;
alter table public.budget_items enable row level security;
alter table public.budgets enable row level security;
alter table public.calendar_events enable row level security;
alter table public.chart_of_accounts enable row level security;
alter table public.class_streams enable row level security;
alter table public.class_subjects enable row level security;
alter table public.classes enable row level security;
alter table public.clubs enable row level security;
alter table public.communication_provider_logs enable row level security;
alter table public.consent_records enable row level security;
alter table public.credit_notes enable row level security;
alter table public.currency_conversion_snapshots enable row level security;
alter table public.currency_definitions enable row level security;
alter table public.data_deletion_requests enable row level security;
alter table public.data_export_requests enable row level security;
alter table public.document_access_logs enable row level security;
alter table public.document_categories enable row level security;
alter table public.document_permissions enable row level security;
alter table public.document_records enable row level security;
alter table public.document_versions enable row level security;
alter table public.enrolment_history enable row level security;
alter table public.exchange_rates enable row level security;
alter table public.expense_categories enable row level security;
alter table public.expenses enable row level security;
alter table public.fee_assignments enable row level security;
alter table public.fee_categories enable row level security;
alter table public.fee_structure_items enable row level security;
alter table public.fee_structures enable row level security;
alter table public.file_metadata enable row level security;
alter table public.financial_approvals enable row level security;
alter table public.grade_levels enable row level security;
alter table public.grading_scale_items enable row level security;
alter table public.grading_scheme_versions enable row level security;
alter table public.grading_schemes enable row level security;
alter table public.guardian_access_restrictions enable row level security;
alter table public.guardian_student_links enable row level security;
alter table public.guardians enable row level security;
alter table public.health_visits enable row level security;
alter table public.invoice_adjustments enable row level security;
alter table public.invoice_items enable row level security;
alter table public.invoices enable row level security;
alter table public.job_failures enable row level security;
alter table public.journal_entries enable row level security;
alter table public.journal_lines enable row level security;
alter table public.library_book_copies enable row level security;
alter table public.library_books enable row level security;
alter table public.library_categories enable row level security;
alter table public.library_fines enable row level security;
alter table public.library_loans enable row level security;
alter table public.library_reservations enable row level security;
alter table public.mark_moderation enable row level security;
alter table public.meal_attendance enable row level security;
alter table public.meal_orders enable row level security;
alter table public.meal_plans enable row level security;
alter table public.medication_administration_events enable row level security;
alter table public.medication_records enable row level security;
alter table public.membership_roles enable row level security;
alter table public.message_attachments enable row level security;
alter table public.message_moderation_actions enable row level security;
alter table public.message_read_receipts enable row level security;
alter table public.message_recipients enable row level security;
alter table public.message_threads enable row level security;
alter table public.messages enable row level security;
alter table public.notification_deliveries enable row level security;
alter table public.notification_preferences enable row level security;
alter table public.notification_templates enable row level security;
alter table public.payment_allocations enable row level security;
alter table public.payment_methods enable row level security;
alter table public.payments enable row level security;
alter table public.permissions enable row level security;
alter table public.platform_access_grants enable row level security;
alter table public.platform_roles enable row level security;
alter table public.platform_settings enable row level security;
alter table public.portal_access_logs enable row level security;
alter table public.portal_device_tokens enable row level security;
alter table public.portal_notifications enable row level security;
alter table public.portal_preferences enable row level security;
alter table public.promotion_redemptions enable row level security;
alter table public.promotion_rules enable row level security;
alter table public.promotions enable row level security;
alter table public.purchase_requests enable row level security;
alter table public.receipts enable row level security;
alter table public.reconciliation_matches enable row level security;
alter table public.recovery_events enable row level security;
alter table public.refund_approvals enable row level security;
alter table public.refunds enable row level security;
alter table public.report_card_items enable row level security;
alter table public.report_card_templates enable row level security;
alter table public.report_cards enable row level security;
alter table public.restricted_record_access_logs enable row level security;
alter table public.retention_rules enable row level security;
alter table public.role_permissions enable row level security;
alter table public.roles enable row level security;
alter table public.safeguarding_action_plans enable row level security;
alter table public.safeguarding_incidents enable row level security;
alter table public.safeguarding_referrals enable row level security;
alter table public.school_campuses enable row level security;
alter table public.school_group_memberships enable row level security;
alter table public.school_groups enable row level security;
alter table public.school_memberships enable row level security;
alter table public.school_rooms enable row level security;
alter table public.school_subscriptions enable row level security;
alter table public.school_websites enable row level security;
alter table public.schools enable row level security;
alter table public.security_events enable row level security;
alter table public.service_incidents enable row level security;
alter table public.staff enable row level security;
alter table public.staff_department_memberships enable row level security;
alter table public.staff_departments enable row level security;
alter table public.staff_documents enable row level security;
alter table public.staff_employment enable row level security;
alter table public.staff_qualifications enable row level security;
alter table public.student_allergies enable row level security;
alter table public.student_class_assignments enable row level security;
alter table public.student_emergency_contacts enable row level security;
alter table public.student_enrolments enable row level security;
alter table public.student_health_conditions enable row level security;
alter table public.student_health_profiles enable row level security;
alter table public.student_marks enable row level security;
alter table public.student_results enable row level security;
alter table public.student_transport_assignments enable row level security;
alter table public.students enable row level security;
alter table public.subjects enable row level security;
alter table public.subscription_events enable row level security;
alter table public.subscription_features enable row level security;
alter table public.subscription_invoices enable row level security;
alter table public.subscription_items enable row level security;
alter table public.subscription_payments enable row level security;
alter table public.subscription_plans enable row level security;
alter table public.suppliers enable row level security;
alter table public.support_ticket_assignments enable row level security;
alter table public.support_ticket_history enable row level security;
alter table public.support_ticket_messages enable row level security;
alter table public.support_tickets enable row level security;
alter table public.system_jobs enable row level security;
alter table public.teacher_assignments enable row level security;
alter table public.timetable_entries enable row level security;
alter table public.timetable_exceptions enable row level security;
alter table public.timetable_periods enable row level security;
alter table public.timetables enable row level security;
alter table public.transport_incidents enable row level security;
alter table public.transport_route_stops enable row level security;
alter table public.transport_routes enable row level security;
alter table public.transport_vehicles enable row level security;
alter table public.trip_attendance enable row level security;
alter table public.trip_permissions enable row level security;
alter table public.trips enable row level security;
alter table public.unallocated_credits enable row level security;
alter table public.usage_records enable row level security;
alter table public.user_profiles enable row level security;
alter table public.webhook_events enable row level security;
alter table public.website_articles enable row level security;
alter table public.website_components enable row level security;
alter table public.website_domains enable row level security;
alter table public.website_events enable row level security;
alter table public.website_form_submissions enable row level security;
alter table public.website_forms enable row level security;
alter table public.website_media enable row level security;
alter table public.website_navigation enable row level security;
alter table public.website_page_versions enable row level security;
alter table public.website_pages enable row level security;
alter table public.website_publications enable row level security;
alter table public.website_reusable_blocks enable row level security;
alter table public.website_sections enable row level security;
alter table public.website_seo_settings enable row level security;
alter table public.website_starter_templates enable row level security;
alter table public.website_themes enable row level security;
alter table public.website_translations enable row level security;
create policy tenant_select on public.academic_calendars as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.academic_programmes as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.academic_terms as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.academic_years as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.accounting_periods as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.activities as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.activity_memberships as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.admission_applicants as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.admission_application_fee_snapshots as permissive for select to authenticated using ((school_id IN ( SELECT school_memberships.school_id
   FROM school_memberships
  WHERE ((school_memberships.user_id = ( SELECT auth.uid() AS uid)) AND (school_memberships.status = 'active'::text)))));
create policy tenant_select on public.admission_applications as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.admission_campaigns as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.admission_documents as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.admission_fee_settings as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.admission_fee_snapshots as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.admission_guardians as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.admission_interviews as permissive for select to authenticated using ((school_id IN ( SELECT school_memberships.school_id
   FROM school_memberships
  WHERE ((school_memberships.user_id = ( SELECT auth.uid() AS uid)) AND (school_memberships.status = 'active'::text)))));
create policy tenant_select on public.admission_offers as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.admission_payment_refunds as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.admission_payments as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.admission_reviews as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.admission_status_history as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.admissions_conversion_log as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.announcement_recipients as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.announcements as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.assessment_categories as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.assessment_components as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.assessment_periods as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.assessments as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.attendance_corrections as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.attendance_notifications as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.attendance_records as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.attendance_sessions as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.bank_accounts as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.bank_statement_entries as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.bank_statement_imports as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.billing_customers as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.boarding_assignments as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.boarding_houses as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.boarding_rooms as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.budget_items as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.budgets as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.calendar_events as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.chart_of_accounts as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.class_streams as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.class_subjects as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.classes as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.clubs as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.credit_notes as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.currency_conversion_snapshots as permissive for select to authenticated using (private.is_school_member(school_id));
create policy currency_select_auth on public.currency_definitions as permissive for select to authenticated using (true);
create policy tenant_select on public.enrolment_history as permissive for select to authenticated using (private.is_school_member(school_id));
create policy exchange_rates_select_auth on public.exchange_rates as permissive for select to authenticated using (true);
create policy tenant_select on public.expense_categories as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.expenses as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.fee_assignments as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.fee_categories as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.fee_structure_items as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.fee_structures as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.file_metadata as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.financial_approvals as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.grade_levels as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.grading_scale_items as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.grading_scheme_versions as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.grading_schemes as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.guardian_access_restrictions as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.guardian_student_links as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.guardians as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.invoice_adjustments as permissive for select to authenticated using ((school_id IN ( SELECT school_memberships.school_id
   FROM school_memberships
  WHERE ((school_memberships.user_id = ( SELECT auth.uid() AS uid)) AND (school_memberships.status = 'active'::text)))));
create policy tenant_select on public.invoice_items as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.invoices as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.journal_entries as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.journal_lines as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.library_book_copies as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.library_books as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.library_categories as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.library_fines as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.library_loans as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.library_reservations as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.mark_moderation as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.meal_attendance as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.meal_orders as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.meal_plans as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.membership_roles as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.message_attachments as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.message_moderation_actions as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.message_read_receipts as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.message_recipients as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.message_threads as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.messages as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.notification_deliveries as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.notification_preferences as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.payment_allocations as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.payment_methods as permissive for select to authenticated using ((school_id IN ( SELECT school_memberships.school_id
   FROM school_memberships
  WHERE ((school_memberships.user_id = ( SELECT auth.uid() AS uid)) AND (school_memberships.status = 'active'::text)))));
create policy tenant_select on public.payments as permissive for select to authenticated using (private.is_school_member(school_id));
create policy permissions_read_auth on public.permissions as permissive for select to authenticated using (true);
create policy tenant_select on public.portal_access_logs as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.portal_device_tokens as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.portal_notifications as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.portal_preferences as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.promotion_redemptions as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.promotion_rules as permissive for select to authenticated using ((school_id IN ( SELECT school_memberships.school_id
   FROM school_memberships
  WHERE ((school_memberships.user_id = ( SELECT auth.uid() AS uid)) AND (school_memberships.status = 'active'::text)))));
create policy tenant_select on public.purchase_requests as permissive for select to authenticated using ((school_id IN ( SELECT school_memberships.school_id
   FROM school_memberships
  WHERE ((school_memberships.user_id = ( SELECT auth.uid() AS uid)) AND (school_memberships.status = 'active'::text)))));
create policy tenant_select on public.receipts as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.reconciliation_matches as permissive for select to authenticated using ((school_id IN ( SELECT school_memberships.school_id
   FROM school_memberships
  WHERE ((school_memberships.user_id = ( SELECT auth.uid() AS uid)) AND (school_memberships.status = 'active'::text)))));
create policy tenant_select on public.refund_approvals as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.refunds as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.report_card_items as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.report_card_templates as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.report_cards as permissive for select to authenticated using (private.is_school_member(school_id));
create policy role_permissions_read_auth on public.role_permissions as permissive for select to authenticated using (true);
create policy global_role_templates_read on public.roles as permissive for select to authenticated using ((school_id IS NULL));
create policy tenant_select on public.roles as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.school_campuses as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.school_group_memberships as permissive for select to authenticated using ((school_id IN ( SELECT school_memberships.school_id
   FROM school_memberships
  WHERE ((school_memberships.user_id = ( SELECT auth.uid() AS uid)) AND (school_memberships.status = 'active'::text)))));
create policy tenant_select on public.school_memberships as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.school_rooms as permissive for select to authenticated using ((school_id IN ( SELECT school_memberships.school_id
   FROM school_memberships
  WHERE ((school_memberships.user_id = ( SELECT auth.uid() AS uid)) AND (school_memberships.status = 'active'::text)))));
create policy tenant_select on public.school_subscriptions as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.school_websites as permissive for select to authenticated using (private.is_school_member(school_id));
create policy school_select_members on public.schools as permissive for select to authenticated using (private.is_school_member(id));
create policy tenant_select on public.service_incidents as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.staff as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.staff_department_memberships as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.staff_departments as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.staff_documents as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.staff_employment as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.staff_qualifications as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.student_class_assignments as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.student_emergency_contacts as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.student_enrolments as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.student_marks as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.student_results as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.student_transport_assignments as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.students as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.subjects as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.subscription_events as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.subscription_invoices as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.subscription_items as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.subscription_payments as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.suppliers as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.teacher_assignments as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.timetable_entries as permissive for select to authenticated using ((school_id IN ( SELECT school_memberships.school_id
   FROM school_memberships
  WHERE ((school_memberships.user_id = ( SELECT auth.uid() AS uid)) AND (school_memberships.status = 'active'::text)))));
create policy tenant_select on public.timetable_exceptions as permissive for select to authenticated using ((school_id IN ( SELECT school_memberships.school_id
   FROM school_memberships
  WHERE ((school_memberships.user_id = ( SELECT auth.uid() AS uid)) AND (school_memberships.status = 'active'::text)))));
create policy tenant_select on public.timetable_periods as permissive for select to authenticated using ((school_id IN ( SELECT school_memberships.school_id
   FROM school_memberships
  WHERE ((school_memberships.user_id = ( SELECT auth.uid() AS uid)) AND (school_memberships.status = 'active'::text)))));
create policy tenant_select on public.timetables as permissive for select to authenticated using ((school_id IN ( SELECT school_memberships.school_id
   FROM school_memberships
  WHERE ((school_memberships.user_id = ( SELECT auth.uid() AS uid)) AND (school_memberships.status = 'active'::text)))));
create policy tenant_select on public.transport_incidents as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.transport_route_stops as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.transport_routes as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.transport_vehicles as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.trip_attendance as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.trip_permissions as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.trips as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.unallocated_credits as permissive for select to authenticated using ((school_id IN ( SELECT school_memberships.school_id
   FROM school_memberships
  WHERE ((school_memberships.user_id = ( SELECT auth.uid() AS uid)) AND (school_memberships.status = 'active'::text)))));
create policy tenant_select on public.usage_records as permissive for select to authenticated using (private.is_school_member(school_id));
create policy profile_select_self on public.user_profiles as permissive for select to authenticated using ((id = ( SELECT auth.uid() AS uid)));
create policy profile_update_self on public.user_profiles as permissive for update to authenticated using ((id = ( SELECT auth.uid() AS uid))) with check ((id = ( SELECT auth.uid() AS uid)));
create policy tenant_select on public.website_articles as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.website_components as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.website_domains as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.website_events as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.website_form_submissions as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.website_forms as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.website_media as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.website_navigation as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.website_page_versions as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.website_pages as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.website_publications as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.website_reusable_blocks as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.website_sections as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.website_seo_settings as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.website_themes as permissive for select to authenticated using (private.is_school_member(school_id));
create policy tenant_select on public.website_translations as permissive for select to authenticated using (private.is_school_member(school_id));


-- 6. Global role, permission and currency reference seed (no tenant records).
insert into public.roles (school_id,role_key,display_name,description,is_system,status) values
(null,'activity_coordinator','Activity Coordinator','Clubs and trips template',true,'active'),
(null,'admissions_officer','Admissions Officer','Admissions management template',true,'active'),
(null,'boarding_staff','Boarding Staff','Boarding service template',true,'active'),
(null,'bursar','Bursar / Finance','School finance template',true,'active'),
(null,'guardian','Guardian','Verified guardian portal template',true,'active'),
(null,'health_officer','Health Officer','Restricted health access; requires specialist approval',true,'active'),
(null,'librarian','Librarian','Library service template',true,'active'),
(null,'meal_service_staff','Meal Service Staff','Meal service template',true,'active'),
(null,'principal','Principal / Head','Academic and school leadership template',true,'active'),
(null,'privacy_reviewer','Privacy Reviewer','Privacy and governance review template',true,'active'),
(null,'safeguarding_officer','Safeguarding Officer','Restricted safeguarding access; requires specialist approval',true,'active'),
(null,'school_admin','School Administrator','General administration template',true,'active'),
(null,'school_owner','School Owner','Tenant owner template; must be explicitly assigned',true,'active'),
(null,'student','Student','Student portal template',true,'active'),
(null,'teacher','Teacher','Teaching and class-scope template',true,'active'),
(null,'transport_coordinator','Transport Coordinator','Transport service template',true,'active'),
(null,'website_editor','Website Editor','CMS editing template without publish authority',true,'active'),
(null,'website_publisher','Website Publisher','CMS publishing template',true,'active')
on conflict do nothing;
insert into public.permissions(permission_key,description) values
('academics.manage','Manage academic calendars, classes and subjects'),
('activities.manage','Manage clubs, activities and trips'),
('admissions.manage','Manage admissions applications and offers'),
('assessments.manage','Create and configure assessments'),
('attendance.correct','Review and correct submitted attendance'),
('attendance.manage','Record attendance'),
('attendance.view','View attendance within authorized scope'),
('audit.view','Review audit and security events'),
('boarding.manage','Manage boarding assignments'),
('cms.manage','Edit school website and CMS'),
('cms.publish','Approve and publish public school content'),
('communications.moderate','Moderate messages and content'),
('communications.send','Send authorized school communications'),
('documents.manage','Manage document records and access grants'),
('enrolments.manage','Manage enrolments and class placement'),
('finance.accounting.post','Post accounting journals'),
('finance.manage','Manage fees and invoices'),
('finance.payments.verify','Verify payment transactions'),
('finance.refunds.approve','Approve financial refunds'),
('finance.view','View school finance records'),
('guardians.manage','Manage guardian records and relationship verification'),
('health.records.manage','Manage restricted student health information'),
('health.records.view','View restricted student health information'),
('library.manage','Manage library catalog, loans and fines'),
('marks.enter','Enter marks for assigned teaching scope'),
('marks.moderate','Moderate marks and approve changes'),
('meals.manage','Manage meals and meal attendance'),
('platform.billing.manage','Manage XEN SaaS billing'),
('platform.schools.manage','Provision and manage school tenants'),
('platform.support.access','Approved time-bound platform support access'),
('portal.guardian.view_linked','View approved data for linked students, subject to relationship permissions'),
('portal.messages.participate','Participate in authorized message threads'),
('portal.student.view_own','View permitted student-owned portal information'),
('privacy.manage','Manage consent, retention and privacy requests'),
('reports.export','Export authorized reports'),
('results.publish','Approve and publish student results'),
('roles.manage','Manage tenant roles and membership role grants'),
('safeguarding.records.manage','Manage restricted safeguarding cases'),
('safeguarding.records.view','View restricted safeguarding records'),
('school.settings.manage','Manage school settings and campus configuration'),
('students.manage','Create and update student records'),
('students.view','View student records within authorized scope'),
('timetable.manage','Create and publish timetable versions'),
('transport.manage','Manage school transport'),
('users.manage','Invite, suspend and manage school users')
on conflict(permission_key) do nothing;
insert into public.role_permissions(role_id,permission_id)
select r.id,p.id
from public.roles r
join (values
('activity_coordinator','activities.manage'),
('activity_coordinator','students.view'),
('admissions_officer','admissions.manage'),
('admissions_officer','documents.manage'),
('admissions_officer','enrolments.manage'),
('admissions_officer','guardians.manage'),
('admissions_officer','reports.export'),
('admissions_officer','students.manage'),
('admissions_officer','students.view'),
('boarding_staff','boarding.manage'),
('boarding_staff','students.view'),
('bursar','finance.accounting.post'),
('bursar','finance.manage'),
('bursar','finance.payments.verify'),
('bursar','finance.refunds.approve'),
('bursar','finance.view'),
('bursar','reports.export'),
('guardian','portal.guardian.view_linked'),
('guardian','portal.messages.participate'),
('librarian','library.manage'),
('librarian','students.view'),
('meal_service_staff','meals.manage'),
('meal_service_staff','students.view'),
('principal','academics.manage'),
('principal','admissions.manage'),
('principal','assessments.manage'),
('principal','attendance.view'),
('principal','communications.send'),
('principal','enrolments.manage'),
('principal','marks.moderate'),
('principal','reports.export'),
('principal','results.publish'),
('principal','students.view'),
('principal','timetable.manage'),
('privacy_reviewer','audit.view'),
('privacy_reviewer','privacy.manage'),
('privacy_reviewer','reports.export'),
('school_admin','academics.manage'),
('school_admin','activities.manage'),
('school_admin','admissions.manage'),
('school_admin','assessments.manage'),
('school_admin','attendance.correct'),
('school_admin','attendance.manage'),
('school_admin','attendance.view'),
('school_admin','boarding.manage'),
('school_admin','cms.manage'),
('school_admin','cms.publish'),
('school_admin','communications.moderate'),
('school_admin','communications.send'),
('school_admin','documents.manage'),
('school_admin','enrolments.manage'),
('school_admin','finance.accounting.post'),
('school_admin','finance.manage'),
('school_admin','finance.payments.verify'),
('school_admin','finance.refunds.approve'),
('school_admin','finance.view'),
('school_admin','guardians.manage'),
('school_admin','library.manage'),
('school_admin','marks.enter'),
('school_admin','marks.moderate'),
('school_admin','meals.manage'),
('school_admin','privacy.manage'),
('school_admin','reports.export'),
('school_admin','results.publish'),
('school_admin','roles.manage'),
('school_admin','school.settings.manage'),
('school_admin','students.manage'),
('school_admin','students.view'),
('school_admin','timetable.manage'),
('school_admin','transport.manage'),
('school_admin','users.manage'),
('school_owner','academics.manage'),
('school_owner','activities.manage'),
('school_owner','admissions.manage'),
('school_owner','assessments.manage'),
('school_owner','attendance.correct'),
('school_owner','attendance.manage'),
('school_owner','attendance.view'),
('school_owner','audit.view'),
('school_owner','boarding.manage'),
('school_owner','cms.manage'),
('school_owner','cms.publish'),
('school_owner','communications.moderate'),
('school_owner','communications.send'),
('school_owner','documents.manage'),
('school_owner','enrolments.manage'),
('school_owner','finance.accounting.post'),
('school_owner','finance.manage'),
('school_owner','finance.payments.verify'),
('school_owner','finance.refunds.approve'),
('school_owner','finance.view'),
('school_owner','guardians.manage'),
('school_owner','library.manage'),
('school_owner','marks.enter'),
('school_owner','marks.moderate'),
('school_owner','meals.manage'),
('school_owner','platform.billing.manage'),
('school_owner','platform.schools.manage'),
('school_owner','privacy.manage'),
('school_owner','reports.export'),
('school_owner','results.publish'),
('school_owner','roles.manage'),
('school_owner','school.settings.manage'),
('school_owner','students.manage'),
('school_owner','students.view'),
('school_owner','timetable.manage'),
('school_owner','transport.manage'),
('school_owner','users.manage'),
('student','portal.messages.participate'),
('student','portal.student.view_own'),
('teacher','assessments.manage'),
('teacher','attendance.manage'),
('teacher','attendance.view'),
('teacher','communications.send'),
('teacher','marks.enter'),
('teacher','reports.export'),
('teacher','students.view'),
('transport_coordinator','students.view'),
('transport_coordinator','transport.manage'),
('website_editor','cms.manage'),
('website_editor','communications.send'),
('website_publisher','cms.manage'),
('website_publisher','cms.publish')
) rp(role_key,permission_key) on rp.role_key=r.role_key
join public.permissions p on p.permission_key=rp.permission_key
where r.school_id is null on conflict do nothing;
insert into public.currency_definitions(currency_code,currency_name,minor_unit_digits,active) values
('AUD','Australian Dollar',2,true),
('BWP','Botswana Pula',2,true),
('CAD','Canadian Dollar',2,true),
('EUR','Euro',2,true),
('GBP','Pound Sterling',2,true),
('GHS','Ghanaian Cedi',2,true),
('KES','Kenyan Shilling',2,true),
('NGN','Nigerian Naira',2,true),
('USD','United States Dollar',2,true),
('ZAR','South African Rand',2,true),
('ZWG','Zimbabwe Gold',2,true)
on conflict(currency_code) do nothing;

-- 7. Verified school provisioning RPC, using the live catalog definition.
CREATE OR REPLACE FUNCTION public.provision_school_for_current_user(p_legal_name text, p_display_name text, p_slug text, p_country_code text DEFAULT 'ZW'::text, p_currency_code text DEFAULT 'USD'::text, p_timezone text DEFAULT 'Africa/Harare'::text)
 RETURNS TABLE(school_id uuid, school_slug text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_user_id uuid := auth.uid();
  v_school_id uuid;
  v_membership_id uuid;
  v_role_id uuid;
  v_template_role_id uuid;
  v_email_confirmed timestamptz;
begin
  if v_user_id is null then
    raise exception 'Authentication required' using errcode = '28000';
  end if;

  select u.email_confirmed_at into v_email_confirmed
  from auth.users u
  where u.id = v_user_id;

  if v_email_confirmed is null then
    raise exception 'Please verify your email before creating a school' using errcode = '42501';
  end if;

  if p_legal_name is null or length(trim(p_legal_name)) < 2 or length(trim(p_legal_name)) > 160 then
    raise exception 'Legal name must be between 2 and 160 characters' using errcode = '22023';
  end if;
  if p_display_name is null or length(trim(p_display_name)) < 2 or length(trim(p_display_name)) > 100 then
    raise exception 'Display name must be between 2 and 100 characters' using errcode = '22023';
  end if;
  if p_slug is null or p_slug !~ '^[a-z0-9](?:[a-z0-9-]{1,58}[a-z0-9])$' then
    raise exception 'School URL slug must be 3–60 lowercase letters, numbers or hyphens' using errcode = '22023';
  end if;
  if p_country_code is null or p_country_code !~ '^[A-Z]{2}$' then
    raise exception 'Country code must be a two-letter uppercase ISO code' using errcode = '22023';
  end if;
  if p_currency_code is null or p_currency_code !~ '^[A-Z]{3}$' then
    raise exception 'Currency code must be a three-letter uppercase ISO code' using errcode = '22023';
  end if;
  if p_timezone is null or length(trim(p_timezone)) < 3 or length(trim(p_timezone)) > 80 then
    raise exception 'Timezone is invalid' using errcode = '22023';
  end if;

  if exists (
    select 1 from public.school_memberships sm
    where sm.user_id = v_user_id and sm.status = 'active'
  ) then
    -- Multiple schools are allowed; this is intentionally not a duplicate guard.
    null;
  end if;

  insert into public.schools(slug,legal_name,display_name,country_code,default_currency,timezone,status)
  values (p_slug,trim(p_legal_name),trim(p_display_name),p_country_code,p_currency_code,trim(p_timezone),'onboarding')
  returning id into v_school_id;

  insert into public.school_memberships(school_id,user_id,status,joined_at)
  values (v_school_id,v_user_id,'active',now())
  returning id into v_membership_id;

  select r.id into v_template_role_id
  from public.roles r
  where r.school_id is null and r.role_key = 'school_admin' and r.status = 'active'
  limit 1;

  if v_template_role_id is null then
    raise exception 'School administrator role template is not configured' using errcode = '55000';
  end if;

  insert into public.roles(school_id,role_key,display_name,description,is_system,status)
  values (v_school_id,'school_owner','School Owner','Initial verified school owner; school-scoped administrator permissions.',true,'active')
  returning id into v_role_id;

  insert into public.role_permissions(role_id,permission_id)
  select v_role_id,rp.permission_id
  from public.role_permissions rp
  where rp.role_id = v_template_role_id;

  insert into public.membership_roles(school_id,membership_id,role_id,granted_by,valid_from)
  values (v_school_id,v_membership_id,v_role_id,v_user_id,now());

  return query select v_school_id,p_slug;
end;
$function$;
REVOKE ALL ON FUNCTION public.provision_school_for_current_user(text,text,text,text,text,text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.provision_school_for_current_user(text,text,text,text,text,text) TO authenticated;

-- 8. Phase 2 permission-aware people policies and restricted staff-employment columns.
-- Phase 2 production authorization and people-record write policies.
create or replace function private.has_school_permission(p_school_id uuid,p_permission_key text)
returns boolean language sql stable security definer set search_path = ''
as $function$
select (select auth.uid()) is not null and exists(
 select 1 from public.school_memberships sm
 join public.membership_roles mr on mr.membership_id=sm.id and mr.school_id=sm.school_id
 join public.roles r on r.id=mr.role_id and (r.school_id is null or r.school_id=sm.school_id)
 join public.role_permissions rp on rp.role_id=r.id
 join public.permissions p on p.id=rp.permission_id
 where sm.school_id=p_school_id and sm.user_id=(select auth.uid()) and sm.status='active'
 and mr.valid_from<=now() and (mr.valid_until is null or mr.valid_until>now())
 and r.status='active' and p.permission_key=p_permission_key
);
$function$;
revoke all on function private.has_school_permission(uuid,text) from public,anon;
grant usage on schema private to authenticated;
grant execute on function private.has_school_permission(uuid,text) to authenticated;

insert into public.permissions(permission_key,description)
select v.permission_key,v.description from (values
 ('staff.view','View staff directory and non-restricted employment details'),
 ('staff.manage','Create, update and deactivate staff records and employment details')
) v(permission_key,description)
where not exists(select 1 from public.permissions p where p.permission_key=v.permission_key);
insert into public.role_permissions(role_id,permission_id)
select r.id,p.id from public.roles r join public.permissions p on p.permission_key in ('staff.view','staff.manage')
where r.role_key in ('school_owner','school_admin') and r.status='active'
and not exists(select 1 from public.role_permissions rp where rp.role_id=r.id and rp.permission_id=p.id);

drop policy if exists tenant_select on public.students;
create policy students_view_permission on public.students for select to authenticated using(private.has_school_permission(school_id,'students.view'));
drop policy if exists tenant_select on public.guardians;
create policy guardians_manage_read on public.guardians for select to authenticated using(private.has_school_permission(school_id,'guardians.manage'));
drop policy if exists tenant_select on public.guardian_student_links;
create policy guardian_links_manage_read on public.guardian_student_links for select to authenticated using(private.has_school_permission(school_id,'guardians.manage'));
drop policy if exists tenant_select on public.staff;
create policy staff_view_permission on public.staff for select to authenticated using(private.has_school_permission(school_id,'staff.view'));
drop policy if exists tenant_select on public.staff_employment;
create policy staff_employment_view_permission on public.staff_employment for select to authenticated using(private.has_school_permission(school_id,'staff.view'));
drop policy if exists tenant_select on public.student_enrolments;
create policy enrolments_view_permission on public.student_enrolments for select to authenticated using(private.has_school_permission(school_id,'students.view'));

create policy students_insert_permission on public.students for insert to authenticated with check(private.has_school_permission(school_id,'students.manage'));
create policy students_update_permission on public.students for update to authenticated using(private.has_school_permission(school_id,'students.manage')) with check(private.has_school_permission(school_id,'students.manage'));
create policy guardians_insert_permission on public.guardians for insert to authenticated with check(private.has_school_permission(school_id,'guardians.manage'));
create policy guardians_update_permission on public.guardians for update to authenticated using(private.has_school_permission(school_id,'guardians.manage')) with check(private.has_school_permission(school_id,'guardians.manage'));

create policy guardian_links_insert_permission on public.guardian_student_links for insert to authenticated with check(
 private.has_school_permission(school_id,'guardians.manage')
 and exists(select 1 from public.guardians g where g.id=guardian_id and g.school_id=school_id)
 and exists(select 1 from public.students s where s.id=student_id and s.school_id=school_id));
create policy guardian_links_update_permission on public.guardian_student_links for update to authenticated using(private.has_school_permission(school_id,'guardians.manage')) with check(
 private.has_school_permission(school_id,'guardians.manage')
 and exists(select 1 from public.guardians g where g.id=guardian_id and g.school_id=school_id)
 and exists(select 1 from public.students s where s.id=student_id and s.school_id=school_id));

create policy staff_insert_permission on public.staff for insert to authenticated with check(private.has_school_permission(school_id,'staff.manage'));
create policy staff_update_permission on public.staff for update to authenticated using(private.has_school_permission(school_id,'staff.manage')) with check(private.has_school_permission(school_id,'staff.manage'));
create policy staff_employment_insert_permission on public.staff_employment for insert to authenticated with check(
 private.has_school_permission(school_id,'staff.manage')
 and exists(select 1 from public.staff s where s.id=staff_id and s.school_id=school_id));
create policy staff_employment_update_permission on public.staff_employment for update to authenticated using(private.has_school_permission(school_id,'staff.manage')) with check(
 private.has_school_permission(school_id,'staff.manage')
 and exists(select 1 from public.staff s where s.id=staff_id and s.school_id=school_id));

create policy enrolments_insert_permission on public.student_enrolments for insert to authenticated with check(
 private.has_school_permission(school_id,'enrolments.manage')
 and exists(select 1 from public.students s where s.id=student_id and s.school_id=school_id));
create policy enrolments_update_permission on public.student_enrolments for update to authenticated using(private.has_school_permission(school_id,'enrolments.manage')) with check(
 private.has_school_permission(school_id,'enrolments.manage')
 and exists(select 1 from public.students s where s.id=student_id and s.school_id=school_id));

revoke select on public.staff_employment from anon,authenticated;
grant select(id,school_id,staff_id,department_id,job_title,supervisor_staff_id,start_date,end_date,employment_type,created_at)
on public.staff_employment to authenticated;


-- 9. Correct outer-table qualification in school-scoped relationship checks.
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


-- 10. Current generated school/student identifiers and immutable school assignment.
-- XEN SCHOOL MANAGEMENT: generated school identifiers and student numbers.
-- This file records the live database migration already applied to the production project.
-- School UUID primary keys remain unchanged; school_code is the human-readable identifier.

create sequence if not exists public.school_code_seq;

alter table public.schools add column if not exists school_code text;

update public.schools
set school_code = 'XEN-SCH-' || lpad(nextval('public.school_code_seq')::text, 6, '0')
where school_code is null;

alter table public.schools alter column school_code set not null;

create unique index if not exists schools_school_code_uidx
  on public.schools (school_code);

create or replace function public.assign_school_code()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    new.school_code := 'XEN-SCH-' || lpad(nextval('public.school_code_seq')::text, 6, '0');
  elsif new.school_code is distinct from old.school_code then
    raise exception 'School ID is immutable';
  end if;
  return new;
end;
$$;

drop trigger if exists schools_assign_school_code on public.schools;
create trigger schools_assign_school_code
before insert or update of school_code on public.schools
for each row execute function public.assign_school_code();

create table if not exists private.school_student_counters (
  school_id uuid primary key references public.schools(id) on delete cascade,
  last_value bigint not null default 0 check (last_value >= 0)
);
alter table private.school_student_counters enable row level security;
revoke all on private.school_student_counters from public, anon, authenticated;

insert into private.school_student_counters (school_id, last_value)
select s.id,
       coalesce(max(nullif(regexp_replace(st.student_number, '^.*-STU-', ''), '')::bigint), 0)
from public.schools s
left join public.students st on st.school_id = s.id
where st.student_number ~ (s.school_code || '-STU-[0-9]+$')
group by s.id
on conflict (school_id) do update
set last_value = greatest(private.school_student_counters.last_value, excluded.last_value);

create or replace function public.assign_student_number()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_school_code text;
  v_next bigint;
begin
  select school_code into v_school_code
  from public.schools
  where id = new.school_id;

  if v_school_code is null then
    raise exception 'A valid school is required to generate the student number';
  end if;

  insert into private.school_student_counters (school_id, last_value)
  values (new.school_id, 1)
  on conflict (school_id) do update
    set last_value = private.school_student_counters.last_value + 1
  returning last_value into v_next;

  new.student_number := v_school_code || '-STU-' || lpad(v_next::text, 6, '0');
  return new;
end;
$$;

revoke all on function public.assign_student_number() from public, anon, authenticated;

drop trigger if exists students_assign_student_number on public.students;
create trigger students_assign_student_number
before insert on public.students
for each row execute function public.assign_student_number();

create or replace function private.prevent_school_reassignment()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if new.school_id is distinct from old.school_id then
    raise exception 'school_id is immutable; records cannot be reassigned between schools'
      using errcode = '42501';
  end if;
  return new;
end;
$$;

revoke all on function private.prevent_school_reassignment() from public, anon, authenticated;

do $$
declare
  t text;
begin
  foreach t in array array[
    'students','guardians','guardian_student_links','staff','staff_employment'
  ] loop
    execute format('drop trigger if exists prevent_school_reassignment on public.%I', t);
    execute format(
      'create trigger prevent_school_reassignment before update of school_id on public.%I for each row execute function private.prevent_school_reassignment()',
      t
    );
  end loop;
end;
$$;


-- Ensure the generated identifier sequence inherits the same public API-role privileges.
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated, service_role;
