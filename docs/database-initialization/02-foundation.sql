-- Generated fresh target only: sikrksokimfhnocfamqe. Review manifest before running.
BEGIN;
SET LOCAL lock_timeout='5s';
SELECT pg_advisory_xact_lock(4120042);
DO $guard$
BEGIN
 IF current_database()<>'postgres' OR current_user<>'postgres' OR session_user<>'postgres'
 OR to_regclass('supabase_migrations.schema_migrations') IS NOT NULL
 OR to_regclass('drizzle.__drizzle_migrations') IS NOT NULL
 OR EXISTS (WITH expected(position,source,checksum) AS (SELECT NULL::int,NULL::text,NULL::text WHERE false)
 SELECT FROM expected FULL JOIN verifai_init.baseline_v411 USING(position,source,checksum)
 WHERE expected.position IS NULL OR baseline_v411.position IS NULL)
 THEN RAISE EXCEPTION 'Unexpected migration history. Stop and reconcile'; END IF;
END;
$guard$;
-- 1: docs/database-initialization/baseline/20260522101609_36962a01-4cac-490f-9836-46ed3e0cdffb.sql
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  display_name text,
  role text not null default 'citizen' check (role in ('citizen','journalist','researcher','organization','admin')),
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

create policy "users can read own profile" on public.profiles for select using (auth.uid() = id);
create policy "users can update own profile" on public.profiles for update using (auth.uid() = id);
create policy "users can insert own profile" on public.profiles for insert to authenticated with check (auth.uid() = id AND role <> 'admin');

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
SET search_path = pg_catalog, pg_temp
as $$
begin
  insert into public.profiles (id, email, display_name, role)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data->>'display_name', split_part(new.email, '@', 1)),
    CASE WHEN NEW.raw_user_meta_data->>'role' IN ('journalist','researcher','organization') THEN NEW.raw_user_meta_data->>'role' ELSE 'citizen' END
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (1,'docs/database-initialization/baseline/20260522101609_36962a01-4cac-490f-9836-46ed3e0cdffb.sql','c2204d44c8820ae6e7970b1eb3c7dbfdfec9f82084f2880a4648412146ddf14d');
-- 2: supabase/migrations/20260522101648_fa02e1de-5978-4170-8a8d-32ffdd939503.sql
revoke execute on function public.handle_new_user() from public, anon, authenticated;
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (2,'supabase/migrations/20260522101648_fa02e1de-5978-4170-8a8d-32ffdd939503.sql','60de1c99a2a0b5f504693e7045404398316ac8d4290fac8c5c389dd86bb4b72e');
-- 3: docs/database-initialization/baseline/20260523201247_568aa9d6-0991-4baf-8985-3d6bcc88cf83.sql
-- Prevent users from escalating their own role via UPDATE on profiles.
-- RLS WITH CHECK cannot reference OLD, so enforce via a BEFORE UPDATE trigger.

CREATE OR REPLACE FUNCTION public.prevent_role_change()
RETURNS trigger
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog
AS $$
BEGIN
  IF NEW.role IS DISTINCT FROM OLD.role THEN
    -- Allow only the service role (server-side admin) to change roles.
    IF NOT (
      (current_user = 'service_role' AND
       (NULLIF(current_setting('request.jwt.claims', true), '')::jsonb->>'role') IS NOT DISTINCT FROM 'service_role')
      OR (current_user = session_user AND current_user = 'postgres'
          AND current_setting('verifai.bootstrap_user',true) IS NOT DISTINCT FROM NEW.id::text)
    ) THEN
      RAISE EXCEPTION 'Changing role is not permitted';
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS profiles_prevent_role_change ON public.profiles;
CREATE TRIGGER profiles_prevent_role_change
BEFORE UPDATE ON public.profiles
FOR EACH ROW
EXECUTE FUNCTION public.prevent_role_change();

