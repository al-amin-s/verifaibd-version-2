-- OPTIONAL, outside initialization. Run as postgres only after separate approval.
BEGIN;
DO $bootstrap$
DECLARE
  subject_id uuid := NULL; -- replace NULL with a verified UUID literal
  ticket text := NULL; -- replace NULL with an approved change reference
BEGIN
  IF current_user <> 'postgres' OR session_user <> 'postgres' OR subject_id IS NULL
     OR NULLIF(current_setting('request.jwt.claims',true),'') IS NOT NULL
     OR coalesce(ticket,'') !~ '^[A-Za-z0-9][A-Za-z0-9_./-]{7,127}$' THEN
    RAISE EXCEPTION 'Explicit operator, subject UUID and approval reference required';
  END IF;
  LOCK TABLE public.admin_assignment_audit IN EXCLUSIVE MODE;
  LOCK TABLE public.profiles IN SHARE ROW EXCLUSIVE MODE;
  IF EXISTS(SELECT FROM public.admin_assignment_audit)
     OR EXISTS(SELECT FROM public.profiles WHERE is_admin OR role='admin') THEN
    RAISE EXCEPTION 'Bootstrap already completed';
  END IF;
  PERFORM 1 FROM auth.users WHERE id=subject_id AND nullif(btrim(email),'') IS NOT NULL AND email_confirmed_at IS NOT NULL
      AND deleted_at IS NULL AND NOT coalesce(is_anonymous,false) FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Verified account required'; END IF;
  PERFORM set_config('verifai.bootstrap_user',subject_id::text,true);
  UPDATE public.profiles SET is_admin=true WHERE id=subject_id AND NOT coalesce(is_admin,false);
  IF NOT FOUND THEN RAISE EXCEPTION 'Missing or already privileged profile'; END IF;
  INSERT INTO public.admin_assignment_audit(subject,reason) VALUES(subject_id,ticket);
END;
$bootstrap$;
COMMIT;
