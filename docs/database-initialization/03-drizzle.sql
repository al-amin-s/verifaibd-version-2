-- Generated fresh target only: sikrksokimfhnocfamqe. Review manifest before running.
BEGIN;
SET LOCAL lock_timeout='5s';
SELECT pg_advisory_xact_lock(4120042);
DO $guard$
BEGIN
 IF current_database()<>'postgres' OR current_user<>'postgres' OR session_user<>'postgres'
 OR to_regclass('supabase_migrations.schema_migrations') IS NOT NULL
 OR to_regclass('drizzle.__drizzle_migrations') IS NOT NULL
 OR EXISTS (WITH expected(position,source,checksum) AS (VALUES
(1,'docs/database-initialization/baseline/20260522101609_36962a01-4cac-490f-9836-46ed3e0cdffb.sql','c2204d44c8820ae6e7970b1eb3c7dbfdfec9f82084f2880a4648412146ddf14d'),(2,'supabase/migrations/20260522101648_fa02e1de-5978-4170-8a8d-32ffdd939503.sql','60de1c99a2a0b5f504693e7045404398316ac8d4290fac8c5c389dd86bb4b72e'),(3,'docs/database-initialization/baseline/20260523201247_568aa9d6-0991-4baf-8985-3d6bcc88cf83.sql','d3986c3deaa70db9f1ce13ec50df666c6bc0fd577a14d487b7953b45e4e64b1b'),(4,'supabase/migrations/20260523201309_7aa63014-c89e-42db-af00-f608f61df2c5.sql','7d076494da9e467ad22e26061942c049b99daaa982ded3851f0b0c7d8b2f51e4'),(5,'supabase/migrations/20260524102409_e0bcd030-cecc-47ef-959d-a39296805ad5.sql','d0cccd0af67ec8a8b6d9580ce61a721659e7739dd5c1655cc9748bc11f327722'),(6,'supabase/migrations/20260526095457_3156ee32-bbd6-4027-a280-f1ac8a7fde89.sql','d76241c42dbb0c65effadae884ce25c5a5702d45eac3aa1ea8f898a2acb36ab2'),(7,'supabase/migrations/20260526095525_ff4d6341-289f-4b58-8ed3-0ff180fc10e9.sql','16bcad6fe10f041aee4cbd06a232d6c5cf06dc442e4f03b362e0cddce0341fca'),(8,'docs/database-initialization/baseline/20260526200330_eca43220-23ea-4340-a20b-160bb0f3afee.sql','67d55232532b18b0ca0455c7f0016e75eeef5f7bcbdc416401ef7ccfc0b4fc8a'),(9,'docs/database-initialization/baseline/20260526201810_dec54695-58c5-4b37-a06a-7adc03d84086.sql','776867212825ab047177ee5f8a7237ad3686f20c5b0f80d0f213bb1da2c41bae'),(10,'docs/database-initialization/baseline/20260526202844_eef62ee5-ca8e-4b2d-a19c-bef6ae115de2.sql','0aa196baf894398111e141145c2f7d38744b278ef5036465ebe6a1aa0178b5ec'),(11,'supabase/migrations/20260526204249_02268c22-b607-4d4c-8602-ff95b90d230d.sql','f918398786f86a29b2f14c2d89ed8c8a18db5d9fab078f5ef16b5b16f0aed67f'),(12,'supabase/migrations/20260527083443_68dc1fdb-a05d-4b27-9f24-9b72742a3650.sql','711e58c63b2460d05f9487bd2b712018b942c39f69af02b68c11b6696041fe48'),(13,'supabase/migrations/20260527083521_0eced833-a396-4772-b769-15ccc8fbaf49.sql','c30cb7b4f06a6be07ea7de764cbf0520abf90d6efad08681b79c4f2350c60615'),(14,'supabase/migrations/20260527090603_bfe91305-dcc8-4c05-a394-313e2c7b5ec2.sql','def1e35ec65e23a0a604f69d2fcc28a99348996142fb9e9b910fc677be20d8db'),(15,'docs/database-initialization/baseline/20260527092107_68b81778-584a-4b9b-b76f-538e8a491d6f.sql','ecc64d9b5733dbf926dd0a2836278517510dcda32d166f4fe1d58ed0368acd7d'),(16,'supabase/migrations/20260527093828_fb9251c1-a7d4-4f9b-95f3-65fdf945187d.sql','72b219e935b58381f0da2326d39e7a51ea06faa2ff01ce3cb38346bdbe5cd1c0'),(17,'supabase/migrations/20260527102640_74207224-de6b-49d6-9653-9b44495b686b.sql','4f422b51361d77a85251191febc8c9c0a8887ceaf81eac193cd1c6b5767b9329'),(18,'supabase/migrations/20260527133055_07044a9f-d7d0-4dce-92b7-15bb5723bc5d.sql','b9cdef1fe62cb09bf5f3574bd760882ed75d246ad13d3a25060b11c4ee97275b'),(19,'supabase/migrations/20260529141444_ff16599e-29c6-4f2d-9797-d84f8ea19eb9.sql','449c79f8f8280eb62d60fbb7e6904e2324f22fb5f8588714f70bb28fa3167687'),(20,'supabase/migrations/20260530065309_015b59c3-5164-4e5e-a130-1fee4263db5d.sql','6008daf025b4d0243eb48a7fb054124e55fd4494874df0faf8dcf247d18b9e85'),(21,'docs/database-initialization/baseline/20260530151138_89e9ad27-5690-4d3b-b270-b0ac56e1e912.sql','6cf34809964eab053736064eee32de04869f2c08fbd2f6b74e91c33e1cb4726a'),(22,'docs/database-initialization/baseline/20260530151215_786bd136-fbc7-4225-bf5f-231a371c4f83.sql','577be6868fe08a494c4f8b4ccd7c907bc7f3a6e5bbc1448c562a998e6e28e067'),(23,'docs/database-initialization/baseline/20260606203436_ed6d884c-85ab-4d78-9a78-d99d0bbd3db0.sql','a93ab30565dcc042b5e0e807b3188ba94230a7ad3b0c44e867872d058ca27de9'),(24,'supabase/migrations/20260606204433_422b7971-0183-49fb-a53f-556e7b2cddce.sql','ba70d98a3e83753cf3d9e892cb7da1ba21e00df566805205e345464192c859ad'),(25,'docs/database-initialization/baseline/20260608153357_69e5e078-2271-41f7-af8f-32ff8f44e046.sql','83db4dfd9eb851ae50f952e740629951af02f28523cd0409456b01fde0521ecc'),(26,'supabase/migrations/20260609200655_9f0f3cd2-fad1-4121-b66a-cc5b69c3a00e.sql','ff4fbae54378ee0175929d3d06ce3e380b26e4ba572af444632b10fb73db96e6'),(27,'docs/database-initialization/baseline/20260611054321_4f5bef76-eee2-4523-8d62-e28b8e36de03.sql','fab88e6538e4b216ae97a6fe6c2c1a0b006a54c38d4a337b7d0b10a3072a989a'),(28,'supabase/migrations/20260611065655_c6cf9b1d-250c-49c3-822d-008e1bde087c.sql','e91074a0f8e2a135aca26f8afc02b69fd781b0fd2440b60243dfeef317d5bdd4'))
 SELECT FROM expected FULL JOIN verifai_init.baseline_v411 USING(position,source,checksum)
 WHERE expected.position IS NULL OR baseline_v411.position IS NULL)
 THEN RAISE EXCEPTION 'Unexpected migration history. Stop and reconcile'; END IF;