-- Also tighten the UPDATE policy with an explicit WITH CHECK on ownership.
DROP POLICY IF EXISTS "users can update own profile" ON public.profiles;
CREATE POLICY "users can update own profile"
ON public.profiles
FOR UPDATE
USING (auth.uid() = id)
WITH CHECK (auth.uid() = id);
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (3,'docs/database-initialization/baseline/20260523201247_568aa9d6-0991-4baf-8985-3d6bcc88cf83.sql','d3986c3deaa70db9f1ce13ec50df666c6bc0fd577a14d487b7953b45e4e64b1b');
-- 4: supabase/migrations/20260523201309_7aa63014-c89e-42db-af00-f608f61df2c5.sql
REVOKE EXECUTE ON FUNCTION public.prevent_role_change() FROM PUBLIC, anon, authenticated;
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (4,'supabase/migrations/20260523201309_7aa63014-c89e-42db-af00-f608f61df2c5.sql','7d076494da9e467ad22e26061942c049b99daaa982ded3851f0b0c7d8b2f51e4');
-- 5: supabase/migrations/20260524102409_e0bcd030-cecc-47ef-959d-a39296805ad5.sql
CREATE TABLE public.submission_links (
  key text PRIMARY KEY,
  url text,
  updated_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.submission_links ENABLE ROW LEVEL SECURITY;

CREATE POLICY "anyone can read submission links"
  ON public.submission_links FOR SELECT
  USING (true);

CREATE POLICY "admins can insert submission links"
  ON public.submission_links FOR INSERT
  WITH CHECK (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin'));

CREATE POLICY "admins can update submission links"
  ON public.submission_links FOR UPDATE
  USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin'))
  WITH CHECK (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin'));

INSERT INTO public.submission_links(key) VALUES
  ('youtube'),('github'),('demo'),('figma'),
  ('huggingface'),('api_docs'),('n8n');
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (5,'supabase/migrations/20260524102409_e0bcd030-cecc-47ef-959d-a39296805ad5.sql','d0cccd0af67ec8a8b6d9580ce61a721659e7739dd5c1655cc9748bc11f327722');
-- 6: supabase/migrations/20260526095457_3156ee32-bbd6-4027-a280-f1ac8a7fde89.sql
-- Analyses table
CREATE TABLE public.analyses (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID,
  image_url TEXT NOT NULL,
  original_filename TEXT,
  file_size_bytes INTEGER,
  trust_score INTEGER CHECK (trust_score BETWEEN 0 AND 100),
  fake_probability NUMERIC(5,4),
  real_probability NUMERIC(5,4),
  verdict TEXT,
  verdict_bn TEXT,
  confidence INTEGER,
  model_version TEXT,
  explanation_en TEXT,
  explanation_bn TEXT,
  analysis_time_ms INTEGER,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  expires_at TIMESTAMPTZ NOT NULL DEFAULT (now() + INTERVAL '24 hours')
);

CREATE INDEX idx_analyses_created_at ON public.analyses(created_at DESC);
CREATE INDEX idx_analyses_user_id ON public.analyses(user_id);

ALTER TABLE public.analyses ENABLE ROW LEVEL SECURITY;

CREATE POLICY "anyone can insert analyses"
  ON public.analyses FOR INSERT
  WITH CHECK (true);

CREATE POLICY "users read own or anonymous analyses"
  ON public.analyses FOR SELECT
  USING (auth.uid() = user_id OR user_id IS NULL);

-- Public dashboard view (no PII)
CREATE VIEW public.public_analyses
WITH (security_invoker = true) AS
SELECT id, trust_score, verdict, verdict_bn, confidence, created_at
FROM public.analyses
WHERE created_at > now() - INTERVAL '30 days'
ORDER BY created_at DESC
LIMIT 100;

GRANT SELECT ON public.public_analyses TO anon, authenticated;

-- Storage bucket for uploads (private; signed URLs)
INSERT INTO storage.buckets (id, name, public)
VALUES ('uploads', 'uploads', false)
ON CONFLICT (id) DO NOTHING;

CREATE POLICY "public uploads to uploads bucket"
  ON storage.objects FOR INSERT TO public
  WITH CHECK (bucket_id = 'uploads');

CREATE POLICY "public reads from uploads bucket"
  ON storage.objects FOR SELECT TO public
  USING (bucket_id = 'uploads');
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (6,'supabase/migrations/20260526095457_3156ee32-bbd6-4027-a280-f1ac8a7fde89.sql','d76241c42dbb0c65effadae884ce25c5a5702d45eac3aa1ea8f898a2acb36ab2');
-- 7: supabase/migrations/20260526095525_ff4d6341-289f-4b58-8ed3-0ff180fc10e9.sql
DROP POLICY IF EXISTS "anyone can insert analyses" ON public.analyses;
DROP POLICY IF EXISTS "public uploads to uploads bucket" ON storage.objects;
DROP POLICY IF EXISTS "public reads from uploads bucket" ON storage.objects;
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (7,'supabase/migrations/20260526095525_ff4d6341-289f-4b58-8ed3-0ff180fc10e9.sql','16bcad6fe10f041aee4cbd06a232d6c5cf06dc442e4f03b362e0cddce0341fca');
-- 8: docs/database-initialization/baseline/20260526200330_eca43220-23ea-4340-a20b-160bb0f3afee.sql
-- No vector columns or RAG operations. Leave vector disabled.

-- ============================================================
-- 1. Extend analyses table
-- ============================================================
ALTER TABLE public.analyses
  ADD COLUMN IF NOT EXISTS content_type TEXT DEFAULT 'image',
  ADD COLUMN IF NOT EXISTS is_visible BOOLEAN DEFAULT true,
  ADD COLUMN IF NOT EXISTS human_verdict TEXT DEFAULT 'unreviewed',
  ADD COLUMN IF NOT EXISTS category TEXT DEFAULT 'unclassified',
  ADD COLUMN IF NOT EXISTS source_domain TEXT,
  ADD COLUMN IF NOT EXISTS source_credibility_score INTEGER DEFAULT 50,
  ADD COLUMN IF NOT EXISTS admin_notes TEXT,
  ADD COLUMN IF NOT EXISTS reviewed_by UUID,
  ADD COLUMN IF NOT EXISTS reviewed_at TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS hf_latency_ms INTEGER,
  ADD COLUMN IF NOT EXISTS claude_latency_ms INTEGER;

CREATE INDEX IF NOT EXISTS idx_analyses_created_at ON public.analyses(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_analyses_user_id ON public.analyses(user_id);
CREATE INDEX IF NOT EXISTS idx_analyses_trust_score ON public.analyses(trust_score);
CREATE INDEX IF NOT EXISTS idx_analyses_visible ON public.analyses(is_visible) WHERE is_visible = true;

-- ============================================================
-- 2. Extend profiles table
-- ============================================================
ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS full_name TEXT,
  ADD COLUMN IF NOT EXISTS organization TEXT,
  ADD COLUMN IF NOT EXISTS is_admin BOOLEAN DEFAULT false,
  ADD COLUMN IF NOT EXISTS analyses_count INTEGER DEFAULT 0,
  ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ DEFAULT NOW();

-- Backfill full_name from display_name where missing
UPDATE public.profiles SET full_name = display_name WHERE full_name IS NULL AND display_name IS NOT NULL;

-- ============================================================
-- 3. Admin helper (avoid recursive RLS on profiles)
-- ============================================================
CREATE OR REPLACE FUNCTION public.is_admin(_user_id UUID)
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.profiles
    WHERE id = _user_id
      AND (_user_id=auth.uid() OR current_setting('role',true) IN ('service_role','verifai_gateway')
        OR (current_setting('role',true)='none' AND session_user IN ('service_role','postgres')))
      AND (is_admin = true OR role = 'admin')
  );
$$;

-- ============================================================
-- 4. Presentations table
-- ============================================================
CREATE TABLE IF NOT EXISTS public.presentations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  uploaded_by UUID,
  title TEXT NOT NULL DEFAULT 'VerifAI Presentation',
  description TEXT,
  slide_count INTEGER DEFAULT 0,
  slide_image_urls TEXT[] DEFAULT '{}',
  original_filename TEXT,
  file_size_bytes INTEGER,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

GRANT SELECT ON public.presentations TO anon, authenticated;
GRANT INSERT, UPDATE, DELETE ON public.presentations TO authenticated;
GRANT ALL ON public.presentations TO service_role;

ALTER TABLE public.presentations ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Anyone reads active presentation" ON public.presentations;
CREATE POLICY "Anyone reads active presentation"
  ON public.presentations FOR SELECT
  USING (is_active = true);

DROP POLICY IF EXISTS "Admins manage presentations" ON public.presentations;
CREATE POLICY "Admins manage presentations"
  ON public.presentations FOR ALL
  USING (public.is_admin(auth.uid()))
  WITH CHECK (public.is_admin(auth.uid()));

-- ============================================================
-- 5. Public feed view
-- ============================================================
CREATE OR REPLACE VIEW public.public_feed
WITH (security_invoker = on) AS
SELECT
  a.id,
  a.trust_score,
  a.verdict,
  a.verdict_bn,
  a.confidence,
  a.category,
  a.source_domain,
  a.source_credibility_score,
  a.human_verdict,
  a.created_at
FROM public.analyses a
WHERE a.is_visible = true
  AND a.created_at > NOW() - INTERVAL '30 days'
ORDER BY a.created_at DESC
LIMIT 200;

GRANT SELECT ON public.public_feed TO anon, authenticated;

-- ============================================================
-- 6. RLS policies on analyses
-- ============================================================
GRANT SELECT, INSERT ON public.analyses TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.analyses TO authenticated;
GRANT ALL ON public.analyses TO service_role;

DROP POLICY IF EXISTS "Anyone can submit analysis" ON public.analyses;
CREATE POLICY "Anyone can submit analysis"
  ON public.analyses FOR INSERT
  WITH CHECK (true);

DROP POLICY IF EXISTS "Admins manage analyses" ON public.analyses;
CREATE POLICY "Admins manage analyses"
  ON public.analyses FOR ALL
  USING (public.is_admin(auth.uid()))
  WITH CHECK (public.is_admin(auth.uid()));

-- ============================================================
-- 7. Profiles admin read policy
-- ============================================================
DROP POLICY IF EXISTS "Admins read all profiles" ON public.profiles;
CREATE POLICY "Admins read all profiles"
  ON public.profiles FOR SELECT
  USING (public.is_admin(auth.uid()));

-- ============================================================
-- 8. Update handle_new_user to also set full_name
-- ============================================================
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
BEGIN
  INSERT INTO public.profiles (id, email, display_name, full_name, role)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'display_name', NEW.raw_user_meta_data->>'full_name', split_part(NEW.email, '@', 1)),
    COALESCE(NEW.raw_user_meta_data->>'full_name', NEW.raw_user_meta_data->>'display_name', split_part(NEW.email, '@', 1)),
    CASE WHEN NEW.raw_user_meta_data->>'role' IN ('journalist','researcher','organization') THEN NEW.raw_user_meta_data->>'role' ELSE 'citizen' END
  )
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- No client profile creation, including between installer stages.
DROP POLICY IF EXISTS "users can insert own profile" ON public.profiles;
REVOKE INSERT ON public.profiles FROM PUBLIC, anon, authenticated;
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (8,'docs/database-initialization/baseline/20260526200330_eca43220-23ea-4340-a20b-160bb0f3afee.sql','67d55232532b18b0ca0455c7f0016e75eeef5f7bcbdc416401ef7ccfc0b4fc8a');
-- 9: docs/database-initialization/baseline/20260526201810_dec54695-58c5-4b37-a06a-7adc03d84086.sql
-- 1) Fix PRIVILEGE_ESCALATION: prevent users from elevating is_admin or role
CREATE OR REPLACE FUNCTION public.prevent_role_change()
RETURNS trigger
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path TO pg_catalog
AS $function$
BEGIN
  IF (NEW.role IS DISTINCT FROM OLD.role) OR (NEW.is_admin IS DISTINCT FROM OLD.is_admin) THEN
    IF NOT (
      (current_user = 'service_role' AND
       (NULLIF(current_setting('request.jwt.claims', true), '')::jsonb->>'role') IS NOT DISTINCT FROM 'service_role')
      OR (current_user = session_user AND current_user = 'postgres'
          AND current_setting('verifai.bootstrap_user',true) IS NOT DISTINCT FROM NEW.id::text)
    ) THEN
      RAISE EXCEPTION 'Changing role or is_admin is not permitted';
    END IF;
  END IF;
  RETURN NEW;
