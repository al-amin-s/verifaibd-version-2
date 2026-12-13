-- Read only. For the SQL Editor select the audit role if available.
BEGIN READ ONLY;
SET LOCAL statement_timeout = '15s';
SELECT jsonb_build_object(
 'database',current_database(),'role',current_user,'session',session_user,
 'version',current_setting('server_version'),'read_only',current_setting('transaction_read_only'),
 'server_leg_tls',(SELECT ssl FROM pg_stat_ssl WHERE pid=pg_backend_pid()),
 'audit_usage',has_schema_privilege('verifai_audit','public','USAGE'),
 'audit_create',has_schema_privilege('verifai_audit','public','CREATE'),
 'roles',(SELECT jsonb_agg(jsonb_build_array(rolname,rolcanlogin,rolsuper,rolcreatedb,rolcreaterole,rolbypassrls,rolreplication)) FROM pg_roles),
 'memberships',(SELECT jsonb_agg(jsonb_build_array(pg_get_userbyid(member),pg_get_userbyid(roleid),admin_option)) FROM pg_auth_members),
 'schemas',(SELECT jsonb_agg(nspname) FROM pg_namespace WHERE nspname !~ '^pg_'),
 'relations',(SELECT jsonb_agg(jsonb_build_array(nspname,relname,relkind,relrowsecurity,relforcerowsecurity,pg_get_userbyid(relowner),relacl)) FROM pg_class JOIN pg_namespace n ON n.oid=relnamespace WHERE nspname !~ '^pg_' AND nspname <> 'information_schema' AND relkind IN ('r','p','f','v','m','S')),
 'columns',(SELECT jsonb_agg(jsonb_build_array(table_schema,table_name,column_name,data_type)) FROM information_schema.columns WHERE table_schema IN ('public','drizzle','supabase_migrations')),
 'grants',(SELECT jsonb_agg(jsonb_build_array(table_schema,table_name,grantee,privilege_type)) FROM information_schema.table_privileges WHERE table_schema IN ('public','storage','drizzle','supabase_migrations')),
 'policies',(SELECT jsonb_agg(jsonb_build_array(schemaname,tablename,policyname,roles,cmd,permissive,md5(coalesce(qual,'')||'/'||coalesce(with_check,'')))) FROM pg_policies),
 'triggers',(SELECT jsonb_agg(jsonb_build_array(tgrelid::regclass::text,tgname,tgfoid::regprocedure::text,tgenabled)) FROM pg_trigger WHERE NOT tgisinternal),
 'functions',(SELECT jsonb_agg(jsonb_build_array(nspname,p.oid::regprocedure::text,prosecdef,proacl,pg_get_userbyid(proowner),has_function_privilege('verifai_audit',p.oid,'EXECUTE'))) FROM pg_proc p JOIN pg_namespace n ON n.oid=pronamespace WHERE nspname NOT IN ('pg_catalog','information_schema')),
 'ledger_candidates',(SELECT jsonb_agg(oid::regclass::text) FROM pg_class WHERE relname ILIKE '%migration%' AND relkind IN ('r','p')),
 'extensions',(SELECT jsonb_agg(jsonb_build_array(name,installed_version,default_version)) FROM pg_available_extensions WHERE installed_version IS NOT NULL OR name IN ('pgcrypto','vector','pg_cron','pg_net'))
) AS preflight;
ROLLBACK;