END;
$guard$;
-- 29: drizzle/migrations/0000_trust_receipts_api.sql
CREATE TABLE public.consent_records (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  purpose text NOT NULL,
  retention_text text NOT NULL,
  language text NOT NULL DEFAULT 'en',
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT ALL ON public.consent_records TO service_role;
ALTER TABLE public.consent_records ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.verification_receipts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  media_sha256 text NOT NULL,
  verdict text NOT NULL,
  score numeric NOT NULL,
  model_version text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  signature text NOT NULL,
  key_id text NOT NULL,
  signed_payload text NOT NULL,
  consent_id uuid,
  consent_at timestamptz,
  analyzed_at timestamptz,
  media_deleted_at timestamptz,
  signed_at timestamptz,
  source text NOT NULL DEFAULT 'web',
  delete_token_hash text
);
GRANT ALL ON public.verification_receipts TO service_role;
ALTER TABLE public.verification_receipts ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.api_keys (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  name text NOT NULL,
  key_prefix text NOT NULL,
  key_hash text NOT NULL UNIQUE,
  created_at timestamptz NOT NULL DEFAULT now(),
  revoked_at timestamptz
);
GRANT SELECT, INSERT, UPDATE ON public.api_keys TO authenticated;
GRANT ALL ON public.api_keys TO service_role;
ALTER TABLE public.api_keys ENABLE ROW LEVEL SECURITY;
CREATE POLICY "own keys select" ON public.api_keys FOR SELECT TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "own keys insert" ON public.api_keys FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
CREATE POLICY "own keys update" ON public.api_keys FOR UPDATE TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