END;
$function$;

DROP TRIGGER IF EXISTS profiles_prevent_role_change ON public.profiles;
DROP TRIGGER IF EXISTS prevent_role_change_trg ON public.profiles;
CREATE TRIGGER prevent_role_change_trg
BEFORE UPDATE ON public.profiles
FOR EACH ROW
EXECUTE FUNCTION public.prevent_role_change();

-- Belt-and-suspenders: revoke column-level UPDATE on sensitive columns
REVOKE UPDATE (role, is_admin) ON public.profiles FROM authenticated, anon;

-- 2) Fix EXPOSED_SENSITIVE_DATA: hide admin/operational columns from non-admin readers
REVOKE SELECT ON public.analyses FROM anon, authenticated;
GRANT SELECT (
  id, user_id, image_url, original_filename, file_size_bytes,
  trust_score, fake_probability, real_probability, verdict, verdict_bn,
  confidence, model_version, explanation_en, explanation_bn,
  analysis_time_ms, created_at, expires_at, content_type, is_visible, category
) ON public.analyses TO anon, authenticated;

-- 3) Fix MISSING_STORAGE_RLS: lock down 'uploads' bucket
DROP POLICY IF EXISTS "uploads_select_own" ON storage.objects;
DROP POLICY IF EXISTS "uploads_insert_own" ON storage.objects;
DROP POLICY IF EXISTS "uploads_update_own" ON storage.objects;
DROP POLICY IF EXISTS "uploads_delete_own" ON storage.objects;

