REVOKE INSERT,UPDATE,DELETE,TRUNCATE ON public.verification_jobs FROM PUBLIC,anon,authenticated,service_role;
REVOKE EXECUTE ON FUNCTION public.settle_verified_receipt() FROM service_role;
