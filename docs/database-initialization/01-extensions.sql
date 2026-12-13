-- Only after approval on project sikrksokimfhnocfamqe. Never run against an existing installation.
BEGIN;
SET LOCAL lock_timeout='5s';
SELECT pg_advisory_xact_lock(4120042);
DO $guard$
BEGIN
 IF current_database()<>'postgres' OR current_user<>'postgres'
 OR session_user<>'postgres' OR NOT EXISTS(SELECT FROM pg_attribute WHERE attrelid='storage.objects'::regclass AND attname='owner_id' AND NOT attisdropped)
 OR to_regclass('auth.users') IS NULL OR to_regclass('storage.objects') IS NULL
 OR EXISTS (SELECT FROM pg_namespace WHERE nspname='verifai_init')
 OR EXISTS (SELECT FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
   WHERE (nspname IN ('public','drizzle','supabase_migrations') OR relname IN ('schema_migrations','__drizzle_migrations') AND nspname NOT IN ('auth','storage'))
   AND relkind IN ('r','p','v','m','f','S'))
 OR EXISTS (SELECT FROM pg_proc WHERE pronamespace='public'::regnamespace)
 OR EXISTS (SELECT FROM pg_roles WHERE rolname='verifai_gateway')
 OR EXISTS (SELECT FROM auth.users)
 OR EXISTS (SELECT FROM pg_namespace WHERE nspname='public' AND has_schema_privilege('authenticated',oid,'CREATE'))
 OR EXISTS (SELECT FROM pg_namespace WHERE nspname='public' AND has_schema_privilege('anon',oid,'CREATE'))
 OR EXISTS (SELECT FROM pg_trigger WHERE tgrelid='auth.users'::regclass AND NOT tgisinternal AND tgname IN ('on_auth_user_created','on_owner_confirmed'))
 OR EXISTS (SELECT FROM storage.buckets WHERE id IN ('uploads','presentations','team-avatars'))
 OR EXISTS (SELECT FROM pg_policies WHERE schemaname='storage' AND tablename='objects')
 THEN RAISE EXCEPTION 'Not a reviewed fresh target. Stop and reconcile'; END IF;
 IF NOT EXISTS(SELECT FROM pg_available_extensions WHERE name='pgcrypto') THEN
  RAISE EXCEPTION 'pgcrypto unavailable';
 END IF;
END;
$guard$;
CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;
CREATE SCHEMA verifai_init;
REVOKE ALL ON SCHEMA verifai_init FROM PUBLIC,anon,authenticated,service_role;
CREATE TABLE verifai_init.baseline_v411 (
 position int PRIMARY KEY CHECK(position BETWEEN 1 AND 43),
 source text UNIQUE NOT NULL, checksum text UNIQUE NOT NULL,
 applied_at timestamptz NOT NULL DEFAULT now()
);
REVOKE ALL ON verifai_init.baseline_v411 FROM PUBLIC,anon,authenticated,service_role;
SELECT extname,extversion FROM pg_extension WHERE extname='pgcrypto';
COMMIT;