CREATE POLICY "uploads_select_own" ON storage.objects
FOR SELECT TO authenticated
USING (bucket_id = 'uploads' AND auth.uid()::text = (storage.foldername(name))[1] AND owner_id = auth.uid()::text AND name ~ '^[^/]+/.+');

CREATE POLICY "uploads_insert_own" ON storage.objects
FOR INSERT TO authenticated
WITH CHECK (bucket_id = 'uploads' AND auth.uid()::text = (storage.foldername(name))[1] AND owner_id = auth.uid()::text AND name ~ '^[^/]+/.+');

CREATE POLICY "uploads_update_own" ON storage.objects
FOR UPDATE TO authenticated
USING (bucket_id = 'uploads' AND auth.uid()::text = (storage.foldername(name))[1] AND owner_id = auth.uid()::text AND name ~ '^[^/]+/.+');

CREATE POLICY "uploads_delete_own" ON storage.objects
FOR DELETE TO authenticated
USING (bucket_id = 'uploads' AND auth.uid()::text = (storage.foldername(name))[1] AND owner_id = auth.uid()::text AND name ~ '^[^/]+/.+');

-- 4) Fix SECURITY DEFINER executable: revoke EXECUTE from public roles for our app-defined definer fns
REVOKE EXECUTE ON FUNCTION public.is_admin(uuid) FROM anon, authenticated, public;
REVOKE EXECUTE ON FUNCTION public.handle_new_user() FROM anon, authenticated, public;
REVOKE EXECUTE ON FUNCTION public.prevent_role_change() FROM anon, authenticated, public;
-- is_admin is referenced from RLS policies; Postgres evaluates the function with the policy owner's privileges,
-- so revoking EXECUTE from end-user roles does not break RLS checks.
;
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (9,'docs/database-initialization/baseline/20260526201810_dec54695-58c5-4b37-a06a-7adc03d84086.sql','776867212825ab047177ee5f8a7237ad3686f20c5b0f80d0f213bb1da2c41bae');
-- 10: docs/database-initialization/baseline/20260526202844_eef62ee5-ca8e-4b2d-a19c-bef6ae115de2.sql
-- Privileges are never inferred from an email address.
-- Public read for presentations folder
CREATE POLICY "Public read presentations folder"
ON storage.objects FOR SELECT
USING (bucket_id = 'uploads' AND (storage.foldername(name))[1] = 'presentations');

-- Admin write for presentations folder
CREATE POLICY "Admins upload presentations"
ON storage.objects FOR INSERT
WITH CHECK (
  bucket_id = 'uploads'
  AND (storage.foldername(name))[1] = 'presentations'
  AND public.is_admin(auth.uid())
);

CREATE POLICY "Admins update presentations"
ON storage.objects FOR UPDATE
USING (
  bucket_id = 'uploads'
  AND (storage.foldername(name))[1] = 'presentations'
  AND public.is_admin(auth.uid())
);

