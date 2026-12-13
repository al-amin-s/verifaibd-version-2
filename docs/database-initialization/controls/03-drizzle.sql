-- Only trusted procedure owners may mutate monetary records.
REVOKE INSERT,UPDATE,DELETE,TRUNCATE ON public.credit_ledger,public.org_ledger,public.credit_allocations,public.credit_draws FROM PUBLIC,anon,authenticated,service_role;
REVOKE EXECUTE ON FUNCTION public.credit_ledger_allocate(),public.reserve_credits(uuid,int,text),public.consume_credits(text,text),public.refund_credits(text) FROM PUBLIC,anon,authenticated,service_role;
REVOKE INSERT, UPDATE, DELETE, TRUNCATE ON public.profiles FROM service_role;
GRANT UPDATE(display_name, full_name, organization) ON public.profiles TO service_role;
REVOKE ALL ON public.org_members,public.org_teams,public.org_ledger FROM PUBLIC,anon,authenticated;
REVOKE EXECUTE ON FUNCTION public.credit_breakdown(uuid) FROM PUBLIC,anon,authenticated;
