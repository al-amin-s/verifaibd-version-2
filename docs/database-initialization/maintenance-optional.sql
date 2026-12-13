-- Separate opt-in after validation and approval for financial recovery jobs.
BEGIN;
DO $guard$
BEGIN
 IF current_user<>'postgres' OR session_user<>'postgres' OR (SELECT count(*) FROM verifai_init.baseline_v411)<>43 OR NOT EXISTS
 (SELECT FROM pg_available_extensions WHERE name='pg_cron')
 THEN RAISE EXCEPTION 'Complete installation and pg_cron availability required'; END IF;
END;
$guard$;
CREATE EXTENSION IF NOT EXISTS pg_cron;
DO $jobs$
DECLARE fn text;
BEGIN
 FOREACH fn IN ARRAY ARRAY['recover_agent_verifications','reconcile_verifications','expire_agent_runs','mcp_cleanup'] LOOP
   IF EXISTS(SELECT FROM cron.job WHERE jobname='verifai_'||fn OR command ILIKE '%'||fn||'(%')
     THEN RAISE EXCEPTION 'Review existing job for %',fn; END IF;
   PERFORM cron.schedule('verifai_'||fn,'*/5 * * * *',format('SELECT public.%I()',fn));
 END LOOP;
END;
$jobs$;
SELECT jobname,schedule,active FROM cron.job WHERE jobname LIKE 'verifai%';
COMMIT;