CREATE POLICY "Admins delete presentations"
ON storage.objects FOR DELETE
USING (
  bucket_id = 'uploads'
  AND (storage.foldername(name))[1] = 'presentations'
  AND public.is_admin(auth.uid())
);
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (10,'docs/database-initialization/baseline/20260526202844_eef62ee5-ca8e-4b2d-a19c-bef6ae115de2.sql','0aa196baf894398111e141145c2f7d38744b278ef5036465ebe6a1aa0178b5ec');
-- 11: supabase/migrations/20260526204249_02268c22-b607-4d4c-8602-ff95b90d230d.sql
GRANT SELECT, INSERT, UPDATE ON public.profiles TO authenticated;
GRANT SELECT ON public.profiles TO anon;
GRANT ALL ON public.profiles TO service_role;
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (11,'supabase/migrations/20260526204249_02268c22-b607-4d4c-8602-ff95b90d230d.sql','f918398786f86a29b2f14c2d89ed8c8a18db5d9fab078f5ef16b5b16f0aed67f');
-- 12: supabase/migrations/20260527083443_68dc1fdb-a05d-4b27-9f24-9b72742a3650.sql
GRANT EXECUTE ON FUNCTION public.is_admin(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.is_admin(uuid) TO service_role;
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (12,'supabase/migrations/20260527083443_68dc1fdb-a05d-4b27-9f24-9b72742a3650.sql','711e58c63b2460d05f9487bd2b712018b942c39f69af02b68c11b6696041fe48');
-- 13: supabase/migrations/20260527083521_0eced833-a396-4772-b769-15ccc8fbaf49.sql
REVOKE EXECUTE ON FUNCTION public.is_admin(uuid) FROM authenticated;
REVOKE EXECUTE ON FUNCTION public.is_admin(uuid) FROM anon;
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (13,'supabase/migrations/20260527083521_0eced833-a396-4772-b769-15ccc8fbaf49.sql','c30cb7b4f06a6be07ea7de764cbf0520abf90d6efad08681b79c4f2350c60615');
-- 14: supabase/migrations/20260527090603_bfe91305-dcc8-4c05-a394-313e2c7b5ec2.sql
INSERT INTO storage.buckets (id, name, public) VALUES ('presentations', 'presentations', true) ON CONFLICT (id) DO UPDATE SET public = true;

CREATE POLICY "Presentations are publicly viewable"
ON storage.objects FOR SELECT
USING (bucket_id = 'presentations');

CREATE POLICY "Authenticated users can upload presentations"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (bucket_id = 'presentations');

CREATE POLICY "Authenticated users can update presentations"
ON storage.objects FOR UPDATE
TO authenticated
USING (bucket_id = 'presentations');

CREATE POLICY "Authenticated users can delete presentations"
ON storage.objects FOR DELETE
TO authenticated
USING (bucket_id = 'presentations');
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (14,'supabase/migrations/20260527090603_bfe91305-dcc8-4c05-a394-313e2c7b5ec2.sql','def1e35ec65e23a0a604f69d2fcc28a99348996142fb9e9b910fc677be20d8db');
-- 15: docs/database-initialization/baseline/20260527092107_68b81778-584a-4b9b-b76f-538e8a491d6f.sql
-- Keep this version in sequence. Email verification belongs exclusively to Supabase Auth.
SELECT 1 AS confirmation_managed_by_auth;
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (15,'docs/database-initialization/baseline/20260527092107_68b81778-584a-4b9b-b76f-538e8a491d6f.sql','ecc64d9b5733dbf926dd0a2836278517510dcda32d166f4fe1d58ed0368acd7d');
-- 16: supabase/migrations/20260527093828_fb9251c1-a7d4-4f9b-95f3-65fdf945187d.sql
DROP POLICY IF EXISTS "Authenticated users can upload presentations" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can update presentations" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can delete presentations" ON storage.objects;

CREATE POLICY "Presentations upload by authenticated"
ON storage.objects FOR INSERT TO authenticated
WITH CHECK (bucket_id = 'presentations');

CREATE POLICY "Presentations update by authenticated"
ON storage.objects FOR UPDATE TO authenticated
USING (bucket_id = 'presentations')
WITH CHECK (bucket_id = 'presentations');

CREATE POLICY "Presentations delete by authenticated"
ON storage.objects FOR DELETE TO authenticated
USING (bucket_id = 'presentations');
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (16,'supabase/migrations/20260527093828_fb9251c1-a7d4-4f9b-95f3-65fdf945187d.sql','72b219e935b58381f0da2326d39e7a51ea06faa2ff01ce3cb38346bdbe5cd1c0');
-- 17: supabase/migrations/20260527102640_74207224-de6b-49d6-9653-9b44495b686b.sql
-- Remove stale/conflicting storage policies that referenced the old uploads/presentations folder
DROP POLICY IF EXISTS "Admins upload presentations" ON storage.objects;
DROP POLICY IF EXISTS "Admins update presentations" ON storage.objects;
DROP POLICY IF EXISTS "Admins delete presentations" ON storage.objects;
DROP POLICY IF EXISTS "Public read presentations folder" ON storage.objects;

-- Ensure the presentations bucket is public for read
UPDATE storage.buckets SET public = true WHERE id = 'presentations';
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (17,'supabase/migrations/20260527102640_74207224-de6b-49d6-9653-9b44495b686b.sql','4f422b51361d77a85251191febc8c9c0a8887ceaf81eac193cd1c6b5767b9329');
-- 18: supabase/migrations/20260527133055_07044a9f-d7d0-4dce-92b7-15bb5723bc5d.sql
GRANT EXECUTE ON FUNCTION public.is_admin(uuid) TO anon, authenticated, service_role;
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (18,'supabase/migrations/20260527133055_07044a9f-d7d0-4dce-92b7-15bb5723bc5d.sql','b9cdef1fe62cb09bf5f3574bd760882ed75d246ad13d3a25060b11c4ee97275b');
-- 19: supabase/migrations/20260529141444_ff16599e-29c6-4f2d-9797-d84f8ea19eb9.sql
-- Reports of suspicious analyses
CREATE TABLE public.analysis_reports (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  analysis_id UUID NOT NULL,
  reporter_id UUID,
  reporter_email TEXT,
  reason TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'open',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

GRANT SELECT, INSERT ON public.analysis_reports TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.analysis_reports TO authenticated;
GRANT ALL ON public.analysis_reports TO service_role;

ALTER TABLE public.analysis_reports ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can submit a report"
  ON public.analysis_reports FOR INSERT
  WITH CHECK (true);

CREATE POLICY "Admins read reports"
  ON public.analysis_reports FOR SELECT
  USING (public.is_admin(auth.uid()));

CREATE POLICY "Admins manage reports"
  ON public.analysis_reports FOR UPDATE
  USING (public.is_admin(auth.uid()))
  WITH CHECK (public.is_admin(auth.uid()));

CREATE INDEX idx_analysis_reports_analysis_id ON public.analysis_reports(analysis_id);
CREATE INDEX idx_analysis_reports_created_at ON public.analysis_reports(created_at DESC);

-- Add pptx/pdf download URLs to presentations
ALTER TABLE public.presentations
  ADD COLUMN IF NOT EXISTS pptx_url TEXT,
  ADD COLUMN IF NOT EXISTS pdf_url TEXT;
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (19,'supabase/migrations/20260529141444_ff16599e-29c6-4f2d-9797-d84f8ea19eb9.sql','449c79f8f8280eb62d60fbb7e6904e2324f22fb5f8588714f70bb28fa3167687');
-- 20: supabase/migrations/20260530065309_015b59c3-5164-4e5e-a130-1fee4263db5d.sql
-- docs_config: singleton row controlling /docs visibility
CREATE TABLE public.docs_config (
  id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  is_enabled boolean NOT NULL DEFAULT true,
  schedule_enabled boolean NOT NULL DEFAULT true,
  starts_at timestamptz NOT NULL DEFAULT '2026-06-09 18:00:00+00', -- 2026-06-10 00:00 Asia/Dhaka
  ends_at timestamptz NOT NULL DEFAULT '2026-06-14 17:59:00+00',   -- 2026-06-14 23:59 Asia/Dhaka
  unavailable_message text NOT NULL DEFAULT 'VerifAI documentation is currently unavailable. Please check back during the published window.',
  updated_at timestamptz NOT NULL DEFAULT now(),
  updated_by uuid
);

GRANT SELECT ON public.docs_config TO anon, authenticated;
GRANT ALL ON public.docs_config TO service_role;
GRANT INSERT, UPDATE, DELETE ON public.docs_config TO authenticated;

ALTER TABLE public.docs_config ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone reads docs_config" ON public.docs_config FOR SELECT USING (true);
CREATE POLICY "Admins manage docs_config" ON public.docs_config FOR ALL
  USING (public.is_admin(auth.uid())) WITH CHECK (public.is_admin(auth.uid()));

INSERT INTO public.docs_config (id) VALUES (gen_random_uuid());

-- team_members: pitch deck team grid
CREATE TABLE public.team_members (
  id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  full_name text NOT NULL,
  role text NOT NULL,
  email text,
  avatar_url text,
  bio text,
  social_links jsonb NOT NULL DEFAULT '{}'::jsonb,
  sort_order integer NOT NULL DEFAULT 0,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

GRANT SELECT ON public.team_members TO anon, authenticated;
GRANT ALL ON public.team_members TO service_role;
GRANT INSERT, UPDATE, DELETE ON public.team_members TO authenticated;

ALTER TABLE public.team_members ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone reads active team members" ON public.team_members FOR SELECT USING (is_active = true);
CREATE POLICY "Admins manage team_members" ON public.team_members FOR ALL
  USING (public.is_admin(auth.uid())) WITH CHECK (public.is_admin(auth.uid()));

-- docs_sections: admin-editable section copy (markdown)
CREATE TABLE public.docs_sections (
  id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  section_key text NOT NULL UNIQUE,
  title text NOT NULL,
  body_md text NOT NULL DEFAULT '',
  is_published boolean NOT NULL DEFAULT true,
  updated_at timestamptz NOT NULL DEFAULT now(),
  updated_by uuid
);

GRANT SELECT ON public.docs_sections TO anon, authenticated;
GRANT ALL ON public.docs_sections TO service_role;
GRANT INSERT, UPDATE, DELETE ON public.docs_sections TO authenticated;

ALTER TABLE public.docs_sections ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone reads published sections" ON public.docs_sections FOR SELECT USING (is_published = true);
CREATE POLICY "Admins manage docs_sections" ON public.docs_sections FOR ALL
  USING (public.is_admin(auth.uid())) WITH CHECK (public.is_admin(auth.uid()));

-- Public bucket for team avatars
INSERT INTO storage.buckets (id, name, public)
VALUES ('team-avatars', 'team-avatars', true)
ON CONFLICT (id) DO NOTHING;

CREATE POLICY "Public read team avatars" ON storage.objects FOR SELECT USING (bucket_id = 'team-avatars');
CREATE POLICY "Admins write team avatars" ON storage.objects FOR INSERT
  WITH CHECK (bucket_id = 'team-avatars' AND public.is_admin(auth.uid()));
CREATE POLICY "Admins update team avatars" ON storage.objects FOR UPDATE
  USING (bucket_id = 'team-avatars' AND public.is_admin(auth.uid()));
CREATE POLICY "Admins delete team avatars" ON storage.objects FOR DELETE
  USING (bucket_id = 'team-avatars' AND public.is_admin(auth.uid()));
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (20,'supabase/migrations/20260530065309_015b59c3-5164-4e5e-a130-1fee4263db5d.sql','6008daf025b4d0243eb48a7fb054124e55fd4494874df0faf8dcf247d18b9e85');
-- 21: docs/database-initialization/baseline/20260530151138_89e9ad27-5690-4d3b-b270-b0ac56e1e912.sql
CREATE OR REPLACE FUNCTION public.docs_publicly_available()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
  SELECT COALESCE((
    SELECT
      is_enabled
      AND (
        NOT schedule_enabled
        OR now() BETWEEN starts_at AND ends_at
      )
    FROM public.docs_config
    ORDER BY updated_at DESC
    LIMIT 1
  ), false);
$$;

GRANT EXECUTE ON FUNCTION public.docs_publicly_available() TO anon, authenticated, service_role;

DROP POLICY IF EXISTS "Anyone reads published sections" ON public.docs_sections;
CREATE POLICY "Public reads published docs sections only when visible"
ON public.docs_sections
FOR SELECT
TO public
USING (
  is_published = true
  AND (public.docs_publicly_available() OR public.is_admin(auth.uid()))
);

DROP POLICY IF EXISTS "Anyone reads active team members" ON public.team_members;
CREATE POLICY "Public reads active team members only when docs visible"
ON public.team_members
FOR SELECT
TO public
USING (
  is_active = true
  AND (public.docs_publicly_available() OR public.is_admin(auth.uid()))
);

DROP POLICY IF EXISTS "Anyone reads active presentation" ON public.presentations;
CREATE POLICY "Public reads active presentations only when docs visible"
ON public.presentations
FOR SELECT
TO public
USING (
  is_active = true
  AND (public.docs_publicly_available() OR public.is_admin(auth.uid()))
);
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (21,'docs/database-initialization/baseline/20260530151138_89e9ad27-5690-4d3b-b270-b0ac56e1e912.sql','6cf34809964eab053736064eee32de04869f2c08fbd2f6b74e91c33e1cb4726a');
-- 22: docs/database-initialization/baseline/20260530151215_786bd136-fbc7-4225-bf5f-231a371c4f83.sql
CREATE OR REPLACE FUNCTION public.docs_publicly_available()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY INVOKER
SET search_path = pg_catalog, pg_temp
AS $$
  SELECT COALESCE((
    SELECT
      is_enabled
      AND (
        NOT schedule_enabled
        OR now() BETWEEN starts_at AND ends_at
      )
    FROM public.docs_config
    ORDER BY updated_at DESC
    LIMIT 1
  ), false);
$$;

GRANT EXECUTE ON FUNCTION public.docs_publicly_available() TO anon, authenticated, service_role;
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (22,'docs/database-initialization/baseline/20260530151215_786bd136-fbc7-4225-bf5f-231a371c4f83.sql','577be6868fe08a494c4f8b4ccd7c907bc7f3a6e5bbc1448c562a998e6e28e067');
-- 23: docs/database-initialization/baseline/20260606203436_ed6d884c-85ab-4d78-9a78-d99d0bbd3db0.sql
CREATE TABLE public.community_posts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  username_anon text NOT NULL,
  body text NOT NULL CHECK (char_length(body) BETWEEN 1 AND 500),
  tags text[] NOT NULL DEFAULT '{}',
  support_count int NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now()
);

GRANT SELECT, INSERT ON public.community_posts TO anon, authenticated;
GRANT UPDATE (support_count) ON public.community_posts TO anon, authenticated;
GRANT ALL ON public.community_posts TO service_role;

ALTER TABLE public.community_posts ENABLE ROW LEVEL SECURITY;

CREATE POLICY "anyone can read posts"
  ON public.community_posts FOR SELECT
  USING (true);

CREATE POLICY "anyone can create posts"
  ON public.community_posts FOR INSERT
  WITH CHECK (
    char_length(body) BETWEEN 1 AND 500
    AND (array_length(tags, 1) IS NULL OR array_length(tags, 1) <= 8)
  );

CREATE POLICY "anyone can increment support"
  ON public.community_posts FOR UPDATE
  USING (true)
  WITH CHECK (true);
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (23,'docs/database-initialization/baseline/20260606203436_ed6d884c-85ab-4d78-9a78-d99d0bbd3db0.sql','a93ab30565dcc042b5e0e807b3188ba94230a7ad3b0c44e867872d058ca27de9');
-- 24: supabase/migrations/20260606204433_422b7971-0183-49fb-a53f-556e7b2cddce.sql
DROP POLICY IF EXISTS "users read own or anonymous analyses" ON public.analyses;
CREATE POLICY "users read own analyses" ON public.analyses
  FOR SELECT USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "admins can insert submission links" ON public.submission_links;
DROP POLICY IF EXISTS "admins can update submission links" ON public.submission_links;
CREATE POLICY "admins can insert submission links" ON public.submission_links
  FOR INSERT WITH CHECK (public.is_admin(auth.uid()));
CREATE POLICY "admins can update submission links" ON public.submission_links
  FOR UPDATE USING (public.is_admin(auth.uid())) WITH CHECK (public.is_admin(auth.uid()));
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (24,'supabase/migrations/20260606204433_422b7971-0183-49fb-a53f-556e7b2cddce.sql','ba70d98a3e83753cf3d9e892cb7da1ba21e00df566805205e345464192c859ad');
-- 25: docs/database-initialization/baseline/20260608153357_69e5e078-2271-41f7-af8f-32ff8f44e046.sql
-- 1) Profiles: prevent self privilege escalation via RLS WITH CHECK
DROP POLICY IF EXISTS "users can update own profile" ON public.profiles;
CREATE POLICY "users can update own profile"
ON public.profiles
FOR UPDATE
USING (auth.uid() = id)
WITH CHECK (
  auth.uid() = id
  AND role = (SELECT p.role FROM public.profiles p WHERE p.id = auth.uid())
  AND is_admin = (SELECT p.is_admin FROM public.profiles p WHERE p.id = auth.uid())
);

-- 2) Community posts: restrict UPDATE so only support_count may change, by +1
DROP POLICY IF EXISTS "anyone can increment support" ON public.community_posts;

