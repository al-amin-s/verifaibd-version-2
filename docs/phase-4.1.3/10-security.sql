-- Review only. Apply once after verified v411 stage 09, before opening traffic.
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
DO $$
BEGIN
 IF current_user <> 'postgres' OR session_user <> 'postgres' OR current_database() <> 'postgres'
    OR to_regclass('supabase_migrations.schema_migrations') IS NOT NULL
    OR to_regclass('drizzle.__drizzle_migrations') IS NOT NULL
    OR (SELECT count(*) FROM verifai_init.baseline_v411) <> 43 OR
    (SELECT count(*) FROM verifai_init.storage_v411) <> 3 THEN
   RAISE EXCEPTION 'INCOMPLETE_BASELINE';
 END IF;
END $$;

-- SELECT policies do not recurse into UPDATE. Keep all protected comparisons.
ALTER POLICY "users can update own profile" ON public.profiles WITH CHECK (
 auth.uid() = id
 AND role = (SELECT p.role FROM public.profiles p WHERE p.id = auth.uid())
 AND is_admin = (SELECT p.is_admin FROM public.profiles p WHERE p.id = auth.uid())
 AND email IS NOT DISTINCT FROM (SELECT p.email FROM public.profiles p WHERE p.id = auth.uid())
);
CREATE POLICY signed_post_owner ON public.community_posts AS RESTRICTIVE
 FOR INSERT TO authenticated WITH CHECK (user_id = auth.uid() AND user_id IS NOT NULL);
REVOKE UPDATE ON public.community_posts FROM service_role;
REVOKE UPDATE(support_count) ON public.community_posts FROM service_role;
CREATE OR REPLACE FUNCTION public.prevent_community_post_tampering() RETURNS trigger
 LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
 IF OLD.user_id IS NOT NULL AND NEW.user_id IS NULL
    AND to_jsonb(NEW)-'user_id'=to_jsonb(OLD)-'user_id'
    AND NOT EXISTS (SELECT FROM auth.users WHERE id=OLD.user_id) THEN RETURN NEW; END IF;
 IF to_jsonb(NEW)-'support_count' IS DISTINCT FROM to_jsonb(OLD)-'support_count'
    OR NEW.support_count IS DISTINCT FROM OLD.support_count+1 THEN
   RAISE EXCEPTION 'INVALID_POST_CHANGE';
 END IF;
 RETURN NEW;
END $$;

CREATE TABLE verifai_init.community_votes (
 post uuid REFERENCES public.community_posts ON DELETE CASCADE,
 voter uuid REFERENCES auth.users ON DELETE CASCADE,
 PRIMARY KEY(post,voter)
);
ALTER TABLE verifai_init.community_votes ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON verifai_init.community_votes FROM PUBLIC,anon,authenticated,service_role,verifai_gateway;
CREATE OR REPLACE FUNCTION public.increment_community_support(post_id uuid) RETURNS integer
 LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
DECLARE actor uuid:=auth.uid(); n integer;
BEGIN
 IF actor IS NULL THEN RAISE insufficient_privilege; END IF;
 SELECT support_count INTO n FROM public.community_posts WHERE id=post_id FOR UPDATE;
 IF NOT FOUND THEN RETURN NULL; END IF;
 INSERT INTO verifai_init.community_votes VALUES(post_id,actor) ON CONFLICT DO NOTHING;
 IF FOUND THEN
   UPDATE public.community_posts SET support_count=support_count+1 WHERE id=post_id RETURNING support_count INTO n;
 END IF;
 RETURN n;
END $$;
REVOKE ALL ON FUNCTION public.increment_community_support(uuid) FROM PUBLIC,anon,service_role,verifai_gateway;
GRANT EXECUTE ON FUNCTION public.increment_community_support(uuid) TO authenticated;

CREATE FUNCTION verifai_init.check_purchase() RETURNS trigger
 LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
 IF NEW.reason='purchase' AND NOT EXISTS (
   SELECT FROM public.org_ledger WHERE idempotency_key=NEW.idempotency_key AND reason='purchase'
     AND actor_id=NEW.actor_id AND team_id=NEW.team_id AND delta=NEW.delta
 ) THEN
   PERFORM 1 FROM public.org_members WHERE team_id=NEW.team_id AND user_id=NEW.actor_id FOR KEY SHARE;
   IF NOT FOUND THEN RAISE insufficient_privilege; END IF;
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER purchase_member BEFORE INSERT ON public.org_ledger
 FOR EACH ROW EXECUTE FUNCTION verifai_init.check_purchase();

CREATE FUNCTION verifai_init.check_receipt() RETURNS trigger
 LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
 IF NEW.reservation_key LIKE 'agent:%' OR EXISTS (
   SELECT FROM public.agent_verifications WHERE approval_id=NEW.consent_id OR reservation=NEW.reservation_key
 ) THEN
   IF NOT EXISTS (SELECT FROM public.agent_verifications WHERE approval_id=NEW.consent_id
     AND reservation IS NOT DISTINCT FROM NEW.reservation_key AND user_id=NEW.user_id
     AND hash=NEW.media_sha256 AND state='processing') THEN
     RAISE EXCEPTION 'INVALID_APPROVAL';
   END IF;
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER require_agent_consent BEFORE INSERT ON public.verification_receipts
 FOR EACH ROW EXECUTE FUNCTION verifai_init.check_receipt();

CREATE FUNCTION verifai_init.check_execution() RETURNS trigger
 LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
