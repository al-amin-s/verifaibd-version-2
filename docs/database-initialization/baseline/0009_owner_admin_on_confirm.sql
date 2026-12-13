DROP POLICY IF EXISTS "users can insert own profile" ON public.profiles;
-- Never infer privilege from email confirmation. Fresh installs only.
DROP TRIGGER IF EXISTS on_owner_confirmed ON auth.users;
DROP FUNCTION IF EXISTS public.grant_owner_admin();
REVOKE EXECUTE ON FUNCTION public.credit_balance(uuid) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.credit_balance(uuid) TO service_role;
CREATE TABLE public.admin_assignment_audit (
  event_id bigint generated always as identity primary key,
  subject uuid NOT NULL, actor name NOT NULL DEFAULT session_user,
  reason text NOT NULL CHECK (length(btrim(reason)) >= 8),
  assigned_at timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE public.admin_assignment_audit ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.admin_assignment_audit FROM PUBLIC, anon, authenticated, service_role;

-- Profiles originate in the auth trigger. Table-level grants would override column revokes.
REVOKE ALL ON public.profiles FROM PUBLIC, anon, authenticated;
GRANT SELECT, UPDATE(display_name,full_name,organization) ON public.profiles TO authenticated;
REVOKE INSERT, UPDATE, DELETE, TRUNCATE ON public.credit_ledger FROM PUBLIC, anon, authenticated;
REVOKE ALL ON public.credit_allocations,public.credit_draws,public.account_flags,
  public.verification_receipts,public.consent_records,public.api_usage FROM PUBLIC, anon, authenticated;