CREATE OR REPLACE FUNCTION public.prevent_community_post_tampering()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
BEGIN
  IF NEW.body IS DISTINCT FROM OLD.body
     OR NEW.tags IS DISTINCT FROM OLD.tags
     OR NEW.username_anon IS DISTINCT FROM OLD.username_anon
     OR NEW.created_at IS DISTINCT FROM OLD.created_at
     OR NEW.id IS DISTINCT FROM OLD.id THEN
    RAISE EXCEPTION 'Only support_count can be updated on community posts';
  END IF;
  IF NEW.support_count <> OLD.support_count + 1 THEN
    RAISE EXCEPTION 'support_count can only be incremented by 1';
  END IF;
  RETURN NEW;
END;
$$;
REVOKE EXECUTE ON FUNCTION public.prevent_community_post_tampering() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS trg_prevent_community_post_tampering ON public.community_posts;
CREATE TRIGGER trg_prevent_community_post_tampering
BEFORE UPDATE ON public.community_posts
FOR EACH ROW EXECUTE FUNCTION public.prevent_community_post_tampering();

CREATE POLICY "anyone can increment support"
ON public.community_posts
FOR UPDATE
USING (true)
WITH CHECK (true);

-- 3) Storage: restrict presentations bucket writes to admins
DROP POLICY IF EXISTS "Presentations upload by authenticated" ON storage.objects;
DROP POLICY IF EXISTS "Presentations update by authenticated" ON storage.objects;
DROP POLICY IF EXISTS "Presentations delete by authenticated" ON storage.objects;

