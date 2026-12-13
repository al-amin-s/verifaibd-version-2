BEGIN READ ONLY;
SET LOCAL search_path=pg_catalog,public,pg_temp;
DO $checks$
DECLARE client text;
BEGIN
 FOREACH client IN ARRAY ARRAY['anon','authenticated'] LOOP
   IF EXISTS(SELECT FROM pg_proc p WHERE p.pronamespace='public'::regnamespace AND p.prosecdef
    AND (p.proowner<>'postgres'::regrole OR NOT coalesce('search_path=pg_catalog, pg_temp'=ANY(p.proconfig),false)
    OR (p.proname NOT IN ('is_admin','increment_community_support') AND has_function_privilege(client,p.oid,'EXECUTE'))))
   OR has_column_privilege(client,'public.profiles','role','UPDATE')
   OR has_column_privilege(client,'public.profiles','is_admin','UPDATE')
   OR has_table_privilege(client,'public.profiles','INSERT')
   OR has_function_privilege(client,'public.prevent_role_change()','EXECUTE')
   OR has_function_privilege(client,'public.reserve_credits(uuid,integer,text)','EXECUTE')
   OR has_function_privilege(client,'public.mcp_actor(uuid,uuid,uuid)','EXECUTE')
   OR has_function_privilege(client,'public.recover_agent_verifications()','EXECUTE')
   OR has_table_privilege(client,'public.verification_receipts','SELECT')
   OR has_table_privilege(client,'public.mcp_audit','SELECT')
   OR has_function_privilege(client,'public.credit_balance(uuid)','EXECUTE')
   OR pg_has_role(client,'verifai_gateway','MEMBER')
   OR EXISTS(SELECT FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
      WHERE n.nspname='public' AND c.relkind='r' AND
      (NOT c.relrowsecurity OR
       (c.relname ~ '^(credit_|verification_|agent_|mcp_|admin_assignment_)'
        AND has_table_privilege(client,c.oid,'INSERT,UPDATE,DELETE,TRUNCATE')))) THEN
     RAISE EXCEPTION 'Unsafe grants or missing RLS for %', client;
   END IF;
 END LOOP;
 IF EXISTS(SELECT FROM pg_proc p WHERE p.pronamespace='public'::regnamespace AND p.prosecdef AND
    (has_function_privilege('verifai_audit',p.oid,'EXECUTE')
    OR has_function_privilege('verifai_gateway',p.oid,'EXECUTE') IS DISTINCT FROM (p.proname IN ('mcp_actor','mcp_cleanup'))
    OR has_function_privilege('service_role',p.oid,'EXECUTE') IS DISTINCT FROM
    (p.prorettype<>'trigger'::regtype AND p.proname NOT IN ('reserve_credits','consume_credits','refund_credits','mcp_actor','mcp_cleanup'))))
 OR EXISTS(SELECT FROM pg_roles WHERE rolname IN ('verifai_gateway','verifai_audit','anon','authenticated')
   AND (rolsuper OR rolcreaterole OR rolcreatedb OR rolbypassrls OR has_schema_privilege(oid,'public','CREATE')
    OR pg_has_role(oid,'service_role','MEMBER') OR pg_has_role(oid,'postgres','MEMBER')))
 OR EXISTS(SELECT FROM pg_auth_members WHERE roleid='verifai_gateway'::regrole AND member<>'postgres'::regrole)
 OR EXISTS(SELECT FROM pg_class c WHERE c.relnamespace='public'::regnamespace AND c.relkind='r'
    AND (has_table_privilege('anon',c.oid,'TRUNCATE,TRIGGER') OR has_table_privilege('authenticated',c.oid,'TRUNCATE,TRIGGER')))
 OR has_table_privilege('service_role','public.mcp_servers','SELECT')
 OR NOT has_column_privilege('verifai_gateway','public.mcp_executions','state','UPDATE')
 OR has_column_privilege('verifai_gateway','public.mcp_executions','user_id','UPDATE')
 OR EXISTS(SELECT FROM pg_trigger WHERE tgname='on_owner_confirmed')
    OR EXISTS(SELECT FROM pg_roles WHERE rolname='verifai_gateway' AND (rolcanlogin OR rolbypassrls OR rolsuper))
 THEN RAISE EXCEPTION 'Unexpected promotion trigger or gateway privilege'; END IF;
END;
$checks$;
SELECT tablename,policyname,roles,cmd FROM pg_policies WHERE schemaname IN ('public','storage') ORDER BY 1,2;
ROLLBACK;