DECLARE flags jsonb;
BEGIN
 IF NEW.sealed IS NOT NULL THEN RAISE insufficient_privilege; END IF;
 IF OLD.state='pending' AND NEW.state='running' THEN
   flags:=public.mcp_actor(OLD.user_id,OLD.conversation_id,OLD.run_id);
   IF NEW.approval_id IS NOT NULL AND NEW.approved_at IS NOT NULL
      AND NEW.started_at IS NOT NULL AND NEW.finished_at IS NULL AND NEW.decision='allowed'
      AND OLD.expires>clock_timestamp() AND OLD.sealed IS NOT NULL
      AND flags @> '{"active":true,"linked":true}' AND EXISTS (
        SELECT FROM public.mcp_tools t JOIN public.mcp_servers s ON s.id=t.server_id
        WHERE t.server_id=OLD.server_id AND t.name=OLD.tool AND t.revision=OLD.revision
        AND t.enabled AND t.present AND s.approval='approved' AND s.status='connected' AND t.name NOT IN ('analyze_video','quote_video')
        AND (t.permission<>'admin' OR flags @> '{"admin":true}')
        AND NOT(t.effects AND t.permission='public')
      ) THEN RETURN NEW; END IF;
 ELSIF OLD.state='pending' AND NEW.state IN ('expired','declined','denied')
   AND NEW.approval_id IS NULL AND NEW.started_at IS NULL AND NEW.finished_at IS NOT NULL
   AND NEW.decision IN ('pending','denied') THEN RETURN NEW;
 ELSIF OLD.state='running' AND NEW.state IN ('success','failed','unknown') AND NEW.finished_at IS NOT NULL
   AND NEW.approval_id=OLD.approval_id AND NEW.approved_at=OLD.approved_at
   AND NEW.started_at=OLD.started_at AND NEW.decision=OLD.decision THEN RETURN NEW;
 END IF;
 RAISE insufficient_privilege;
END $$;
CREATE TRIGGER execution_transition BEFORE UPDATE ON public.mcp_executions
 FOR EACH ROW EXECUTE FUNCTION verifai_init.check_execution();
REVOKE ALL ON FUNCTION verifai_init.check_execution(),verifai_init.check_purchase(),verifai_init.check_receipt()
 FROM PUBLIC,anon,authenticated,service_role,verifai_gateway;
-- Preserve the most recent signed provider event when older deliveries arrive.
CREATE FUNCTION verifai_init.subscription_order() RETURNS trigger
 LANGUAGE plpgsql SET search_path = pg_catalog, pg_temp AS $$
BEGIN
 IF NEW.updated_at <= OLD.updated_at THEN RETURN OLD; END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER subscription_order BEFORE UPDATE ON public.subscriptions
 FOR EACH ROW EXECUTE FUNCTION verifai_init.subscription_order();
REVOKE ALL ON FUNCTION verifai_init.subscription_order() FROM PUBLIC,anon,authenticated,service_role,verifai_gateway;
CREATE UNIQUE INDEX unique_payment_failure ON public.abuse_flags(detail) WHERE kind='payment_failed';
-- Service authenticates the actor. Independently require an active admin for the tagged operation.
CREATE FUNCTION verifai_init.check_adjustment() RETURNS trigger
 LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
 IF NEW.reason='adjustment' OR NEW.idempotency_key LIKE 'admin:%' THEN
   IF NEW.idempotency_key IS NULL OR NEW.idempotency_key !~ '^admin:[0-9a-f-]{36}:[0-9a-f-]{36}$'
      OR NOT EXISTS (SELECT FROM public.profiles p JOIN auth.users u ON u.id=p.id
        WHERE p.id::text=split_part(NEW.idempotency_key,':',2) AND (p.role='admin' OR p.is_admin)
        AND u.email_confirmed_at IS NOT NULL AND u.deleted_at IS NULL AND u.is_anonymous IS NOT TRUE
        AND NOT EXISTS (SELECT FROM public.account_flags f WHERE f.user_id=p.id AND f.suspended_at IS NOT NULL))
   THEN RAISE insufficient_privilege; END IF;
 END IF;
 RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION verifai_init.check_adjustment() FROM PUBLIC,anon,authenticated,service_role,verifai_gateway;
CREATE TRIGGER admin_adjustment BEFORE INSERT ON public.credit_ledger
 FOR EACH ROW EXECUTE FUNCTION verifai_init.check_adjustment();
-- Fail closed if inherited permissions undermine the explicit revokes.
DO $$
DECLARE actor text;
BEGIN
 FOREACH actor IN ARRAY ARRAY['anon','authenticated','service_role','verifai_gateway','verifai_audit'] LOOP
   IF has_function_privilege(actor,'public.increment_community_support(uuid)','EXECUTE') <> (actor='authenticated')
      OR has_any_column_privilege(actor,'public.community_posts','UPDATE')
      OR has_table_privilege(actor,'verifai_init.community_votes','SELECT,INSERT,UPDATE,DELETE')
      OR EXISTS (SELECT FROM pg_proc p WHERE p.pronamespace='verifai_init'::regnamespace
           AND p.proname IN ('check_adjustment','check_purchase','check_execution','check_receipt','subscription_order')
           AND (p.proowner <> 'postgres'::regrole OR has_function_privilege(actor,p.oid,'EXECUTE')
             OR NOT coalesce('search_path=pg_catalog, pg_temp'=ANY(p.proconfig),false)))
   THEN RAISE EXCEPTION 'UNSAFE_ACL %',actor; END IF;
 END LOOP;
END $$;
COMMIT;