CREATE POLICY "Presentations upload by admins"
ON storage.objects FOR INSERT TO authenticated
WITH CHECK (bucket_id = 'presentations' AND public.is_admin(auth.uid()));

CREATE POLICY "Presentations update by admins"
ON storage.objects FOR UPDATE TO authenticated
USING (bucket_id = 'presentations' AND public.is_admin(auth.uid()))
WITH CHECK (bucket_id = 'presentations' AND public.is_admin(auth.uid()));

CREATE POLICY "Presentations delete by admins"
ON storage.objects FOR DELETE TO authenticated
USING (bucket_id = 'presentations' AND public.is_admin(auth.uid()));
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (25,'docs/database-initialization/baseline/20260608153357_69e5e078-2271-41f7-af8f-32ff8f44e046.sql','83db4dfd9eb851ae50f952e740629951af02f28523cd0409456b01fde0521ecc');
-- 26: supabase/migrations/20260609200655_9f0f3cd2-fad1-4121-b66a-cc5b69c3a00e.sql
-- Fix 1: analyses INSERT - prevent ownership spoofing
DROP POLICY IF EXISTS "Anyone can submit analysis" ON public.analyses;
CREATE POLICY "Anyone can submit analysis" ON public.analyses
  FOR INSERT WITH CHECK (user_id IS NULL OR user_id = auth.uid());

