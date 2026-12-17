-- Kinatwe SACCO backend schema scaffold
-- STATUS: PREPARATION ONLY. Kinatwe SACCO is not yet registered.
-- Do not run this against a production database or collect member/financial data
-- until legal registration, governance approval, privacy review and operating
-- permissions are confirmed. This file intentionally grants no client access.
--
-- After approval, deploy through a reviewed migration and add narrowly scoped
-- RLS policies plus server-side workflows. Never expose the Supabase service
-- role key in browser code or commit secrets to GitHub.

create extension if not exists pgcrypto;

create table if not exists public.member_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  phone text,
  member_number text unique,
  membership_status text not null default 'pending'
    check (membership_status in ('pending', 'active', 'suspended', 'closed')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.member_roles (
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('member', 'administrator', 'treasurer', 'loan_officer', 'auditor')),
  granted_by uuid references auth.users(id),
  granted_at timestamptz not null default now(),
  primary key (user_id, role)
);

-- Financial records are append-oriented. Do not allow members to edit posted
-- records directly; future posting/reversal must be performed by audited,
-- server-side functions with dual authorization.
create table if not exists public.savings_ledger (
  id uuid primary key default gen_random_uuid(),
  member_user_id uuid not null references auth.users(id),
  entry_type text not null check (entry_type in ('deposit', 'withdrawal', 'adjustment')),
  amount numeric(14,2) not null check (amount > 0),
  status text not null default 'pending'
    check (status in ('pending', 'posted', 'rejected', 'reversed')),
  reference_code text unique,
  description text,
  created_by uuid references auth.users(id),
  approved_by uuid references auth.users(id),
  approved_at timestamptz,
  created_at timestamptz not null default now(),
  check (approved_by is null or approved_by <> created_by)
);

create table if not exists public.loan_applications (
  id uuid primary key default gen_random_uuid(),
  member_user_id uuid not null references auth.users(id),
  amount_requested numeric(14,2) not null check (amount_requested > 0),
  purpose text not null,
  term_months integer not null check (term_months between 1 and 120),
  status text not null default 'draft'
    check (status in ('draft', 'submitted', 'under_review', 'approved', 'declined', 'cancelled', 'disbursed', 'closed')),
  reviewed_by uuid references auth.users(id),
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.loan_repayments (
  id uuid primary key default gen_random_uuid(),
  loan_application_id uuid not null references public.loan_applications(id),
  amount numeric(14,2) not null check (amount > 0),
  status text not null default 'pending'
    check (status in ('pending', 'posted', 'rejected', 'reversed')),
  reference_code text unique,
  received_by uuid references auth.users(id),
  approved_by uuid references auth.users(id),
  approved_at timestamptz,
  created_at timestamptz not null default now(),
  check (approved_by is null or approved_by <> received_by)
);

create table if not exists public.announcements (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  body text not null,
  published boolean not null default false,
  published_at timestamptz,
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);

create table if not exists public.audit_log (
  id bigint generated always as identity primary key,
  actor_user_id uuid references auth.users(id),
  action text not null,
  table_name text not null,
  record_id text,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

-- Default-deny posture. RLS is enabled and client roles receive no table
-- privileges. No client policies are defined in this preparation scaffold.
alter table public.member_profiles enable row level security;
alter table public.member_roles enable row level security;
alter table public.savings_ledger enable row level security;
alter table public.loan_applications enable row level security;
alter table public.loan_repayments enable row level security;
alter table public.announcements enable row level security;
alter table public.audit_log enable row level security;

revoke all on public.member_profiles from anon, authenticated;
revoke all on public.member_roles from anon, authenticated;
revoke all on public.savings_ledger from anon, authenticated;
revoke all on public.loan_applications from anon, authenticated;
revoke all on public.loan_repayments from anon, authenticated;
revoke all on public.announcements from anon, authenticated;
revoke all on public.audit_log from anon, authenticated;