CREATE TABLE public.api_usage (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  key_id uuid,
  is_sandbox boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX api_usage_key_time ON public.api_usage (key_id, created_at);
GRANT ALL ON public.api_usage TO service_role;
ALTER TABLE public.api_usage ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.pilot_waitlist (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL CHECK (char_length(name) BETWEEN 1 AND 120),
  organization text NOT NULL CHECK (char_length(organization) BETWEEN 1 AND 160),
  use_case text NOT NULL CHECK (char_length(use_case) BETWEEN 1 AND 1000),
  email text NOT NULL CHECK (char_length(email) BETWEEN 3 AND 254 AND email LIKE '%@%'),
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT INSERT ON public.pilot_waitlist TO anon, authenticated;
GRANT ALL ON public.pilot_waitlist TO service_role;
ALTER TABLE public.pilot_waitlist ENABLE ROW LEVEL SECURITY;
CREATE POLICY "anyone can join pilot" ON public.pilot_waitlist FOR INSERT TO anon, authenticated WITH CHECK (true);
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (29,'drizzle/migrations/0000_trust_receipts_api.sql','fdacd838d538fce87e3c2261aab27a5c018c5e3efbb7e57457216e9e80620efc');
-- 30: drizzle/migrations/0001_reports_feedback_ratelimit.sql
ALTER TABLE public.verification_receipts ADD COLUMN IF NOT EXISTS report jsonb;
CREATE TABLE public.report_feedback (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  receipt_id uuid NOT NULL,
  answer text NOT NULL CHECK (answer IN ('yes','no','not_sure')),
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT ALL ON public.report_feedback TO service_role;
ALTER TABLE public.report_feedback ENABLE ROW LEVEL SECURITY;
CREATE TABLE public.analysis_rate_limits (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_hash text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX analysis_rate_limits_client_idx ON public.analysis_rate_limits (client_hash, created_at);
GRANT ALL ON public.analysis_rate_limits TO service_role;
ALTER TABLE public.analysis_rate_limits ENABLE ROW LEVEL SECURITY;
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (30,'drizzle/migrations/0001_reports_feedback_ratelimit.sql','e21084d13b52d339656e7c93636a5ba610a1110297387c235376f546e3da51a2');
-- 31: drizzle/migrations/0002_sandbox_keys.sql
CREATE TABLE public.sandbox_keys (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  key_hash text NOT NULL UNIQUE,
  client_hash text NOT NULL,
  expires_at timestamptz NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT ALL ON public.sandbox_keys TO service_role;
ALTER TABLE public.sandbox_keys ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.api_usage ADD COLUMN IF NOT EXISTS sandbox_key_id uuid;
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (31,'drizzle/migrations/0002_sandbox_keys.sql','a66edf1f423696efcb7174db40bd363d2f6c0f88f92013aefaca28d9393bef69');
-- 32: docs/database-initialization/baseline/0003_pilots_reviews_health.sql
ALTER TABLE public.pilot_waitlist ADD COLUMN IF NOT EXISTS org_type text;
ALTER TABLE public.pilot_waitlist ADD COLUMN IF NOT EXISTS consent_at timestamptz;
GRANT SELECT ON public.pilot_waitlist TO authenticated;
CREATE POLICY "Admins read pilot leads" ON public.pilot_waitlist FOR SELECT TO authenticated USING (public.is_admin(auth.uid()));

CREATE TABLE public.review_requests (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  receipt_id uuid NOT NULL,
  email text,
  status text NOT NULL DEFAULT 'open',
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT, UPDATE ON public.review_requests TO authenticated;
GRANT ALL ON public.review_requests TO service_role;
ALTER TABLE public.review_requests ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Admins read review requests" ON public.review_requests FOR SELECT TO authenticated USING (public.is_admin(auth.uid()));
CREATE POLICY "Admins update review requests" ON public.review_requests FOR UPDATE TO authenticated USING (public.is_admin(auth.uid())) WITH CHECK (public.is_admin(auth.uid()));

CREATE TABLE public.health_checks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  ok boolean NOT NULL,
  status text NOT NULL,
  latency_ms integer,
  checked_at timestamptz NOT NULL DEFAULT now()
);
GRANT ALL ON public.health_checks TO service_role;
ALTER TABLE public.health_checks ENABLE ROW LEVEL SECURITY;
CREATE INDEX health_checks_checked_at_idx ON public.health_checks (checked_at DESC);
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (32,'docs/database-initialization/baseline/0003_pilots_reviews_health.sql','d1cef11399bc239a4d964a236bc32f185f4a9754e001eacdf8106a5f866adfcb');
-- 33: drizzle/migrations/0004_tighten_open_policies.sql
DROP POLICY IF EXISTS "anyone can join pilot" ON public.pilot_waitlist;
DROP POLICY IF EXISTS "anyone can read submission links" ON public.submission_links;
CREATE POLICY "admins read submission links" ON public.submission_links FOR SELECT USING (public.is_admin(auth.uid()));
DROP POLICY IF EXISTS "Anyone can submit a report" ON public.analysis_reports;
CREATE POLICY "Users submit own reports" ON public.analysis_reports FOR INSERT TO authenticated WITH CHECK (reporter_id = auth.uid() AND char_length(reason) BETWEEN 1 AND 1000);
DROP POLICY IF EXISTS "anyone can read posts" ON public.community_posts;
CREATE POLICY "users read own posts" ON public.community_posts FOR SELECT TO authenticated USING (user_id = auth.uid() OR public.is_admin(auth.uid()));
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (33,'drizzle/migrations/0004_tighten_open_policies.sql','e656e5085d3428afaf8ddecb60fcc18396d71618008175fb0a4c19b77cff10a4');
-- 34: docs/database-initialization/baseline/0005_credits_foundation.sql
CREATE TABLE public.app_settings (
  key text PRIMARY KEY,
  value jsonb NOT NULL,
  status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','approved')),
  updated_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT ON public.app_settings TO anon, authenticated;
GRANT ALL ON public.app_settings TO service_role;
ALTER TABLE public.app_settings ENABLE ROW LEVEL SECURITY;
CREATE POLICY "read settings" ON public.app_settings FOR SELECT USING (true);
CREATE POLICY "admins write settings" ON public.app_settings FOR ALL TO authenticated USING (public.is_admin(auth.uid())) WITH CHECK (public.is_admin(auth.uid()));
INSERT INTO public.app_settings(key,value) VALUES
 ('credit_rules','{"credits_per_analysis":1,"max_seconds":30,"free_monthly_grant":10,"low_balance_pct":20}'),
 ('referral','{"bonus":5,"max_bonuses_per_user":10}'),
 ('cost','{"cost_per_second_usd":0}');

CREATE TABLE public.credit_ledger (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  delta integer NOT NULL,
  reason text NOT NULL CHECK (reason IN ('grant','purchase','usage','refund','expiry','adjustment','reserve')),
  ref_id text,
  note text,
  idempotency_key text NOT NULL UNIQUE,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX credit_ledger_user_idx ON public.credit_ledger(user_id, created_at DESC);
GRANT SELECT ON public.credit_ledger TO authenticated;
GRANT ALL ON public.credit_ledger TO service_role;
ALTER TABLE public.credit_ledger ENABLE ROW LEVEL SECURITY;
CREATE POLICY "own ledger" ON public.credit_ledger FOR SELECT TO authenticated USING (user_id = auth.uid() OR public.is_admin(auth.uid()));

CREATE OR REPLACE FUNCTION public.credit_balance(_user uuid) RETURNS integer
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
  SELECT COALESCE(SUM(delta),0)::int FROM public.credit_ledger WHERE user_id = _user
$$;

-- Atomic reserve: locks per user via advisory lock; idempotent on key.
CREATE OR REPLACE FUNCTION public.reserve_credits(_user uuid, _amount int, _key text) RETURNS integer
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
DECLARE bal int;
BEGIN
  IF _amount IS NULL OR _amount <= 0 OR nullif(btrim(_key),'') IS NULL OR right(_key,7)=':refund' THEN RAISE EXCEPTION 'bad amount'; END IF;
  PERFORM pg_advisory_xact_lock(hashtext(_user::text));
  IF EXISTS (SELECT 1 FROM public.credit_ledger WHERE idempotency_key = _key) THEN
    RAISE EXCEPTION 'DUPLICATE_JOB';
  END IF;
  bal := public.credit_balance(_user);
  IF bal < _amount THEN RAISE EXCEPTION 'INSUFFICIENT_CREDITS'; END IF;
  INSERT INTO public.credit_ledger(user_id, delta, reason, idempotency_key) VALUES (_user, -_amount, 'reserve', _key);
  RETURN bal - _amount;
END $$;

-- Consume: turns the reservation into usage (no balance change).
CREATE OR REPLACE FUNCTION public.consume_credits(_key text, _ref text) RETURNS void
LANGUAGE sql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
  UPDATE public.credit_ledger SET reason = 'usage', ref_id = _ref WHERE idempotency_key = _key AND reason = 'reserve' AND NOT EXISTS (SELECT FROM public.credit_ledger WHERE idempotency_key=_key||':refund')
$$;

-- Refund: adds back a reservation once.
CREATE OR REPLACE FUNCTION public.refund_credits(_key text) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
DECLARE r public.credit_ledger;
BEGIN
  SELECT * INTO r FROM public.credit_ledger WHERE idempotency_key = _key AND reason = 'reserve' FOR UPDATE;
  IF NOT FOUND THEN RETURN; END IF;
  INSERT INTO public.credit_ledger(user_id, delta, reason, ref_id, idempotency_key)
  VALUES (r.user_id, -r.delta, 'refund', r.ref_id, _key || ':refund') ON CONFLICT (idempotency_key) DO NOTHING;
END $$;

CREATE OR REPLACE FUNCTION public.grant_credits(_user uuid, _amount int, _reason text, _note text, _key text) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
  IF nullif(btrim(_key),'') IS NULL OR right(_key,7)=':refund'
    OR _amount IS NULL OR _amount=0 OR (_amount<0 AND _reason<>'adjustment')
    OR _reason NOT IN ('adjustment','grant','purchase','refund')
    OR (_reason='refund' AND _key NOT LIKE 'admin:%') THEN RAISE EXCEPTION 'INVALID_GRANT'; END IF;
  PERFORM pg_advisory_xact_lock(hashtext(_user::text));
  IF _reason='purchase' THEN
    PERFORM pg_advisory_xact_lock(411,hashtext(_key));
    IF EXISTS (SELECT FROM public.org_ledger WHERE idempotency_key=_key) THEN RAISE EXCEPTION 'KEY_MISMATCH'; END IF;
  END IF;
  INSERT INTO public.credit_ledger(user_id, delta, reason, note, idempotency_key) VALUES (_user, _amount, _reason, _note, _key)
  ON CONFLICT (idempotency_key) DO NOTHING;
  IF NOT FOUND AND NOT EXISTS (SELECT FROM public.credit_ledger WHERE idempotency_key=_key AND user_id=_user AND delta=_amount AND reason=_reason)
  THEN RAISE EXCEPTION 'KEY_MISMATCH'; END IF;
END $$;
REVOKE EXECUTE ON FUNCTION public.reserve_credits(uuid,int,text), public.consume_credits(text,text), public.refund_credits(text), public.grant_credits(uuid,int,text,text,text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.reserve_credits(uuid,int,text), public.consume_credits(text,text), public.refund_credits(text), public.grant_credits(uuid,int,text,text,text) TO service_role;
REVOKE EXECUTE ON FUNCTION public.credit_balance(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.credit_balance(uuid) TO authenticated, service_role;

CREATE TABLE public.impact_applications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid,
  organization text NOT NULL,
  org_type text NOT NULL,
  email text NOT NULL,
  use_case text NOT NULL,
  expected_volume integer NOT NULL,
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','approved','rejected')),
  credits_granted integer,
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT ALL ON public.impact_applications TO service_role;
ALTER TABLE public.impact_applications ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.referrals (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  referrer_id uuid NOT NULL,
  referred_id uuid NOT NULL UNIQUE,
  rewarded_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT ON public.referrals TO authenticated;
GRANT ALL ON public.referrals TO service_role;
ALTER TABLE public.referrals ENABLE ROW LEVEL SECURITY;
CREATE POLICY "own referrals" ON public.referrals FOR SELECT TO authenticated USING (referrer_id = auth.uid() OR referred_id = auth.uid());

CREATE TABLE public.webhooks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  url text NOT NULL,
  events text[] NOT NULL,
  secret text NOT NULL,
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT ALL ON public.webhooks TO service_role;
ALTER TABLE public.webhooks ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.webhook_deliveries (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  webhook_id uuid NOT NULL REFERENCES public.webhooks(id) ON DELETE CASCADE,
  event text NOT NULL,
  payload text NOT NULL,
  attempts integer NOT NULL DEFAULT 0,
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','delivered','failed')),
  last_status_code integer,
  next_attempt_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX webhook_deliveries_due ON public.webhook_deliveries(status, next_attempt_at);
GRANT ALL ON public.webhook_deliveries TO service_role;
ALTER TABLE public.webhook_deliveries ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.abuse_flags (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  kind text NOT NULL,
  subject_hash text,
  detail text,
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT ALL ON public.abuse_flags TO service_role;
ALTER TABLE public.abuse_flags ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.changelog_entries (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  category text NOT NULL CHECK (category IN ('billing','credits','model','product')),
  title_en text NOT NULL,
  title_bn text NOT NULL,
  body_en text NOT NULL DEFAULT '',
  body_bn text NOT NULL DEFAULT '',
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT ON public.changelog_entries TO anon, authenticated;
GRANT ALL ON public.changelog_entries TO service_role;
ALTER TABLE public.changelog_entries ENABLE ROW LEVEL SECURITY;
CREATE POLICY "public changelog" ON public.changelog_entries FOR SELECT USING (true);
INSERT INTO public.changelog_entries(category,title_en,title_bn,body_en,body_bn) VALUES
 ('credits','Credits introduced for the developer API','ডেভেলপার API-তে ক্রেডিট চালু','Live API keys now use 1 credit per analysis up to 30 seconds. Failed analyses are refunded automatically. Signed-in accounts receive a monthly free grant.','লাইভ API কী এখন ৩০ সেকেন্ড পর্যন্ত প্রতি বিশ্লেষণে ১ ক্রেডিট ব্যবহার করে। ব্যর্থ বিশ্লেষণ স্বয়ংক্রিয়ভাবে ফেরত হয়। সাইন-ইন অ্যাকাউন্ট মাসিক বিনামূল্যে ক্রেডিট পায়।');

ALTER TABLE public.verification_receipts ADD COLUMN IF NOT EXISTS user_id uuid;
ALTER TABLE public.verification_receipts ADD COLUMN IF NOT EXISTS api_key_id uuid;
CREATE INDEX IF NOT EXISTS receipts_user_idx ON public.verification_receipts(user_id, created_at DESC);
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (34,'docs/database-initialization/baseline/0005_credits_foundation.sql','ab6b24948227b24378d17b25260165b8ab93af01475d15028a1681a28b97ba01');
-- 35: docs/database-initialization/baseline/0006_billing_and_org_teams.sql
CREATE TABLE public.subscriptions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  paddle_subscription_id text NOT NULL UNIQUE,
  paddle_customer_id text NOT NULL,
  product_id text NOT NULL,
  price_id text NOT NULL,
  status text NOT NULL DEFAULT 'active',
  current_period_start timestamptz,
  current_period_end timestamptz,
  cancel_at_period_end boolean DEFAULT false,
  environment text NOT NULL DEFAULT 'sandbox',
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);
CREATE INDEX idx_subscriptions_user_id ON public.subscriptions(user_id);
GRANT SELECT ON public.subscriptions TO authenticated;
GRANT ALL ON public.subscriptions TO service_role;
ALTER TABLE public.subscriptions ENABLE ROW LEVEL SECURITY;
CREATE POLICY "own subscriptions" ON public.subscriptions FOR SELECT TO authenticated USING (auth.uid() = user_id);

CREATE TABLE public.org_teams (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL CHECK (char_length(name) BETWEEN 2 AND 80),
  owner_id uuid NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE public.org_members (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  team_id uuid NOT NULL REFERENCES public.org_teams(id) ON DELETE CASCADE,
  user_id uuid,
  email text NOT NULL,
  role text NOT NULL DEFAULT 'member' CHECK (role IN ('owner','admin','member')),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (team_id, email)
);
CREATE TABLE public.org_ledger (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  team_id uuid NOT NULL REFERENCES public.org_teams(id) ON DELETE CASCADE,
  actor_id uuid,
  member_id uuid,
  delta integer NOT NULL,
  reason text NOT NULL CHECK (reason IN ('fund','purchase','member_grant')),
  note text,
  idempotency_key text NOT NULL UNIQUE,
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT ALL ON public.org_teams, public.org_members, public.org_ledger TO service_role;
ALTER TABLE public.org_teams ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.org_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.org_ledger ENABLE ROW LEVEL SECURITY;

CREATE OR REPLACE FUNCTION public.org_balance(_team uuid) RETURNS integer
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
  SELECT COALESCE(SUM(delta),0)::int FROM public.org_ledger WHERE team_id = _team
$$;

CREATE OR REPLACE FUNCTION public.org_fund(_team uuid, _user uuid, _amount int, _key text) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
  IF nullif(btrim(_key),'') IS NULL OR _amount IS NULL OR _amount <= 0 THEN RAISE EXCEPTION 'bad amount'; END IF;
  PERFORM pg_advisory_xact_lock(hashtext(_user::text));
  IF NOT EXISTS (SELECT FROM public.org_members WHERE team_id=_team AND user_id=_user) THEN RAISE EXCEPTION 'FORBIDDEN'; END IF;
  IF EXISTS (SELECT FROM public.org_ledger WHERE idempotency_key=_key) THEN
    IF EXISTS (SELECT FROM public.org_ledger WHERE idempotency_key=_key AND team_id=_team AND actor_id=_user AND reason='fund' AND delta=_amount) THEN RETURN; END IF;
    RAISE EXCEPTION 'KEY_MISMATCH';
  END IF;
  IF public.credit_balance(_user) < _amount THEN RAISE EXCEPTION 'INSUFFICIENT_CREDITS'; END IF;
  INSERT INTO public.credit_ledger(user_id, delta, reason, note, idempotency_key) VALUES (_user, -_amount, 'adjustment', 'moved to team pool', _key || ':user');
  INSERT INTO public.org_ledger(team_id, actor_id, delta, reason, idempotency_key) VALUES (_team, _user, _amount, 'fund', _key);
END $$;

CREATE OR REPLACE FUNCTION public.org_grant(_team uuid, _actor uuid, _member uuid, _amount int, _note text, _key text) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
  IF nullif(btrim(_key),'') IS NULL OR _amount IS NULL OR _amount <= 0 THEN RAISE EXCEPTION 'bad amount'; END IF;
  PERFORM pg_advisory_xact_lock(hashtext(_team::text));
  IF NOT EXISTS (SELECT FROM public.org_members WHERE team_id=_team AND user_id=_actor AND role IN ('owner','admin')) OR NOT EXISTS (SELECT FROM public.org_members WHERE team_id=_team AND user_id=_member) THEN RAISE EXCEPTION 'FORBIDDEN'; END IF;
  IF EXISTS (SELECT FROM public.org_ledger WHERE idempotency_key=_key) THEN
    IF EXISTS (SELECT FROM public.org_ledger WHERE idempotency_key=_key AND team_id=_team AND actor_id=_actor AND member_id=_member AND reason='member_grant' AND delta=-_amount) THEN RETURN; END IF;
    RAISE EXCEPTION 'KEY_MISMATCH';
  END IF;
  IF public.org_balance(_team) < _amount THEN RAISE EXCEPTION 'INSUFFICIENT_TEAM_CREDITS'; END IF;
  INSERT INTO public.org_ledger(team_id, actor_id, member_id, delta, reason, note, idempotency_key) VALUES (_team, _actor, _member, -_amount, 'member_grant', _note, _key);
  INSERT INTO public.credit_ledger(user_id, delta, reason, note, idempotency_key) VALUES (_member, _amount, 'grant', 'team: ' || _note, _key || ':member');
END $$;

CREATE OR REPLACE FUNCTION public.org_purchase(_team uuid, _actor uuid, _amount int, _key text) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
  IF nullif(btrim(_key),'') IS NULL OR _amount IS NULL OR _amount<=0 THEN RAISE EXCEPTION 'bad amount'; END IF;
  PERFORM pg_advisory_xact_lock(411,hashtext(_key));
  IF EXISTS (SELECT FROM public.credit_ledger WHERE idempotency_key=_key) THEN RAISE EXCEPTION 'KEY_MISMATCH'; END IF;
  INSERT INTO public.org_ledger(team_id, actor_id, delta, reason, idempotency_key) VALUES (_team, _actor, _amount, 'purchase', _key)
  ON CONFLICT (idempotency_key) DO NOTHING;
  IF NOT FOUND AND NOT EXISTS (SELECT FROM public.org_ledger WHERE idempotency_key=_key AND team_id=_team AND actor_id=_actor AND delta=_amount AND reason='purchase')
  THEN RAISE EXCEPTION 'KEY_MISMATCH'; END IF;
END $$;

REVOKE EXECUTE ON FUNCTION public.org_balance(uuid), public.org_fund(uuid,uuid,int,text), public.org_grant(uuid,uuid,uuid,int,text,text), public.org_purchase(uuid,uuid,int,text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.org_balance(uuid), public.org_fund(uuid,uuid,int,text), public.org_grant(uuid,uuid,uuid,int,text,text), public.org_purchase(uuid,uuid,int,text) TO service_role;
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (35,'docs/database-initialization/baseline/0006_billing_and_org_teams.sql','bfcf969b9dbc35f115f3353c0aed5b6c497be38a9345d8b696023cca69aed5f1');
-- 36: drizzle/migrations/0007_restrict_app_settings_reads.sql
DROP POLICY IF EXISTS "read settings" ON public.app_settings;
REVOKE SELECT ON public.app_settings FROM anon;
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (36,'drizzle/migrations/0007_restrict_app_settings_reads.sql','02128b35957bf6b3dde1c7f33b489e76c93cc43a926780b4414deeb27cdcdc34');
-- 37: docs/database-initialization/baseline/0008_credit_allocations_and_pricing.sql
ALTER TABLE public.credit_ledger ADD COLUMN IF NOT EXISTS source text, ADD COLUMN IF NOT EXISTS expires_at timestamptz;

CREATE TABLE public.credit_allocations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  source text NOT NULL CHECK (source IN ('welcome','subscription','purchased','promo','legacy')),
  original_amount integer NOT NULL CHECK (original_amount > 0),
  remaining_amount integer NOT NULL CHECK (remaining_amount >= 0 AND remaining_amount <= original_amount),
  issued_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz,
  ledger_id uuid UNIQUE
);
CREATE INDEX credit_allocations_user_idx ON public.credit_allocations(user_id, expires_at);
GRANT ALL ON public.credit_allocations TO service_role;
ALTER TABLE public.credit_allocations ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.credit_draws (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  ledger_id uuid NOT NULL,
  allocation_id uuid NOT NULL REFERENCES public.credit_allocations(id),
  amount integer NOT NULL CHECK (amount > 0)
);
CREATE INDEX credit_draws_ledger_idx ON public.credit_draws(ledger_id);
GRANT ALL ON public.credit_draws TO service_role;
ALTER TABLE public.credit_draws ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.account_flags (
  user_id uuid PRIMARY KEY,
  suspended_at timestamptz,
  suspend_reason text,
  updated_at timestamptz NOT NULL DEFAULT now()
);
GRANT ALL ON public.account_flags TO service_role;
ALTER TABLE public.account_flags ENABLE ROW LEVEL SECURITY;

-- Backfill: existing positive balances become one non-expiring legacy allocation.
INSERT INTO public.credit_allocations(user_id, source, original_amount, remaining_amount)
SELECT user_id, 'legacy', s, s FROM (SELECT user_id, SUM(delta)::int s FROM public.credit_ledger GROUP BY user_id) t WHERE s > 0;

CREATE OR REPLACE FUNCTION public.credit_ledger_allocate() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
DECLARE need int; a record; take int; orig uuid;
BEGIN
  IF NEW.reason = 'refund' AND right(NEW.idempotency_key,7)=':refund' THEN
    SELECT id INTO orig FROM public.credit_ledger WHERE idempotency_key = left(NEW.idempotency_key, length(NEW.idempotency_key) - 7) AND user_id=NEW.user_id AND delta=-NEW.delta AND reason='reserve';
    IF orig IS NULL OR (SELECT coalesce(sum(amount),0) FROM public.credit_draws WHERE ledger_id=orig) <> NEW.delta
      THEN RAISE EXCEPTION 'INVALID_DRAW'; ELSE
      UPDATE public.credit_allocations c SET remaining_amount = c.remaining_amount + d.amount
      FROM public.credit_draws d WHERE d.ledger_id = orig AND d.allocation_id = c.id;
      RETURN NEW;
    END IF;
  END IF;
  IF NEW.delta > 0 THEN
    INSERT INTO public.credit_allocations(user_id, source, original_amount, remaining_amount, expires_at, ledger_id)
    VALUES (NEW.user_id, COALESCE(NEW.source, CASE WHEN NEW.reason = 'purchase' THEN 'purchased' ELSE 'promo' END), NEW.delta, NEW.delta, NEW.expires_at, NEW.id);
  ELSIF NEW.delta < 0 THEN
    need := -NEW.delta;
    FOR a IN SELECT id, remaining_amount FROM public.credit_allocations
      WHERE user_id = NEW.user_id AND remaining_amount > 0 AND (expires_at IS NULL OR expires_at > now())
      ORDER BY expires_at ASC NULLS LAST, issued_at ASC FOR UPDATE
    LOOP
      EXIT WHEN need <= 0;
      take := LEAST(need, a.remaining_amount);
      UPDATE public.credit_allocations SET remaining_amount = remaining_amount - take WHERE id = a.id;
      INSERT INTO public.credit_draws(ledger_id, allocation_id, amount) VALUES (NEW.id, a.id, take);
      need := need - take;
    END LOOP;
    IF need > 0 THEN RAISE EXCEPTION 'INSUFFICIENT_CREDITS'; END IF;
  END IF;
  RETURN NEW;
END $$;
REVOKE EXECUTE ON FUNCTION public.credit_ledger_allocate() FROM PUBLIC, anon, authenticated;

CREATE TRIGGER credit_ledger_allocate AFTER INSERT ON public.credit_ledger
FOR EACH ROW EXECUTE FUNCTION public.credit_ledger_allocate();

CREATE OR REPLACE FUNCTION public.credit_balance(_user uuid) RETURNS integer
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
  SELECT COALESCE(SUM(remaining_amount),0)::int FROM public.credit_allocations
  WHERE user_id = _user AND (expires_at IS NULL OR expires_at > now())
$$;

CREATE OR REPLACE FUNCTION public.grant_credits_src(_user uuid, _amount int, _reason text, _note text, _key text, _source text, _expires timestamptz) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
  IF nullif(btrim(_key),'') IS NULL OR right(_key,7)=':refund'
    OR _amount IS NULL OR _amount=0 OR (_amount<0 AND _reason<>'adjustment')
    OR _reason NOT IN ('adjustment','grant','purchase','refund')
    OR (_reason='refund' AND _key NOT LIKE 'admin:%') THEN RAISE EXCEPTION 'INVALID_GRANT'; END IF;
  PERFORM pg_advisory_xact_lock(hashtext(_user::text));
  IF _reason='purchase' THEN
    PERFORM pg_advisory_xact_lock(411,hashtext(_key));
    IF EXISTS (SELECT FROM public.org_ledger WHERE idempotency_key=_key) THEN RAISE EXCEPTION 'KEY_MISMATCH'; END IF;
  END IF;
  INSERT INTO public.credit_ledger(user_id, delta, reason, note, idempotency_key, source, expires_at)
  VALUES (_user, _amount, _reason, _note, _key, _source, _expires)
  ON CONFLICT (idempotency_key) DO NOTHING;
  IF NOT FOUND AND NOT EXISTS (SELECT FROM public.credit_ledger WHERE idempotency_key=_key AND user_id=_user AND delta=_amount AND reason=_reason AND source IS NOT DISTINCT FROM _source AND expires_at IS NOT DISTINCT FROM _expires)
  THEN RAISE EXCEPTION 'KEY_MISMATCH'; END IF;
END $$;
REVOKE EXECUTE ON FUNCTION public.grant_credits_src(uuid,int,text,text,text,text,timestamptz) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.grant_credits_src(uuid,int,text,text,text,text,timestamptz) TO service_role;

CREATE OR REPLACE FUNCTION public.credit_breakdown(_user uuid) RETURNS TABLE(source text, remaining integer, next_expiry timestamptz)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
  SELECT source, SUM(remaining_amount)::int, MIN(expires_at) FROM public.credit_allocations
  WHERE user_id = _user AND remaining_amount > 0 AND (expires_at IS NULL OR expires_at > now())
  GROUP BY source
$$;
REVOKE EXECUTE ON FUNCTION public.credit_breakdown(uuid) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.credit_breakdown(uuid) TO service_role;

INSERT INTO public.app_settings(key, value) VALUES
 ('pricing_rules', '{"video_unit_seconds":10,"video_multipliers":{"480":1,"720":1,"1080":2},"video_max_height":1080,"video_surcharge_enabled":false,"video_surcharge_mb":15,"image_tiers_mp":[2,8],"image_tier_credits":[1,2,3],"image_surcharge_enabled":false,"image_surcharge_mb":5,"max_aspect_ratio":4,"welcome_credits":10}')
ON CONFLICT (key) DO NOTHING;
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (37,'docs/database-initialization/baseline/0008_credit_allocations_and_pricing.sql','ce75f53508fd9478e1859c6aabe1ea448b49c7874f3dbf669f7e44330239eb03');
-- 38: docs/database-initialization/baseline/0009_owner_admin_on_confirm.sql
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
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (38,'docs/database-initialization/baseline/0009_owner_admin_on_confirm.sql','40e2f958d05d39faefd50d29771b64dfae2c876c606dba78c46c42741e52b290');
-- Only trusted procedure owners may mutate monetary records.
REVOKE INSERT,UPDATE,DELETE,TRUNCATE ON public.credit_ledger,public.org_ledger,public.credit_allocations,public.credit_draws FROM PUBLIC,anon,authenticated,service_role;
REVOKE EXECUTE ON FUNCTION public.credit_ledger_allocate(),public.reserve_credits(uuid,int,text),public.consume_credits(text,text),public.refund_credits(text) FROM PUBLIC,anon,authenticated,service_role;
REVOKE INSERT, UPDATE, DELETE, TRUNCATE ON public.profiles FROM service_role;
GRANT UPDATE(display_name, full_name, organization) ON public.profiles TO service_role;
REVOKE ALL ON public.org_members,public.org_teams,public.org_ledger FROM PUBLIC,anon,authenticated;
REVOKE EXECUTE ON FUNCTION public.credit_breakdown(uuid) FROM PUBLIC,anon,authenticated;

REVOKE TRUNCATE,REFERENCES,TRIGGER ON public.consent_records,public.verification_receipts,public.api_keys,public.api_usage,public.pilot_waitlist,public.report_feedback,public.analysis_rate_limits,public.sandbox_keys,public.review_requests,public.health_checks,public.app_settings,public.credit_ledger,public.impact_applications,public.referrals,public.webhooks,public.webhook_deliveries,public.abuse_flags,public.changelog_entries,public.subscriptions,public.org_teams,public.org_members,public.org_ledger,public.credit_allocations,public.credit_draws,public.account_flags,public.admin_assignment_audit FROM PUBLIC,anon,authenticated,service_role;
DO $guard$
BEGIN
 IF current_database()<>'postgres' OR current_user<>'postgres' OR session_user<>'postgres'
 OR to_regclass('supabase_migrations.schema_migrations') IS NOT NULL
 OR to_regclass('drizzle.__drizzle_migrations') IS NOT NULL
 OR EXISTS (WITH expected(position,source,checksum) AS (VALUES
(1,'docs/database-initialization/baseline/20260522101609_36962a01-4cac-490f-9836-46ed3e0cdffb.sql','c2204d44c8820ae6e7970b1eb3c7dbfdfec9f82084f2880a4648412146ddf14d'),(2,'supabase/migrations/20260522101648_fa02e1de-5978-4170-8a8d-32ffdd939503.sql','60de1c99a2a0b5f504693e7045404398316ac8d4290fac8c5c389dd86bb4b72e'),(3,'docs/database-initialization/baseline/20260523201247_568aa9d6-0991-4baf-8985-3d6bcc88cf83.sql','d3986c3deaa70db9f1ce13ec50df666c6bc0fd577a14d487b7953b45e4e64b1b'),(4,'supabase/migrations/20260523201309_7aa63014-c89e-42db-af00-f608f61df2c5.sql','7d076494da9e467ad22e26061942c049b99daaa982ded3851f0b0c7d8b2f51e4'),(5,'supabase/migrations/20260524102409_e0bcd030-cecc-47ef-959d-a39296805ad5.sql','d0cccd0af67ec8a8b6d9580ce61a721659e7739dd5c1655cc9748bc11f327722'),(6,'supabase/migrations/20260526095457_3156ee32-bbd6-4027-a280-f1ac8a7fde89.sql','d76241c42dbb0c65effadae884ce25c5a5702d45eac3aa1ea8f898a2acb36ab2'),(7,'supabase/migrations/20260526095525_ff4d6341-289f-4b58-8ed3-0ff180fc10e9.sql','16bcad6fe10f041aee4cbd06a232d6c5cf06dc442e4f03b362e0cddce0341fca'),(8,'docs/database-initialization/baseline/20260526200330_eca43220-23ea-4340-a20b-160bb0f3afee.sql','67d55232532b18b0ca0455c7f0016e75eeef5f7bcbdc416401ef7ccfc0b4fc8a'),(9,'docs/database-initialization/baseline/20260526201810_dec54695-58c5-4b37-a06a-7adc03d84086.sql','776867212825ab047177ee5f8a7237ad3686f20c5b0f80d0f213bb1da2c41bae'),(10,'docs/database-initialization/baseline/20260526202844_eef62ee5-ca8e-4b2d-a19c-bef6ae115de2.sql','0aa196baf894398111e141145c2f7d38744b278ef5036465ebe6a1aa0178b5ec'),(11,'supabase/migrations/20260526204249_02268c22-b607-4d4c-8602-ff95b90d230d.sql','f918398786f86a29b2f14c2d89ed8c8a18db5d9fab078f5ef16b5b16f0aed67f'),(12,'supabase/migrations/20260527083443_68dc1fdb-a05d-4b27-9f24-9b72742a3650.sql','711e58c63b2460d05f9487bd2b712018b942c39f69af02b68c11b6696041fe48'),(13,'supabase/migrations/20260527083521_0eced833-a396-4772-b769-15ccc8fbaf49.sql','c30cb7b4f06a6be07ea7de764cbf0520abf90d6efad08681b79c4f2350c60615'),(14,'supabase/migrations/20260527090603_bfe91305-dcc8-4c05-a394-313e2c7b5ec2.sql','def1e35ec65e23a0a604f69d2fcc28a99348996142fb9e9b910fc677be20d8db'),(15,'docs/database-initialization/baseline/20260527092107_68b81778-584a-4b9b-b76f-538e8a491d6f.sql','ecc64d9b5733dbf926dd0a2836278517510dcda32d166f4fe1d58ed0368acd7d'),(16,'supabase/migrations/20260527093828_fb9251c1-a7d4-4f9b-95f3-65fdf945187d.sql','72b219e935b58381f0da2326d39e7a51ea06faa2ff01ce3cb38346bdbe5cd1c0'),(17,'supabase/migrations/20260527102640_74207224-de6b-49d6-9653-9b44495b686b.sql','4f422b51361d77a85251191febc8c9c0a8887ceaf81eac193cd1c6b5767b9329'),(18,'supabase/migrations/20260527133055_07044a9f-d7d0-4dce-92b7-15bb5723bc5d.sql','b9cdef1fe62cb09bf5f3574bd760882ed75d246ad13d3a25060b11c4ee97275b'),(19,'supabase/migrations/20260529141444_ff16599e-29c6-4f2d-9797-d84f8ea19eb9.sql','449c79f8f8280eb62d60fbb7e6904e2324f22fb5f8588714f70bb28fa3167687'),(20,'supabase/migrations/20260530065309_015b59c3-5164-4e5e-a130-1fee4263db5d.sql','6008daf025b4d0243eb48a7fb054124e55fd4494874df0faf8dcf247d18b9e85'),(21,'docs/database-initialization/baseline/20260530151138_89e9ad27-5690-4d3b-b270-b0ac56e1e912.sql','6cf34809964eab053736064eee32de04869f2c08fbd2f6b74e91c33e1cb4726a'),(22,'docs/database-initialization/baseline/20260530151215_786bd136-fbc7-4225-bf5f-231a371c4f83.sql','577be6868fe08a494c4f8b4ccd7c907bc7f3a6e5bbc1448c562a998e6e28e067'),(23,'docs/database-initialization/baseline/20260606203436_ed6d884c-85ab-4d78-9a78-d99d0bbd3db0.sql','a93ab30565dcc042b5e0e807b3188ba94230a7ad3b0c44e867872d058ca27de9'),(24,'supabase/migrations/20260606204433_422b7971-0183-49fb-a53f-556e7b2cddce.sql','ba70d98a3e83753cf3d9e892cb7da1ba21e00df566805205e345464192c859ad'),(25,'docs/database-initialization/baseline/20260608153357_69e5e078-2271-41f7-af8f-32ff8f44e046.sql','83db4dfd9eb851ae50f952e740629951af02f28523cd0409456b01fde0521ecc'),(26,'supabase/migrations/20260609200655_9f0f3cd2-fad1-4121-b66a-cc5b69c3a00e.sql','ff4fbae54378ee0175929d3d06ce3e380b26e4ba572af444632b10fb73db96e6'),(27,'docs/database-initialization/baseline/20260611054321_4f5bef76-eee2-4523-8d62-e28b8e36de03.sql','fab88e6538e4b216ae97a6fe6c2c1a0b006a54c38d4a337b7d0b10a3072a989a'),(28,'supabase/migrations/20260611065655_c6cf9b1d-250c-49c3-822d-008e1bde087c.sql','e91074a0f8e2a135aca26f8afc02b69fd781b0fd2440b60243dfeef317d5bdd4'),(29,'drizzle/migrations/0000_trust_receipts_api.sql','fdacd838d538fce87e3c2261aab27a5c018c5e3efbb7e57457216e9e80620efc'),(30,'drizzle/migrations/0001_reports_feedback_ratelimit.sql','e21084d13b52d339656e7c93636a5ba610a1110297387c235376f546e3da51a2'),(31,'drizzle/migrations/0002_sandbox_keys.sql','a66edf1f423696efcb7174db40bd363d2f6c0f88f92013aefaca28d9393bef69'),(32,'docs/database-initialization/baseline/0003_pilots_reviews_health.sql','d1cef11399bc239a4d964a236bc32f185f4a9754e001eacdf8106a5f866adfcb'),(33,'drizzle/migrations/0004_tighten_open_policies.sql','e656e5085d3428afaf8ddecb60fcc18396d71618008175fb0a4c19b77cff10a4'),(34,'docs/database-initialization/baseline/0005_credits_foundation.sql','ab6b24948227b24378d17b25260165b8ab93af01475d15028a1681a28b97ba01'),(35,'docs/database-initialization/baseline/0006_billing_and_org_teams.sql','bfcf969b9dbc35f115f3353c0aed5b6c497be38a9345d8b696023cca69aed5f1'),(36,'drizzle/migrations/0007_restrict_app_settings_reads.sql','02128b35957bf6b3dde1c7f33b489e76c93cc43a926780b4414deeb27cdcdc34'),(37,'docs/database-initialization/baseline/0008_credit_allocations_and_pricing.sql','ce75f53508fd9478e1859c6aabe1ea448b49c7874f3dbf669f7e44330239eb03'),(38,'docs/database-initialization/baseline/0009_owner_admin_on_confirm.sql','40e2f958d05d39faefd50d29771b64dfae2c876c606dba78c46c42741e52b290'))
 SELECT FROM expected FULL JOIN verifai_init.baseline_v411 USING(position,source,checksum)
 WHERE expected.position IS NULL OR baseline_v411.position IS NULL)
 THEN RAISE EXCEPTION 'Unexpected migration history. Stop and reconcile'; END IF;
END;
$guard$;
SELECT position,source,checksum FROM verifai_init.baseline_v411 WHERE position>28 ORDER BY position;
COMMIT;