-- Fix 2: community_posts UPDATE - tighten policy (trigger already enforces, add belt-and-suspenders)
DROP POLICY IF EXISTS "anyone can increment support" ON public.community_posts;
CREATE POLICY "anyone can increment support" ON public.community_posts
  FOR UPDATE USING (true) WITH CHECK (true);
-- Trigger prevent_community_post_tampering enforces only support_count +1 changes

-- Fix 3: profiles UPDATE - prevent email tampering
DROP POLICY IF EXISTS "users can update own profile" ON public.profiles;
CREATE POLICY "users can update own profile" ON public.profiles
  FOR UPDATE USING (auth.uid() = id)
  WITH CHECK (
    auth.uid() = id
    AND role = (SELECT p.role FROM public.profiles p WHERE p.id = auth.uid())
    AND is_admin = (SELECT p.is_admin FROM public.profiles p WHERE p.id = auth.uid())
    AND email = (SELECT p.email FROM public.profiles p WHERE p.id = auth.uid())
  );
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (26,'supabase/migrations/20260609200655_9f0f3cd2-fad1-4121-b66a-cc5b69c3a00e.sql','ff4fbae54378ee0175929d3d06ce3e380b26e4ba572af444632b10fb73db96e6');
-- 27: docs/database-initialization/baseline/20260611054321_4f5bef76-eee2-4523-8d62-e28b8e36de03.sql
-- Drop the overly permissive UPDATE policy
DROP POLICY IF EXISTS "anyone can increment support" ON public.community_posts;

-- Atomic, safe increment via SECURITY DEFINER function
CREATE OR REPLACE FUNCTION public.increment_community_support(post_id uuid)
RETURNS integer
LANGUAGE sql
SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
  UPDATE public.community_posts
     SET support_count = support_count + 1
   WHERE id = post_id
  RETURNING support_count;
$$;

REVOKE ALL ON FUNCTION public.increment_community_support(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.increment_community_support(uuid) TO anon, authenticated;
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (27,'docs/database-initialization/baseline/20260611054321_4f5bef76-eee2-4523-8d62-e28b8e36de03.sql','fab88e6538e4b216ae97a6fe6c2c1a0b006a54c38d4a337b7d0b10a3072a989a');
-- 28: supabase/migrations/20260611065655_c6cf9b1d-250c-49c3-822d-008e1bde087c.sql
CREATE TABLE public.feature_waitlist (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email text NOT NULL,
  source text NOT NULL CHECK (source IN ('extension','telegram','protect')),
  user_agent text,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (email, source)
);

GRANT INSERT ON public.feature_waitlist TO anon, authenticated;
GRANT ALL ON public.feature_waitlist TO service_role;

ALTER TABLE public.feature_waitlist ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can join the waitlist"
  ON public.feature_waitlist
  FOR INSERT
  TO anon, authenticated
  WITH CHECK (
    email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'
    AND length(email) <= 320
    AND source IN ('extension','telegram','protect')
  );
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (28,'supabase/migrations/20260611065655_c6cf9b1d-250c-49c3-822d-008e1bde087c.sql','e91074a0f8e2a135aca26f8afc02b69fd781b0fd2440b60243dfeef317d5bdd4');
REVOKE UPDATE,DELETE,TRUNCATE ON public.community_posts FROM PUBLIC,anon,authenticated;
REVOKE UPDATE(support_count) ON public.community_posts FROM PUBLIC,anon,authenticated;
REVOKE EXECUTE ON FUNCTION public.handle_new_user(),public.prevent_community_post_tampering(),public.prevent_role_change() FROM PUBLIC,anon,authenticated,service_role;
REVOKE EXECUTE ON FUNCTION public.is_admin(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.is_admin(uuid) TO anon,authenticated,service_role;
CREATE POLICY post_identity ON public.community_posts AS RESTRICTIVE FOR INSERT TO anon,authenticated
 WITH CHECK (support_count=0 AND (user_id IS NULL OR user_id=auth.uid()));
REVOKE INSERT,UPDATE,DELETE ON public.profiles FROM PUBLIC,anon,authenticated,service_role;
GRANT UPDATE(display_name,full_name,organization) ON public.profiles TO authenticated,service_role;

REVOKE TRUNCATE,REFERENCES,TRIGGER ON public.profiles,public.submission_links,public.analyses,public.presentations,public.analysis_reports,public.docs_config,public.team_members,public.docs_sections,public.community_posts,public.feature_waitlist FROM PUBLIC,anon,authenticated,service_role;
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
SELECT position,source,checksum FROM verifai_init.baseline_v411 WHERE position>0 ORDER BY position;
COMMIT;
