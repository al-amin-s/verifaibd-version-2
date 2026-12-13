# Source statement privilege review · minimum categories, additional dependencies may apply

| Source | Type | Authority | Statement prefix |
|---|---|---|---|
| 1 @ byte 1 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.profiles (id uuid PRIMARY KEY REFERENCES auth.users (id) ON DELETE CASCADE, email text, display_name |
| 1 @ byte 303 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY  |
| 1 @ byte 359 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "users can read own profile" ON public.profiles AS PERMISSIVE FOR select TO PUBLIC USING (auth.uid() = id) |
| 1 @ byte 457 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "users can update own profile" ON public.profiles AS PERMISSIVE FOR update TO PUBLIC USING (auth.uid() = i |
| 1 @ byte 557 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "users can insert own profile" ON public.profiles AS PERMISSIVE FOR insert TO authenticated WITH CHECK (au |
| 1 @ byte 700 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE OR REPLACE FUNCTION public.handle_new_user() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path TO |
| 1 @ byte 1245 | DropStmt | Auth/Storage owner or delegated rights | DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users |
| 1 @ byte 1304 | CreateTrigStmt | Auth/Storage owner or delegated rights | CREATE TRIGGER on_auth_user_created AFTER INSERT ON auth.users FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user() |
| 2 @ byte 0 | GrantStmt | Object owner or grant option | REVOKE EXECUTE ON FUNCTION public.handle_new_user () FROM PUBLIC, anon, authenticated |
| 3 @ byte 153 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE OR REPLACE FUNCTION public.prevent_role_change() RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_pat |
| 3 @ byte 866 | DropStmt | Object owner or delegated DDL rights | DROP TRIGGER IF EXISTS profiles_prevent_role_change ON public.profiles |
| 3 @ byte 938 | CreateTrigStmt | Object owner or delegated DDL rights | CREATE TRIGGER profiles_prevent_role_change BEFORE UPDATE ON public.profiles FOR EACH ROW EXECUTE PROCEDURE public.preve |
| 3 @ byte 1152 | DropStmt | Object owner or delegated DDL rights | DROP POLICY IF EXISTS "users can update own profile" ON public.profiles |
| 3 @ byte 1225 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "users can update own profile" ON public.profiles AS PERMISSIVE FOR update TO PUBLIC USING (auth.uid() = i |
| 4 @ byte 0 | GrantStmt | Object owner or grant option | REVOKE EXECUTE ON FUNCTION public.prevent_role_change () FROM PUBLIC, anon, authenticated |
| 5 @ byte 0 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.submission_links (key text PRIMARY KEY, url text, updated_at timestamptz NOT NULL DEFAULT now()) |
| 5 @ byte 127 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.submission_links ENABLE ROW LEVEL SECURITY  |
| 5 @ byte 191 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "anyone can read submission links" ON public.submission_links AS PERMISSIVE FOR select TO PUBLIC USING (TR |
| 5 @ byte 297 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "admins can insert submission links" ON public.submission_links AS PERMISSIVE FOR insert TO PUBLIC WITH CH |
| 5 @ byte 485 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "admins can update submission links" ON public.submission_links AS PERMISSIVE FOR update TO PUBLIC USING ( |
| 5 @ byte 763 | InsertStmt | Data writer subject to RLS | INSERT INTO public.submission_links (key) VALUES ('youtube'), ('github'), ('demo'), ('figma'), ('huggingface'), ('api_do |
| 6 @ byte 19 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.analyses (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), user_id uuid, image_url text NOT NULL, orig |
| 6 @ byte 600 | IndexStmt | Object owner or delegated DDL rights | CREATE INDEX idx_analyses_created_at ON public.analyses (created_at DESC) |
| 6 @ byte 674 | IndexStmt | Object owner or delegated DDL rights | CREATE INDEX idx_analyses_user_id ON public.analyses (user_id) |
| 6 @ byte 738 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.analyses ENABLE ROW LEVEL SECURITY  |
| 6 @ byte 794 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "anyone can insert analyses" ON public.analyses AS PERMISSIVE FOR insert TO PUBLIC WITH CHECK (TRUE) |
| 6 @ byte 891 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "users read own or anonymous analyses" ON public.analyses AS PERMISSIVE FOR select TO PUBLIC USING (auth.u |
| 6 @ byte 1062 | ViewStmt | Schema CREATE and referenced object rights | CREATE VIEW public.public_analyses WITH (security_invoker = true) AS SELECT id, trust_score, verdict, verdict_bn, confid |
| 6 @ byte 1303 | GrantStmt | Object owner or grant option | GRANT SELECT ON TABLE public.public_analyses TO anon, authenticated |
| 6 @ byte 1420 | InsertStmt | Auth/Storage owner or delegated rights | INSERT INTO storage.buckets (id, name, public) VALUES ('uploads', 'uploads', FALSE) ON CONFLICT (id) DO NOTHING |
| 6 @ byte 1534 | CreatePolicyStmt | Auth/Storage owner or delegated rights | CREATE POLICY "public uploads to uploads bucket" ON storage.objects AS PERMISSIVE FOR insert TO PUBLIC WITH CHECK (bucke |
| 6 @ byte 1664 | CreatePolicyStmt | Auth/Storage owner or delegated rights | CREATE POLICY "public reads from uploads bucket" ON storage.objects AS PERMISSIVE FOR select TO PUBLIC USING (bucket_id  |
| 7 @ byte 1 | DropStmt | Object owner or delegated DDL rights | DROP POLICY IF EXISTS "anyone can insert analyses" ON public.analyses |
| 7 @ byte 72 | DropStmt | Auth/Storage owner or delegated rights | DROP POLICY IF EXISTS "public uploads to uploads bucket" ON storage.objects |
| 7 @ byte 149 | DropStmt | Auth/Storage owner or delegated rights | DROP POLICY IF EXISTS "public reads from uploads bucket" ON storage.objects |
| 8 @ byte 221 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.analyses ADD COLUMN IF NOT EXISTS content_type text DEFAULT 'image', ADD COLUMN IF NOT EXISTS is_visi |
| 8 @ byte 870 | IndexStmt | Object owner or delegated DDL rights | CREATE INDEX IF NOT EXISTS idx_analyses_created_at ON public.analyses (created_at DESC) |
| 8 @ byte 958 | IndexStmt | Object owner or delegated DDL rights | CREATE INDEX IF NOT EXISTS idx_analyses_user_id ON public.analyses (user_id) |
| 8 @ byte 1035 | IndexStmt | Object owner or delegated DDL rights | CREATE INDEX IF NOT EXISTS idx_analyses_trust_score ON public.analyses (trust_score) |
| 8 @ byte 1120 | IndexStmt | Object owner or delegated DDL rights | CREATE INDEX IF NOT EXISTS idx_analyses_visible ON public.analyses (is_visible) WHERE is_visible = TRUE |
| 8 @ byte 1381 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS full_name text, ADD COLUMN IF NOT EXISTS organization text, ADD COL |
| 8 @ byte 1738 | UpdateStmt | Data writer subject to RLS | UPDATE public.profiles SET full_name = display_name WHERE full_name IS NULL AND display_name IS NOT NULL |
| 8 @ byte 2026 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE OR REPLACE FUNCTION public.is_admin(_user_id uuid) RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET searc |
| 8 @ byte 2666 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE IF NOT EXISTS public.presentations (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), uploaded_by uuid, title  |
| 8 @ byte 3102 | GrantStmt | Object owner or grant option | GRANT SELECT ON TABLE public.presentations TO anon, authenticated |
| 8 @ byte 3163 | GrantStmt | Object owner or grant option | GRANT INSERT, UPDATE, DELETE ON TABLE public.presentations TO authenticated |
| 8 @ byte 3234 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.presentations TO service_role |
| 8 @ byte 3286 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.presentations ENABLE ROW LEVEL SECURITY  |
| 8 @ byte 3347 | DropStmt | Object owner or delegated DDL rights | DROP POLICY IF EXISTS "Anyone reads active presentation" ON public.presentations |
| 8 @ byte 3429 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "Anyone reads active presentation" ON public.presentations AS PERMISSIVE FOR select TO PUBLIC USING (is_ac |
| 8 @ byte 3544 | DropStmt | Object owner or delegated DDL rights | DROP POLICY IF EXISTS "Admins manage presentations" ON public.presentations |
| 8 @ byte 3621 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "Admins manage presentations" ON public.presentations AS PERMISSIVE FOR all TO PUBLIC USING (public.is_adm |
| 8 @ byte 3933 | ViewStmt | Schema CREATE and referenced object rights | CREATE OR REPLACE VIEW public.public_feed WITH (security_invoker = on) AS SELECT a.id, a.trust_score, a.verdict, a.verdi |
| 8 @ byte 4317 | GrantStmt | Object owner or grant option | GRANT SELECT ON TABLE public.public_feed TO anon, authenticated |
| 8 @ byte 4536 | GrantStmt | Object owner or grant option | GRANT SELECT, INSERT ON TABLE public.analyses TO anon |
| 8 @ byte 4585 | GrantStmt | Object owner or grant option | GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.analyses TO authenticated |
| 8 @ byte 4659 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.analyses TO service_role |
| 8 @ byte 4706 | DropStmt | Object owner or delegated DDL rights | DROP POLICY IF EXISTS "Anyone can submit analysis" ON public.analyses |
| 8 @ byte 4777 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "Anyone can submit analysis" ON public.analyses AS PERMISSIVE FOR insert TO PUBLIC WITH CHECK (TRUE) |
| 8 @ byte 4874 | DropStmt | Object owner or delegated DDL rights | DROP POLICY IF EXISTS "Admins manage analyses" ON public.analyses |
| 8 @ byte 4941 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "Admins manage analyses" ON public.analyses AS PERMISSIVE FOR all TO PUBLIC USING (public.is_admin(auth.ui |
| 8 @ byte 5253 | DropStmt | Object owner or delegated DDL rights | DROP POLICY IF EXISTS "Admins read all profiles" ON public.profiles |
| 8 @ byte 5322 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "Admins read all profiles" ON public.profiles AS PERMISSIVE FOR select TO PUBLIC USING (public.is_admin(au |
| 8 @ byte 5614 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE OR REPLACE FUNCTION public.handle_new_user() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path TO |
| 8 @ byte 6332 | DropStmt | Auth/Storage owner or delegated rights | DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users |
| 8 @ byte 6391 | CreateTrigStmt | Auth/Storage owner or delegated rights | CREATE TRIGGER on_auth_user_created AFTER INSERT ON auth.users FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user() |
| 8 @ byte 6582 | DropStmt | Object owner or delegated DDL rights | DROP POLICY IF EXISTS "users can insert own profile" ON public.profiles |
| 8 @ byte 6655 | GrantStmt | Object owner or grant option | REVOKE INSERT ON TABLE public.profiles FROM PUBLIC, anon, authenticated |
| 9 @ byte 79 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE OR REPLACE FUNCTION public.prevent_role_change() RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_pat |
| 9 @ byte 799 | DropStmt | Object owner or delegated DDL rights | DROP TRIGGER IF EXISTS profiles_prevent_role_change ON public.profiles |
| 9 @ byte 871 | DropStmt | Object owner or delegated DDL rights | DROP TRIGGER IF EXISTS prevent_role_change_trg ON public.profiles |
| 9 @ byte 938 | CreateTrigStmt | Object owner or delegated DDL rights | CREATE TRIGGER prevent_role_change_trg BEFORE UPDATE ON public.profiles FOR EACH ROW EXECUTE PROCEDURE public.prevent_ro |
| 9 @ byte 1143 | GrantStmt | Object owner or grant option | REVOKE UPDATE (role, is_admin) ON TABLE public.profiles FROM authenticated, anon |
| 9 @ byte 1308 | GrantStmt | Object owner or grant option | REVOKE SELECT ON TABLE public.analyses FROM anon, authenticated |
| 9 @ byte 1367 | GrantStmt | Object owner or grant option | GRANT SELECT (id, user_id, image_url, original_filename, file_size_bytes, trust_score, fake_probability, real_probabilit |
| 9 @ byte 1760 | DropStmt | Auth/Storage owner or delegated rights | DROP POLICY IF EXISTS uploads_select_own ON storage.objects |
| 9 @ byte 1823 | DropStmt | Auth/Storage owner or delegated rights | DROP POLICY IF EXISTS uploads_insert_own ON storage.objects |
| 9 @ byte 1886 | DropStmt | Auth/Storage owner or delegated rights | DROP POLICY IF EXISTS uploads_update_own ON storage.objects |
| 9 @ byte 1949 | DropStmt | Auth/Storage owner or delegated rights | DROP POLICY IF EXISTS uploads_delete_own ON storage.objects |
| 9 @ byte 2013 | CreatePolicyStmt | Auth/Storage owner or delegated rights | CREATE POLICY uploads_select_own ON storage.objects AS PERMISSIVE FOR select TO authenticated USING (bucket_id = 'upload |
| 9 @ byte 2235 | CreatePolicyStmt | Auth/Storage owner or delegated rights | CREATE POLICY uploads_insert_own ON storage.objects AS PERMISSIVE FOR insert TO authenticated WITH CHECK (bucket_id = 'u |
| 9 @ byte 2462 | CreatePolicyStmt | Auth/Storage owner or delegated rights | CREATE POLICY uploads_update_own ON storage.objects AS PERMISSIVE FOR update TO authenticated USING (bucket_id = 'upload |
| 9 @ byte 2684 | CreatePolicyStmt | Auth/Storage owner or delegated rights | CREATE POLICY uploads_delete_own ON storage.objects AS PERMISSIVE FOR delete TO authenticated USING (bucket_id = 'upload |
| 9 @ byte 3010 | GrantStmt | Object owner or grant option | REVOKE EXECUTE ON FUNCTION public.is_admin (uuid) FROM anon, authenticated, PUBLIC |
| 9 @ byte 3093 | GrantStmt | Object owner or grant option | REVOKE EXECUTE ON FUNCTION public.handle_new_user () FROM anon, authenticated, PUBLIC |
| 9 @ byte 3179 | GrantStmt | Object owner or grant option | REVOKE EXECUTE ON FUNCTION public.prevent_role_change () FROM anon, authenticated, PUBLIC |
| 10 @ byte 96 | CreatePolicyStmt | Auth/Storage owner or delegated rights | CREATE POLICY "Public read presentations folder" ON storage.objects AS PERMISSIVE FOR select TO PUBLIC USING (bucket_id  |
| 10 @ byte 299 | CreatePolicyStmt | Auth/Storage owner or delegated rights | CREATE POLICY "Admins upload presentations" ON storage.objects AS PERMISSIVE FOR insert TO PUBLIC WITH CHECK (bucket_id  |
| 10 @ byte 502 | CreatePolicyStmt | Auth/Storage owner or delegated rights | CREATE POLICY "Admins update presentations" ON storage.objects AS PERMISSIVE FOR update TO PUBLIC USING (bucket_id = 'up |
| 10 @ byte 700 | CreatePolicyStmt | Auth/Storage owner or delegated rights | CREATE POLICY "Admins delete presentations" ON storage.objects AS PERMISSIVE FOR delete TO PUBLIC USING (bucket_id = 'up |
| 11 @ byte 0 | GrantStmt | Object owner or grant option | GRANT SELECT, INSERT, UPDATE ON TABLE public.profiles TO authenticated |
| 11 @ byte 66 | GrantStmt | Object owner or grant option | GRANT SELECT ON TABLE public.profiles TO anon |
| 11 @ byte 107 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.profiles TO service_role |
| 12 @ byte 0 | GrantStmt | Object owner or grant option | GRANT EXECUTE ON FUNCTION public.is_admin (uuid) TO authenticated |
| 12 @ byte 66 | GrantStmt | Object owner or grant option | GRANT EXECUTE ON FUNCTION public.is_admin (uuid) TO service_role |
| 13 @ byte 0 | GrantStmt | Object owner or grant option | REVOKE EXECUTE ON FUNCTION public.is_admin (uuid) FROM authenticated |
| 13 @ byte 69 | GrantStmt | Object owner or grant option | REVOKE EXECUTE ON FUNCTION public.is_admin (uuid) FROM anon |
| 14 @ byte 0 | InsertStmt | Auth/Storage owner or delegated rights | INSERT INTO storage.buckets (id, name, public) VALUES ('presentations', 'presentations', TRUE) ON CONFLICT (id) DO UPDAT |
| 14 @ byte 142 | CreatePolicyStmt | Auth/Storage owner or delegated rights | CREATE POLICY "Presentations are publicly viewable" ON storage.objects AS PERMISSIVE FOR select TO PUBLIC USING (bucket_ |
| 14 @ byte 262 | CreatePolicyStmt | Auth/Storage owner or delegated rights | CREATE POLICY "Authenticated users can upload presentations" ON storage.objects AS PERMISSIVE FOR insert TO authenticate |
| 14 @ byte 413 | CreatePolicyStmt | Auth/Storage owner or delegated rights | CREATE POLICY "Authenticated users can update presentations" ON storage.objects AS PERMISSIVE FOR update TO authenticate |
| 14 @ byte 559 | CreatePolicyStmt | Auth/Storage owner or delegated rights | CREATE POLICY "Authenticated users can delete presentations" ON storage.objects AS PERMISSIVE FOR delete TO authenticate |
| 16 @ byte 0 | DropStmt | Auth/Storage owner or delegated rights | DROP POLICY IF EXISTS "Authenticated users can upload presentations" ON storage.objects |
| 16 @ byte 89 | DropStmt | Auth/Storage owner or delegated rights | DROP POLICY IF EXISTS "Authenticated users can update presentations" ON storage.objects |
| 16 @ byte 178 | DropStmt | Auth/Storage owner or delegated rights | DROP POLICY IF EXISTS "Authenticated users can delete presentations" ON storage.objects |
| 16 @ byte 268 | CreatePolicyStmt | Auth/Storage owner or delegated rights | CREATE POLICY "Presentations upload by authenticated" ON storage.objects AS PERMISSIVE FOR insert TO authenticated WITH  |
| 16 @ byte 412 | CreatePolicyStmt | Auth/Storage owner or delegated rights | CREATE POLICY "Presentations update by authenticated" ON storage.objects AS PERMISSIVE FOR update TO authenticated USING |
| 16 @ byte 592 | CreatePolicyStmt | Auth/Storage owner or delegated rights | CREATE POLICY "Presentations delete by authenticated" ON storage.objects AS PERMISSIVE FOR delete TO authenticated USING |
| 17 @ byte 98 | DropStmt | Auth/Storage owner or delegated rights | DROP POLICY IF EXISTS "Admins upload presentations" ON storage.objects |
| 17 @ byte 170 | DropStmt | Auth/Storage owner or delegated rights | DROP POLICY IF EXISTS "Admins update presentations" ON storage.objects |
| 17 @ byte 242 | DropStmt | Auth/Storage owner or delegated rights | DROP POLICY IF EXISTS "Admins delete presentations" ON storage.objects |
| 17 @ byte 314 | DropStmt | Auth/Storage owner or delegated rights | DROP POLICY IF EXISTS "Public read presentations folder" ON storage.objects |
| 17 @ byte 446 | UpdateStmt | Auth/Storage owner or delegated rights | UPDATE storage.buckets SET public = TRUE WHERE id = 'presentations' |
| 18 @ byte 0 | GrantStmt | Object owner or grant option | GRANT EXECUTE ON FUNCTION public.is_admin (uuid) TO anon, authenticated, service_role |
| 19 @ byte 35 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.analysis_reports (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), analysis_id uuid NOT NULL, reporter |
| 19 @ byte 310 | GrantStmt | Object owner or grant option | GRANT SELECT, INSERT ON TABLE public.analysis_reports TO anon |
| 19 @ byte 367 | GrantStmt | Object owner or grant option | GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.analysis_reports TO authenticated |
| 19 @ byte 449 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.analysis_reports TO service_role |
| 19 @ byte 504 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.analysis_reports ENABLE ROW LEVEL SECURITY  |
| 19 @ byte 568 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "Anyone can submit a report" ON public.analysis_reports AS PERMISSIVE FOR insert TO PUBLIC WITH CHECK (TRU |
| 19 @ byte 673 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "Admins read reports" ON public.analysis_reports AS PERMISSIVE FOR select TO PUBLIC USING (public.is_admin |
| 19 @ byte 789 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "Admins manage reports" ON public.analysis_reports AS PERMISSIVE FOR update TO PUBLIC USING (public.is_adm |
| 19 @ byte 950 | IndexStmt | Object owner or delegated DDL rights | CREATE INDEX idx_analysis_reports_analysis_id ON public.analysis_reports (analysis_id) |
| 19 @ byte 1037 | IndexStmt | Object owner or delegated DDL rights | CREATE INDEX idx_analysis_reports_created_at ON public.analysis_reports (created_at DESC) |
| 19 @ byte 1175 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.presentations ADD COLUMN IF NOT EXISTS pptx_url text, ADD COLUMN IF NOT EXISTS pdf_url text |
| 20 @ byte 60 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.docs_config (id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY, is_enabled boolean NOT NULL DEF |
| 20 @ byte 655 | GrantStmt | Object owner or grant option | GRANT SELECT ON TABLE public.docs_config TO anon, authenticated |
| 20 @ byte 714 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.docs_config TO service_role |
| 20 @ byte 763 | GrantStmt | Object owner or grant option | GRANT INSERT, UPDATE, DELETE ON TABLE public.docs_config TO authenticated |
| 20 @ byte 833 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.docs_config ENABLE ROW LEVEL SECURITY  |
| 20 @ byte 892 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "Anyone reads docs_config" ON public.docs_config AS PERMISSIVE FOR select TO PUBLIC USING (TRUE) |
| 20 @ byte 980 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "Admins manage docs_config" ON public.docs_config AS PERMISSIVE FOR all TO PUBLIC USING (public.is_admin(a |
| 20 @ byte 1133 | InsertStmt | Data writer subject to RLS | INSERT INTO public.docs_config (id) VALUES (gen_random_uuid()) |
| 20 @ byte 1236 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.team_members (id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY, full_name text NOT NULL, role  |
| 20 @ byte 1659 | GrantStmt | Object owner or grant option | GRANT SELECT ON TABLE public.team_members TO anon, authenticated |
| 20 @ byte 1719 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.team_members TO service_role |
| 20 @ byte 1769 | GrantStmt | Object owner or grant option | GRANT INSERT, UPDATE, DELETE ON TABLE public.team_members TO authenticated |
| 20 @ byte 1840 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.team_members ENABLE ROW LEVEL SECURITY  |
| 20 @ byte 1900 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "Anyone reads active team members" ON public.team_members AS PERMISSIVE FOR select TO PUBLIC USING (is_act |
| 20 @ byte 2009 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "Admins manage team_members" ON public.team_members AS PERMISSIVE FOR all TO PUBLIC USING (public.is_admin |
| 20 @ byte 2221 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.docs_sections (id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY, section_key text NOT NULL UNI |
| 20 @ byte 2527 | GrantStmt | Object owner or grant option | GRANT SELECT ON TABLE public.docs_sections TO anon, authenticated |
| 20 @ byte 2588 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.docs_sections TO service_role |
| 20 @ byte 2639 | GrantStmt | Object owner or grant option | GRANT INSERT, UPDATE, DELETE ON TABLE public.docs_sections TO authenticated |
| 20 @ byte 2711 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.docs_sections ENABLE ROW LEVEL SECURITY  |
| 20 @ byte 2772 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "Anyone reads published sections" ON public.docs_sections AS PERMISSIVE FOR select TO PUBLIC USING (is_pub |
| 20 @ byte 2884 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "Admins manage docs_sections" ON public.docs_sections AS PERMISSIVE FOR all TO PUBLIC USING (public.is_adm |
| 20 @ byte 3075 | InsertStmt | Auth/Storage owner or delegated rights | INSERT INTO storage.buckets (id, name, public) VALUES ('team-avatars', 'team-avatars', TRUE) ON CONFLICT (id) DO NOTHING |
| 20 @ byte 3198 | CreatePolicyStmt | Auth/Storage owner or delegated rights | CREATE POLICY "Public read team avatars" ON storage.objects AS PERMISSIVE FOR select TO PUBLIC USING (bucket_id = 'team- |
| 20 @ byte 3305 | CreatePolicyStmt | Auth/Storage owner or delegated rights | CREATE POLICY "Admins write team avatars" ON storage.objects AS PERMISSIVE FOR insert TO PUBLIC WITH CHECK (bucket_id =  |
| 20 @ byte 3452 | CreatePolicyStmt | Auth/Storage owner or delegated rights | CREATE POLICY "Admins update team avatars" ON storage.objects AS PERMISSIVE FOR update TO PUBLIC USING (bucket_id = 'tea |
| 20 @ byte 3595 | CreatePolicyStmt | Auth/Storage owner or delegated rights | CREATE POLICY "Admins delete team avatars" ON storage.objects AS PERMISSIVE FOR delete TO PUBLIC USING (bucket_id = 'tea |
| 21 @ byte 0 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE OR REPLACE FUNCTION public.docs_publicly_available() RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET sea |
| 21 @ byte 388 | GrantStmt | Object owner or grant option | GRANT EXECUTE ON FUNCTION public.docs_publicly_available () TO anon, authenticated, service_role |
| 21 @ byte 486 | DropStmt | Object owner or delegated DDL rights | DROP POLICY IF EXISTS "Anyone reads published sections" ON public.docs_sections |
| 21 @ byte 567 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "Public reads published docs sections only when visible" ON public.docs_sections AS PERMISSIVE FOR select  |
| 21 @ byte 789 | DropStmt | Object owner or delegated DDL rights | DROP POLICY IF EXISTS "Anyone reads active team members" ON public.team_members |
| 21 @ byte 870 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "Public reads active team members only when docs visible" ON public.team_members AS PERMISSIVE FOR select  |
| 21 @ byte 1089 | DropStmt | Object owner or delegated DDL rights | DROP POLICY IF EXISTS "Anyone reads active presentation" ON public.presentations |
| 21 @ byte 1171 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "Public reads active presentations only when docs visible" ON public.presentations AS PERMISSIVE FOR selec |
| 22 @ byte 0 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE OR REPLACE FUNCTION public.docs_publicly_available() RETURNS boolean LANGUAGE sql STABLE SECURITY INVOKER SET sea |
| 22 @ byte 388 | GrantStmt | Object owner or grant option | GRANT EXECUTE ON FUNCTION public.docs_publicly_available () TO anon, authenticated, service_role |
| 23 @ byte 0 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.community_posts (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), user_id uuid REFERENCES auth.users ( |
| 23 @ byte 374 | GrantStmt | Object owner or grant option | GRANT SELECT, INSERT ON TABLE public.community_posts TO anon, authenticated |
| 23 @ byte 445 | GrantStmt | Object owner or grant option | GRANT UPDATE (support_count) ON TABLE public.community_posts TO anon, authenticated |
| 23 @ byte 524 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.community_posts TO service_role |
| 23 @ byte 578 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.community_posts ENABLE ROW LEVEL SECURITY  |
| 23 @ byte 641 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "anyone can read posts" ON public.community_posts AS PERMISSIVE FOR select TO PUBLIC USING (TRUE) |
| 23 @ byte 735 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "anyone can create posts" ON public.community_posts AS PERMISSIVE FOR insert TO PUBLIC WITH CHECK (char_le |
| 23 @ byte 945 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "anyone can increment support" ON public.community_posts AS PERMISSIVE FOR update TO PUBLIC USING (TRUE) W |
| 24 @ byte 1 | DropStmt | Object owner or delegated DDL rights | DROP POLICY IF EXISTS "users read own or anonymous analyses" ON public.analyses |
| 24 @ byte 82 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "users read own analyses" ON public.analyses AS PERMISSIVE FOR select TO PUBLIC USING (auth.uid() = user_i |
| 24 @ byte 185 | DropStmt | Object owner or delegated DDL rights | DROP POLICY IF EXISTS "admins can insert submission links" ON public.submission_links |
| 24 @ byte 272 | DropStmt | Object owner or delegated DDL rights | DROP POLICY IF EXISTS "admins can update submission links" ON public.submission_links |
| 24 @ byte 359 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "admins can insert submission links" ON public.submission_links AS PERMISSIVE FOR insert TO PUBLIC WITH CH |
| 24 @ byte 492 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "admins can update submission links" ON public.submission_links AS PERMISSIVE FOR update TO PUBLIC USING ( |
| 25 @ byte 70 | DropStmt | Object owner or delegated DDL rights | DROP POLICY IF EXISTS "users can update own profile" ON public.profiles |
| 25 @ byte 143 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "users can update own profile" ON public.profiles AS PERMISSIVE FOR update TO PUBLIC USING (auth.uid() = i |
| 25 @ byte 516 | DropStmt | Object owner or delegated DDL rights | DROP POLICY IF EXISTS "anyone can increment support" ON public.community_posts |
| 25 @ byte 597 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE OR REPLACE FUNCTION public.prevent_community_post_tampering() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER S |
| 25 @ byte 1247 | GrantStmt | Object owner or grant option | REVOKE EXECUTE ON FUNCTION public.prevent_community_post_tampering () FROM PUBLIC, anon, authenticated |
| 25 @ byte 1351 | DropStmt | Object owner or delegated DDL rights | DROP TRIGGER IF EXISTS trg_prevent_community_post_tampering ON public.community_posts |
| 25 @ byte 1438 | CreateTrigStmt | Object owner or delegated DDL rights | CREATE TRIGGER trg_prevent_community_post_tampering BEFORE UPDATE ON public.community_posts FOR EACH ROW EXECUTE PROCEDU |
| 25 @ byte 1604 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "anyone can increment support" ON public.community_posts AS PERMISSIVE FOR update TO PUBLIC USING (TRUE) W |
| 25 @ byte 1781 | DropStmt | Auth/Storage owner or delegated rights | DROP POLICY IF EXISTS "Presentations upload by authenticated" ON storage.objects |
| 25 @ byte 1863 | DropStmt | Auth/Storage owner or delegated rights | DROP POLICY IF EXISTS "Presentations update by authenticated" ON storage.objects |
| 25 @ byte 1945 | DropStmt | Auth/Storage owner or delegated rights | DROP POLICY IF EXISTS "Presentations delete by authenticated" ON storage.objects |
| 25 @ byte 2028 | CreatePolicyStmt | Auth/Storage owner or delegated rights | CREATE POLICY "Presentations upload by admins" ON storage.objects AS PERMISSIVE FOR insert TO authenticated WITH CHECK ( |
| 25 @ byte 2197 | CreatePolicyStmt | Auth/Storage owner or delegated rights | CREATE POLICY "Presentations update by admins" ON storage.objects AS PERMISSIVE FOR update TO authenticated USING (bucke |
| 25 @ byte 2434 | CreatePolicyStmt | Auth/Storage owner or delegated rights | CREATE POLICY "Presentations delete by admins" ON storage.objects AS PERMISSIVE FOR delete TO authenticated USING (bucke |
| 26 @ byte 56 | DropStmt | Object owner or delegated DDL rights | DROP POLICY IF EXISTS "Anyone can submit analysis" ON public.analyses |
| 26 @ byte 127 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "Anyone can submit analysis" ON public.analyses AS PERMISSIVE FOR insert TO PUBLIC WITH CHECK (user_id IS  |
| 26 @ byte 359 | DropStmt | Object owner or delegated DDL rights | DROP POLICY IF EXISTS "anyone can increment support" ON public.community_posts |
| 26 @ byte 439 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "anyone can increment support" ON public.community_posts AS PERMISSIVE FOR update TO PUBLIC USING (TRUE) W |
| 26 @ byte 691 | DropStmt | Object owner or delegated DDL rights | DROP POLICY IF EXISTS "users can update own profile" ON public.profiles |
| 26 @ byte 764 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "users can update own profile" ON public.profiles AS PERMISSIVE FOR update TO PUBLIC USING (auth.uid() = i |
| 27 @ byte 44 | DropStmt | Object owner or delegated DDL rights | DROP POLICY IF EXISTS "anyone can increment support" ON public.community_posts |
| 27 @ byte 181 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE OR REPLACE FUNCTION public.increment_community_support(post_id uuid) RETURNS integer LANGUAGE sql SECURITY DEFINE |
| 27 @ byte 476 | GrantStmt | Object owner or grant option | REVOKE ALL PRIVILEGES ON FUNCTION public.increment_community_support (uuid) FROM PUBLIC |
| 27 @ byte 553 | GrantStmt | Object owner or grant option | GRANT EXECUTE ON FUNCTION public.increment_community_support (uuid) TO anon, authenticated |
| 28 @ byte 1 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.feature_waitlist (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), email text NOT NULL, source text NO |
| 28 @ byte 286 | GrantStmt | Object owner or grant option | GRANT INSERT ON TABLE public.feature_waitlist TO anon, authenticated |
| 28 @ byte 350 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.feature_waitlist TO service_role |
| 28 @ byte 405 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.feature_waitlist ENABLE ROW LEVEL SECURITY  |
| 28 @ byte 469 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "Anyone can join the waitlist" ON public.feature_waitlist AS PERMISSIVE FOR insert TO anon, authenticated  |
| 28 @ byte 726 | GrantStmt | Object owner or grant option | REVOKE UPDATE, DELETE, TRUNCATE ON TABLE public.community_posts FROM PUBLIC, anon, authenticated |
| 28 @ byte 814 | GrantStmt | Object owner or grant option | REVOKE UPDATE (support_count) ON TABLE public.community_posts FROM PUBLIC, anon, authenticated |
| 28 @ byte 901 | GrantStmt | Object owner or grant option | REVOKE EXECUTE ON FUNCTION public.handle_new_user (), public.prevent_community_post_tampering (), public.prevent_role_ch |
| 28 @ byte 1069 | GrantStmt | Object owner or grant option | REVOKE EXECUTE ON FUNCTION public.is_admin (uuid) FROM PUBLIC |
| 28 @ byte 1131 | GrantStmt | Object owner or grant option | GRANT EXECUTE ON FUNCTION public.is_admin (uuid) TO anon, authenticated, service_role |
| 28 @ byte 1215 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY post_identity ON public.community_posts AS RESTRICTIVE FOR insert TO anon, authenticated WITH CHECK (suppo |
| 28 @ byte 1392 | GrantStmt | Object owner or grant option | REVOKE INSERT, UPDATE, DELETE ON TABLE public.profiles FROM PUBLIC, anon, authenticated, service_role |
| 28 @ byte 1484 | GrantStmt | Object owner or grant option | GRANT UPDATE (display_name, full_name, organization) ON TABLE public.profiles TO authenticated, service_role |
| 28 @ byte 1585 | GrantStmt | Object owner or grant option | REVOKE TRUNCATE, REFERENCES, TRIGGER ON TABLE public.profiles, public.submission_links, public.analyses, public.presenta |
| 29 @ byte 0 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.consent_records (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), purpose text NOT NULL, retention_tex |
| 29 @ byte 234 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.consent_records TO service_role |
| 29 @ byte 287 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.consent_records ENABLE ROW LEVEL SECURITY  |
| 29 @ byte 350 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.verification_receipts (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), media_sha256 text NOT NULL, ve |
| 29 @ byte 882 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.verification_receipts TO service_role |
| 29 @ byte 941 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.verification_receipts ENABLE ROW LEVEL SECURITY  |
| 29 @ byte 1010 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.api_keys (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), user_id uuid NOT NULL, name text NOT NULL,  |
| 29 @ byte 1275 | GrantStmt | Object owner or grant option | GRANT SELECT, INSERT, UPDATE ON TABLE public.api_keys TO authenticated |
| 29 @ byte 1341 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.api_keys TO service_role |
| 29 @ byte 1387 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.api_keys ENABLE ROW LEVEL SECURITY  |
| 29 @ byte 1442 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "own keys select" ON public.api_keys AS PERMISSIVE FOR select TO authenticated USING (auth.uid() = user_id |
| 29 @ byte 1551 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "own keys insert" ON public.api_keys AS PERMISSIVE FOR insert TO authenticated WITH CHECK (auth.uid() = us |
| 29 @ byte 1665 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "own keys update" ON public.api_keys AS PERMISSIVE FOR update TO authenticated USING (auth.uid() = user_id |
| 29 @ byte 1809 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.api_usage (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), key_id uuid, is_sandbox boolean NOT NULL D |
| 29 @ byte 2001 | IndexStmt | Object owner or delegated DDL rights | CREATE INDEX api_usage_key_time ON public.api_usage (key_id, created_at) |
| 29 @ byte 2075 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.api_usage TO service_role |
| 29 @ byte 2122 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.api_usage ENABLE ROW LEVEL SECURITY  |
| 29 @ byte 2179 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.pilot_waitlist (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), name text NOT NULL CHECK (char_length |
| 29 @ byte 2628 | GrantStmt | Object owner or grant option | GRANT INSERT ON TABLE public.pilot_waitlist TO anon, authenticated |
| 29 @ byte 2690 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.pilot_waitlist TO service_role |
| 29 @ byte 2742 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.pilot_waitlist ENABLE ROW LEVEL SECURITY  |
| 29 @ byte 2803 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "anyone can join pilot" ON public.pilot_waitlist AS PERMISSIVE FOR insert TO anon, authenticated WITH CHEC |
| 30 @ byte 0 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.verification_receipts ADD COLUMN IF NOT EXISTS report jsonb |
| 30 @ byte 80 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.report_feedback (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), receipt_id uuid NOT NULL, answer tex |
| 30 @ byte 312 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.report_feedback TO service_role |
| 30 @ byte 365 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.report_feedback ENABLE ROW LEVEL SECURITY  |
| 30 @ byte 427 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.analysis_rate_limits (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), client_hash text NOT NULL, crea |
| 30 @ byte 599 | IndexStmt | Object owner or delegated DDL rights | CREATE INDEX analysis_rate_limits_client_idx ON public.analysis_rate_limits (client_hash, created_at) |
| 30 @ byte 702 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.analysis_rate_limits TO service_role |
| 30 @ byte 760 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.analysis_rate_limits ENABLE ROW LEVEL SECURITY  |
| 31 @ byte 0 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.sandbox_keys (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), key_hash text NOT NULL UNIQUE, client_h |
| 31 @ byte 232 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.sandbox_keys TO service_role |
| 31 @ byte 282 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.sandbox_keys ENABLE ROW LEVEL SECURITY  |
| 31 @ byte 341 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.api_usage ADD COLUMN IF NOT EXISTS sandbox_key_id uuid |
| 32 @ byte 0 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.pilot_waitlist ADD COLUMN IF NOT EXISTS org_type text |
| 32 @ byte 74 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.pilot_waitlist ADD COLUMN IF NOT EXISTS consent_at timestamptz |
| 32 @ byte 157 | GrantStmt | Object owner or grant option | GRANT SELECT ON TABLE public.pilot_waitlist TO authenticated |
| 32 @ byte 213 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "Admins read pilot leads" ON public.pilot_waitlist AS PERMISSIVE FOR select TO authenticated USING (public |
| 32 @ byte 344 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.review_requests (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), receipt_id uuid NOT NULL, email text |
| 32 @ byte 563 | GrantStmt | Object owner or grant option | GRANT SELECT, UPDATE ON TABLE public.review_requests TO authenticated |
| 32 @ byte 628 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.review_requests TO service_role |
| 32 @ byte 681 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.review_requests ENABLE ROW LEVEL SECURITY  |
| 32 @ byte 743 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "Admins read review requests" ON public.review_requests AS PERMISSIVE FOR select TO authenticated USING (p |
| 32 @ byte 878 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "Admins update review requests" ON public.review_requests AS PERMISSIVE FOR update TO authenticated USING  |
| 32 @ byte 1057 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.health_checks (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), ok boolean NOT NULL, status text NOT N |
| 32 @ byte 1262 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.health_checks TO service_role |
| 32 @ byte 1313 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.health_checks ENABLE ROW LEVEL SECURITY  |
| 32 @ byte 1373 | IndexStmt | Object owner or delegated DDL rights | CREATE INDEX health_checks_checked_at_idx ON public.health_checks (checked_at DESC) |
| 33 @ byte 0 | DropStmt | Object owner or delegated DDL rights | DROP POLICY IF EXISTS "anyone can join pilot" ON public.pilot_waitlist |
| 33 @ byte 72 | DropStmt | Object owner or delegated DDL rights | DROP POLICY IF EXISTS "anyone can read submission links" ON public.submission_links |
| 33 @ byte 157 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "admins read submission links" ON public.submission_links AS PERMISSIVE FOR select TO PUBLIC USING (public |
| 33 @ byte 277 | DropStmt | Object owner or delegated DDL rights | DROP POLICY IF EXISTS "Anyone can submit a report" ON public.analysis_reports |
| 33 @ byte 356 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "Users submit own reports" ON public.analysis_reports AS PERMISSIVE FOR insert TO authenticated WITH CHECK |
| 33 @ byte 534 | DropStmt | Object owner or delegated DDL rights | DROP POLICY IF EXISTS "anyone can read posts" ON public.community_posts |
| 33 @ byte 607 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "users read own posts" ON public.community_posts AS PERMISSIVE FOR select TO authenticated USING (user_id  |
| 34 @ byte 0 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.app_settings (key text PRIMARY KEY, value jsonb NOT NULL, status text NOT NULL DEFAULT 'draft' CHECK |
| 34 @ byte 213 | GrantStmt | Object owner or grant option | GRANT SELECT ON TABLE public.app_settings TO anon, authenticated |
| 34 @ byte 273 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.app_settings TO service_role |
| 34 @ byte 323 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.app_settings ENABLE ROW LEVEL SECURITY  |
| 34 @ byte 382 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "read settings" ON public.app_settings AS PERMISSIVE FOR select TO PUBLIC USING (TRUE) |
| 34 @ byte 460 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "admins write settings" ON public.app_settings AS PERMISSIVE FOR all TO authenticated USING (public.is_adm |
| 34 @ byte 624 | InsertStmt | Data writer subject to RLS | INSERT INTO public.app_settings (key, value) VALUES ('credit_rules', '{"credits_per_analysis":1,"max_seconds":30,"free_m |
| 34 @ byte 879 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.credit_ledger (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), user_id uuid NOT NULL, delta integer N |
| 34 @ byte 1246 | IndexStmt | Object owner or delegated DDL rights | CREATE INDEX credit_ledger_user_idx ON public.credit_ledger (user_id, created_at DESC) |
| 34 @ byte 1333 | GrantStmt | Object owner or grant option | GRANT SELECT ON TABLE public.credit_ledger TO authenticated |
| 34 @ byte 1388 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.credit_ledger TO service_role |
| 34 @ byte 1439 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.credit_ledger ENABLE ROW LEVEL SECURITY  |
| 34 @ byte 1499 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "own ledger" ON public.credit_ledger AS PERMISSIVE FOR select TO authenticated USING (user_id = auth.uid() |
| 34 @ byte 1640 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE OR REPLACE FUNCTION public.credit_balance(_user uuid) RETURNS integer LANGUAGE sql STABLE SECURITY DEFINER SET se |
| 34 @ byte 1960 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE OR REPLACE FUNCTION public.reserve_credits(_user uuid, _amount integer, _key text) RETURNS integer LANGUAGE plpgs |
| 34 @ byte 2819 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE OR REPLACE FUNCTION public.consume_credits(_key text, _ref text) RETURNS void LANGUAGE sql SECURITY DEFINER SET s |
| 34 @ byte 3230 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE OR REPLACE FUNCTION public.refund_credits(_key text) RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_pa |
| 34 @ byte 3768 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE OR REPLACE FUNCTION public.grant_credits(_user uuid, _amount integer, _reason text, _note text, _key text) RETURN |
| 34 @ byte 4922 | GrantStmt | Object owner or grant option | REVOKE EXECUTE ON FUNCTION public.reserve_credits (uuid, integer, text), public.consume_credits (text, text), public.ref |
| 34 @ byte 5132 | GrantStmt | Object owner or grant option | GRANT EXECUTE ON FUNCTION public.reserve_credits (uuid, integer, text), public.consume_credits (text, text), public.refu |
| 34 @ byte 5324 | GrantStmt | Object owner or grant option | REVOKE EXECUTE ON FUNCTION public.credit_balance (uuid) FROM PUBLIC, anon |
| 34 @ byte 5398 | GrantStmt | Object owner or grant option | GRANT EXECUTE ON FUNCTION public.credit_balance (uuid) TO authenticated, service_role |
| 34 @ byte 5485 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.impact_applications (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), user_id uuid, organization text  |
| 34 @ byte 5905 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.impact_applications TO service_role |
| 34 @ byte 5962 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.impact_applications ENABLE ROW LEVEL SECURITY  |
| 34 @ byte 6029 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.referrals (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), referrer_id uuid NOT NULL, referred_id uui |
| 34 @ byte 6253 | GrantStmt | Object owner or grant option | GRANT SELECT ON TABLE public.referrals TO authenticated |
| 34 @ byte 6304 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.referrals TO service_role |
| 34 @ byte 6351 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.referrals ENABLE ROW LEVEL SECURITY  |
| 34 @ byte 6407 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "own referrals" ON public.referrals AS PERMISSIVE FOR select TO authenticated USING (referrer_id = auth.ui |
| 34 @ byte 6548 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.webhooks (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), user_id uuid NOT NULL, url text NOT NULL, e |
| 34 @ byte 6815 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.webhooks TO service_role |
| 34 @ byte 6861 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.webhooks ENABLE ROW LEVEL SECURITY  |
| 34 @ byte 6917 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.webhook_deliveries (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), webhook_id uuid NOT NULL REFERENC |
| 34 @ byte 7397 | IndexStmt | Object owner or delegated DDL rights | CREATE INDEX webhook_deliveries_due ON public.webhook_deliveries (status, next_attempt_at) |
| 34 @ byte 7488 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.webhook_deliveries TO service_role |
| 34 @ byte 7544 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.webhook_deliveries ENABLE ROW LEVEL SECURITY  |
| 34 @ byte 7610 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.abuse_flags (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), kind text NOT NULL, subject_hash text, d |
| 34 @ byte 7802 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.abuse_flags TO service_role |
| 34 @ byte 7851 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.abuse_flags ENABLE ROW LEVEL SECURITY  |
| 34 @ byte 7910 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.changelog_entries (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), category text NOT NULL CHECK (cate |
| 34 @ byte 8260 | GrantStmt | Object owner or grant option | GRANT SELECT ON TABLE public.changelog_entries TO anon, authenticated |
| 34 @ byte 8325 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.changelog_entries TO service_role |
| 34 @ byte 8380 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.changelog_entries ENABLE ROW LEVEL SECURITY  |
| 34 @ byte 8444 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "public changelog" ON public.changelog_entries AS PERMISSIVE FOR select TO PUBLIC USING (TRUE) |
| 34 @ byte 8530 | InsertStmt | Data writer subject to RLS | INSERT INTO public.changelog_entries (category, title_en, title_bn, body_en, body_bn) VALUES ('credits', 'Credits introd |
| 34 @ byte 9033 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.verification_receipts ADD COLUMN IF NOT EXISTS user_id uuid |
| 34 @ byte 9113 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.verification_receipts ADD COLUMN IF NOT EXISTS api_key_id uuid |
| 34 @ byte 9196 | IndexStmt | Object owner or delegated DDL rights | CREATE INDEX IF NOT EXISTS receipts_user_idx ON public.verification_receipts (user_id, created_at DESC) |
| 35 @ byte 0 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.subscriptions (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), user_id uuid NOT NULL, paddle_subscrip |
| 35 @ byte 533 | IndexStmt | Object owner or delegated DDL rights | CREATE INDEX idx_subscriptions_user_id ON public.subscriptions (user_id) |
| 35 @ byte 606 | GrantStmt | Object owner or grant option | GRANT SELECT ON TABLE public.subscriptions TO authenticated |
| 35 @ byte 661 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.subscriptions TO service_role |
| 35 @ byte 712 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.subscriptions ENABLE ROW LEVEL SECURITY  |
| 35 @ byte 772 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY "own subscriptions" ON public.subscriptions AS PERMISSIVE FOR select TO authenticated USING (auth.uid() =  |
| 35 @ byte 889 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.org_teams (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), name text NOT NULL CHECK (char_length(name |
| 35 @ byte 1112 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.org_members (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), team_id uuid NOT NULL REFERENCES public. |
| 35 @ byte 1469 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.org_ledger (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), team_id uuid NOT NULL REFERENCES public.o |
| 35 @ byte 1868 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.org_teams, public.org_members, public.org_ledger TO service_role |
| 35 @ byte 1954 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.org_teams ENABLE ROW LEVEL SECURITY  |
| 35 @ byte 2010 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.org_members ENABLE ROW LEVEL SECURITY  |
| 35 @ byte 2068 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.org_ledger ENABLE ROW LEVEL SECURITY  |
| 35 @ byte 2126 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE OR REPLACE FUNCTION public.org_balance(_team uuid) RETURNS integer LANGUAGE sql STABLE SECURITY DEFINER SET searc |
| 35 @ byte 2368 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE OR REPLACE FUNCTION public.org_fund(_team uuid, _user uuid, _amount integer, _key text) RETURNS void LANGUAGE plp |
| 35 @ byte 3540 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE OR REPLACE FUNCTION public.org_grant(_team uuid, _actor uuid, _member uuid, _amount integer, _note text, _key tex |
| 35 @ byte 4930 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE OR REPLACE FUNCTION public.org_purchase(_team uuid, _actor uuid, _amount integer, _key text) RETURNS void LANGUAG |
| 35 @ byte 5807 | GrantStmt | Object owner or grant option | REVOKE EXECUTE ON FUNCTION public.org_balance (uuid), public.org_fund (uuid, uuid, integer, text), public.org_grant (uui |
| 35 @ byte 6019 | GrantStmt | Object owner or grant option | GRANT EXECUTE ON FUNCTION public.org_balance (uuid), public.org_fund (uuid, uuid, integer, text), public.org_grant (uuid |
| 36 @ byte 0 | DropStmt | Object owner or delegated DDL rights | DROP POLICY IF EXISTS "read settings" ON public.app_settings |
| 36 @ byte 62 | GrantStmt | Object owner or grant option | REVOKE SELECT ON TABLE public.app_settings FROM anon |
| 37 @ byte 0 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.credit_ledger ADD COLUMN IF NOT EXISTS source text, ADD COLUMN IF NOT EXISTS expires_at timestamptz |
| 37 @ byte 121 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.credit_allocations (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), user_id uuid NOT NULL, source tex |
| 37 @ byte 606 | IndexStmt | Object owner or delegated DDL rights | CREATE INDEX credit_allocations_user_idx ON public.credit_allocations (user_id, expires_at) |
| 37 @ byte 698 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.credit_allocations TO service_role |
| 37 @ byte 754 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.credit_allocations ENABLE ROW LEVEL SECURITY  |
| 37 @ byte 820 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.credit_draws (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), ledger_id uuid NOT NULL, allocation_id  |
| 37 @ byte 1051 | IndexStmt | Object owner or delegated DDL rights | CREATE INDEX credit_draws_ledger_idx ON public.credit_draws (ledger_id) |
| 37 @ byte 1123 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.credit_draws TO service_role |
| 37 @ byte 1173 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.credit_draws ENABLE ROW LEVEL SECURITY  |
| 37 @ byte 1233 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.account_flags (user_id uuid PRIMARY KEY, suspended_at timestamptz, suspend_reason text, updated_at t |
| 37 @ byte 1399 | GrantStmt | Object owner or grant option | GRANT ALL PRIVILEGES ON TABLE public.account_flags TO service_role |
| 37 @ byte 1450 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.account_flags ENABLE ROW LEVEL SECURITY  |
| 37 @ byte 1594 | InsertStmt | Data writer subject to RLS | INSERT INTO public.credit_allocations (user_id, source, original_amount, remaining_amount) SELECT user_id, 'legacy', s,  |
| 37 @ byte 1815 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE OR REPLACE FUNCTION public.credit_ledger_allocate() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_ |
| 37 @ byte 3710 | GrantStmt | Object owner or grant option | REVOKE EXECUTE ON FUNCTION public.credit_ledger_allocate () FROM PUBLIC, anon, authenticated |
| 37 @ byte 3804 | CreateTrigStmt | Object owner or delegated DDL rights | CREATE TRIGGER credit_ledger_allocate AFTER INSERT ON public.credit_ledger FOR EACH ROW EXECUTE PROCEDURE public.credit_ |
| 37 @ byte 3943 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE OR REPLACE FUNCTION public.credit_balance(_user uuid) RETURNS integer LANGUAGE sql STABLE SECURITY DEFINER SET se |
| 37 @ byte 4256 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE OR REPLACE FUNCTION public.grant_credits_src(_user uuid, _amount integer, _reason text, _note text, _key text, _s |
| 37 @ byte 5576 | GrantStmt | Object owner or grant option | REVOKE EXECUTE ON FUNCTION public.grant_credits_src (uuid, integer, text, text, text, text, timestamptz) FROM PUBLIC, an |
| 37 @ byte 5704 | GrantStmt | Object owner or grant option | GRANT EXECUTE ON FUNCTION public.grant_credits_src (uuid, integer, text, text, text, text, timestamptz) TO service_role |
| 37 @ byte 5815 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE OR REPLACE FUNCTION public.credit_breakdown(_user uuid) RETURNS TABLE (source text, remaining integer, next_expir |
| 37 @ byte 6240 | GrantStmt | Object owner or grant option | REVOKE EXECUTE ON FUNCTION public.credit_breakdown (uuid) FROM PUBLIC, anon, authenticated |
| 37 @ byte 6331 | GrantStmt | Object owner or grant option | GRANT EXECUTE ON FUNCTION public.credit_breakdown (uuid) TO service_role |
| 37 @ byte 6405 | InsertStmt | Data writer subject to RLS | INSERT INTO public.app_settings (key, value) VALUES ('pricing_rules', '{"video_unit_seconds":10,"video_multipliers":{"48 |
| 38 @ byte 0 | DropStmt | Object owner or delegated DDL rights | DROP POLICY IF EXISTS "users can insert own profile" ON public.profiles |
| 38 @ byte 144 | DropStmt | Auth/Storage owner or delegated rights | DROP TRIGGER IF EXISTS on_owner_confirmed ON auth.users |
| 38 @ byte 201 | DropStmt | Object owner or delegated DDL rights | DROP FUNCTION IF EXISTS public.grant_owner_admin () |
| 38 @ byte 253 | GrantStmt | Object owner or grant option | REVOKE EXECUTE ON FUNCTION public.credit_balance (uuid) FROM PUBLIC, anon, authenticated |
| 38 @ byte 342 | GrantStmt | Object owner or grant option | GRANT EXECUTE ON FUNCTION public.credit_balance (uuid) TO service_role |
| 38 @ byte 413 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.admin_assignment_audit (event_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, subject uuid NOT N |
| 38 @ byte 696 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.admin_assignment_audit ENABLE ROW LEVEL SECURITY  |
| 38 @ byte 765 | GrantStmt | Object owner or grant option | REVOKE ALL PRIVILEGES ON TABLE public.admin_assignment_audit FROM PUBLIC, anon, authenticated, service_role |
| 38 @ byte 951 | GrantStmt | Object owner or grant option | REVOKE ALL PRIVILEGES ON TABLE public.profiles FROM PUBLIC, anon, authenticated |
| 38 @ byte 1015 | GrantStmt | Object owner or grant option | GRANT SELECT, UPDATE (display_name, full_name, organization) ON TABLE public.profiles TO authenticated |
| 38 @ byte 1110 | GrantStmt | Object owner or grant option | REVOKE INSERT, UPDATE, DELETE, TRUNCATE ON TABLE public.credit_ledger FROM PUBLIC, anon, authenticated |
| 38 @ byte 1208 | GrantStmt | Object owner or grant option | REVOKE ALL PRIVILEGES ON TABLE public.credit_allocations, public.credit_draws, public.account_flags, public.verification |
| 38 @ byte 1458 | GrantStmt | Object owner or grant option | REVOKE INSERT, UPDATE, DELETE, TRUNCATE ON TABLE public.credit_ledger, public.org_ledger, public.credit_allocations, pub |
| 38 @ byte 1628 | GrantStmt | Object owner or grant option | REVOKE EXECUTE ON FUNCTION public.credit_ledger_allocate (), public.reserve_credits (uuid, integer, text), public.consum |
| 38 @ byte 1832 | GrantStmt | Object owner or grant option | REVOKE INSERT, UPDATE, DELETE, TRUNCATE ON TABLE public.profiles FROM service_role |
| 38 @ byte 1910 | GrantStmt | Object owner or grant option | GRANT UPDATE (display_name, full_name, organization) ON TABLE public.profiles TO service_role |
| 38 @ byte 1998 | GrantStmt | Object owner or grant option | REVOKE ALL PRIVILEGES ON TABLE public.org_members, public.org_teams, public.org_ledger FROM PUBLIC, anon, authenticated |
| 38 @ byte 2098 | GrantStmt | Object owner or grant option | REVOKE EXECUTE ON FUNCTION public.credit_breakdown (uuid) FROM PUBLIC, anon, authenticated |
| 38 @ byte 2188 | GrantStmt | Object owner or grant option | REVOKE TRUNCATE, REFERENCES, TRIGGER ON TABLE public.consent_records, public.verification_receipts, public.api_keys, pub |
| 39 @ byte 94 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.verification_jobs (job_key text PRIMARY KEY CHECK (length(job_key) BETWEEN 1 AND 180), user_id uuid  |
| 39 @ byte 457 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.verification_jobs ENABLE ROW LEVEL SECURITY  |
| 39 @ byte 521 | GrantStmt | Object owner or grant option | REVOKE ALL PRIVILEGES ON TABLE public.verification_jobs FROM PUBLIC, anon, authenticated |
| 39 @ byte 592 | GrantStmt | Object owner or grant option | GRANT SELECT ON TABLE public.verification_jobs TO service_role |
| 39 @ byte 650 | IndexStmt | Object owner or delegated DDL rights | CREATE INDEX verification_retry ON public.verification_jobs (user_id, started_at DESC) |
| 39 @ byte 736 | IndexStmt | Object owner or delegated DDL rights | CREATE INDEX verification_pending ON public.verification_jobs (started_at) WHERE state = 'reserved' |
| 39 @ byte 834 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.verification_receipts ADD COLUMN reservation_key text UNIQUE REFERENCES public.verification_jobs (job |
| 39 @ byte 961 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE FUNCTION public.reserve_verification(_user uuid, _amount integer, _key text) RETURNS integer LANGUAGE plpgsql SEC |
| 39 @ byte 2025 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE FUNCTION public.settle_verified_receipt() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'p |
| 39 @ byte 2763 | CreateTrigStmt | Object owner or delegated DDL rights | CREATE TRIGGER settle_verified_receipt AFTER INSERT ON public.verification_receipts FOR EACH ROW EXECUTE PROCEDURE publi |
| 39 @ byte 2912 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE FUNCTION public.confirm_verification(_key text, _ref text) RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET sea |
| 39 @ byte 3255 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE FUNCTION public.refund_verification(_key text) RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path TO  |
| 39 @ byte 4039 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE FUNCTION public.reconcile_verifications() RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'p |
| 39 @ byte 4485 | GrantStmt | Object owner or grant option | REVOKE ALL PRIVILEGES ON FUNCTION public.reserve_verification (uuid, integer, text), public.settle_verified_receipt (),  |
| 39 @ byte 4727 | GrantStmt | Object owner or grant option | GRANT EXECUTE ON FUNCTION public.reserve_verification (uuid, integer, text), public.confirm_verification (text, text), p |
| 39 @ byte 4931 | GrantStmt | Object owner or grant option | REVOKE INSERT, UPDATE, DELETE, TRUNCATE ON TABLE public.verification_jobs FROM PUBLIC, anon, authenticated, service_role |
| 39 @ byte 5041 | GrantStmt | Object owner or grant option | REVOKE EXECUTE ON FUNCTION public.settle_verified_receipt () FROM service_role |
| 39 @ byte 5121 | GrantStmt | Object owner or grant option | REVOKE TRUNCATE, REFERENCES, TRIGGER ON TABLE public.verification_jobs FROM PUBLIC, anon, authenticated, service_role |
| 40 @ byte 87 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.agent_conversations (user_id uuid NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE, id uuid NOT |
| 40 @ byte 322 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.agent_runs (user_id uuid NOT NULL, id uuid NOT NULL, conversation_id uuid NOT NULL, started_at times |
| 40 @ byte 813 | IndexStmt | Object owner or delegated DDL rights | CREATE INDEX agent_runs_history ON public.agent_runs (user_id, conversation_id, started_at DESC) |
| 40 @ byte 908 | IndexStmt | Object owner or delegated DDL rights | CREATE INDEX agent_runs_budget ON public.agent_runs (user_id, started_at DESC) |
| 40 @ byte 1062 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.agent_tool_calls (user_id uuid NOT NULL, run_id uuid NOT NULL, tool text NOT NULL CHECK (tool IN ('r |
| 40 @ byte 1398 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.agent_conversations ENABLE ROW LEVEL SECURITY  |
| 40 @ byte 1464 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.agent_runs ENABLE ROW LEVEL SECURITY  |
| 40 @ byte 1521 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.agent_tool_calls ENABLE ROW LEVEL SECURITY  |
| 40 @ byte 1584 | GrantStmt | Object owner or grant option | REVOKE ALL PRIVILEGES ON TABLE public.agent_conversations, public.agent_runs, public.agent_tool_calls FROM PUBLIC, anon, |
| 40 @ byte 1699 | GrantStmt | Object owner or grant option | GRANT SELECT ON TABLE public.agent_conversations, public.agent_runs, public.agent_tool_calls TO authenticated, service_r |
| 40 @ byte 1815 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY own_conversations ON public.agent_conversations AS PERMISSIVE FOR select TO authenticated USING (auth.uid( |
| 40 @ byte 1933 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY own_runs ON public.agent_runs AS PERMISSIVE FOR select TO authenticated USING (auth.uid() = user_id) |
| 40 @ byte 2033 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY own_calls ON public.agent_tool_calls AS PERMISSIVE FOR select TO authenticated USING (auth.uid() = user_id |
| 40 @ byte 2141 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE FUNCTION public.claim_agent_run(_user uuid, _conversation uuid, _run uuid, _tool text) RETURNS text LANGUAGE plpg |
| 40 @ byte 3164 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE FUNCTION public.finish_agent_run(_user uuid, _run uuid, _status text) RETURNS void LANGUAGE plpgsql SECURITY DEFI |
| 40 @ byte 3527 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE FUNCTION public.expire_agent_runs() RETURNS void LANGUAGE sql SECURITY DEFINER SET search_path TO 'pg_catalog', ' |
| 40 @ byte 3798 | GrantStmt | Object owner or grant option | REVOKE ALL PRIVILEGES ON FUNCTION public.claim_agent_run (uuid, uuid, uuid, text), public.finish_agent_run (uuid, uuid,  |
| 40 @ byte 3965 | GrantStmt | Object owner or grant option | GRANT EXECUTE ON FUNCTION public.claim_agent_run (uuid, uuid, uuid, text), public.finish_agent_run (uuid, uuid, text), p |
| 41 @ byte 99 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.agent_conversations ADD COLUMN language text NOT NULL DEFAULT 'auto' CHECK (language IN ('auto', 'bn' |
| 41 @ byte 299 | IndexStmt | Object owner or delegated DDL rights | CREATE INDEX agent_recent ON public.agent_conversations (user_id, updated_at DESC) |
| 41 @ byte 381 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.agent_runs ADD CONSTRAINT agent_run_owner UNIQUE (user_id, conversation_id, id) |
| 41 @ byte 478 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.agent_messages (seq bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, user_id uuid NOT NULL, conversa |
| 41 @ byte 1346 | IndexStmt | Object owner or delegated DDL rights | CREATE INDEX agent_message_history ON public.agent_messages (user_id, conversation_id, seq) |
| 41 @ byte 1436 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.agent_messages ENABLE ROW LEVEL SECURITY  |
| 41 @ byte 1497 | GrantStmt | Object owner or grant option | REVOKE ALL PRIVILEGES ON TABLE public.agent_messages FROM PUBLIC, anon, authenticated |
| 41 @ byte 1565 | GrantStmt | Object owner or grant option | GRANT SELECT ON TABLE public.agent_messages TO authenticated, service_role |
| 41 @ byte 1634 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY own_messages ON public.agent_messages AS PERMISSIVE FOR select TO authenticated USING (auth.uid() = user_i |
| 41 @ byte 1841 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE FUNCTION public.agent_chat(_user uuid, _action text, _conversation uuid = NULL, _run uuid = NULL, _language text  |
| 41 @ byte 6501 | GrantStmt | Object owner or grant option | REVOKE ALL PRIVILEGES ON FUNCTION public.agent_chat (uuid, text, uuid, uuid, text, text, text, uuid) FROM PUBLIC, anon,  |
| 41 @ byte 6615 | GrantStmt | Object owner or grant option | GRANT EXECUTE ON FUNCTION public.agent_chat (uuid, text, uuid, uuid, text, text, text, uuid) TO service_role |
| 42 @ byte 98 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.agent_messages DROP CONSTRAINT agent_messages_tool_check |
| 42 @ byte 175 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.agent_messages ADD CONSTRAINT agent_messages_tool_check CHECK (tool IN ('receipt_summary', 'admin_hea |
| 42 @ byte 544 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.agent_verifications (id uuid PRIMARY KEY, user_id uuid NOT NULL, conversation_id uuid NOT NULL, run_ |
| 42 @ byte 1925 | IndexStmt | Object owner or delegated DDL rights | CREATE INDEX verification_context ON public.agent_verifications (user_id, conversation_id, updated_at DESC) |
| 42 @ byte 2031 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.agent_verifications ENABLE ROW LEVEL SECURITY  |
| 42 @ byte 2097 | GrantStmt | Object owner or grant option | REVOKE ALL PRIVILEGES ON TABLE public.agent_verifications FROM PUBLIC, anon, authenticated |
| 42 @ byte 2170 | GrantStmt | Object owner or grant option | GRANT SELECT ON TABLE public.agent_verifications TO service_role |
| 42 @ byte 2317 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.agent_refund_events (execution_id uuid NOT NULL REFERENCES public.agent_verifications (id) ON DELETE |
| 42 @ byte 2561 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.agent_refund_events ENABLE ROW LEVEL SECURITY  |
| 42 @ byte 2627 | GrantStmt | Object owner or grant option | REVOKE ALL PRIVILEGES ON TABLE public.agent_refund_events FROM PUBLIC, anon, authenticated |
| 42 @ byte 2700 | GrantStmt | Object owner or grant option | GRANT SELECT ON TABLE public.agent_refund_events TO service_role |
| 42 @ byte 2833 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE FUNCTION public.guard_agent_verification() RETURNS trigger LANGUAGE plpgsql SET search_path TO 'pg_catalog', 'pg_ |
| 42 @ byte 3535 | CreateTrigStmt | Object owner or delegated DDL rights | CREATE TRIGGER guard_job BEFORE DELETE OR UPDATE ON public.agent_verifications FOR EACH ROW EXECUTE PROCEDURE public.gua |
| 42 @ byte 3773 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE FUNCTION public.finish_agent_verification() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path TO  |
| 42 @ byte 4422 | CreateTrigStmt | Object owner or delegated DDL rights | CREATE TRIGGER z_agent_receipt AFTER INSERT ON public.verification_receipts FOR EACH ROW EXECUTE PROCEDURE public.finish |
| 42 @ byte 4565 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE FUNCTION public.agent_verify(_user uuid, _conversation uuid, _id uuid, _action text, _input jsonb) RETURNS jsonb  |
| 42 @ byte 7991 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE FUNCTION public.recover_agent_verifications() RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path TO ' |
| 42 @ byte 8456 | GrantStmt | Object owner or grant option | REVOKE ALL PRIVILEGES ON FUNCTION public.agent_verify (uuid, uuid, uuid, text, jsonb), public.recover_agent_verification |
| 42 @ byte 8664 | GrantStmt | Object owner or grant option | GRANT EXECUTE ON FUNCTION public.agent_verify (uuid, uuid, uuid, text, jsonb), public.recover_agent_verifications () TO  |
| 42 @ byte 8861 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.agent_messages ADD COLUMN report_ref uuid |
| 42 @ byte 8923 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE FUNCTION public.agent_report_ref(_user uuid, _conversation uuid, _id uuid, _requested uuid) RETURNS uuid LANGUAGE |
| 42 @ byte 10197 | GrantStmt | Object owner or grant option | REVOKE ALL PRIVILEGES ON FUNCTION public.agent_report_ref (uuid, uuid, uuid, uuid) FROM PUBLIC, anon, authenticated |
| 42 @ byte 10297 | GrantStmt | Object owner or grant option | GRANT EXECUTE ON FUNCTION public.agent_report_ref (uuid, uuid, uuid, uuid) TO service_role |
| 42 @ byte 10394 | GrantStmt | Object owner or grant option | REVOKE EXECUTE ON FUNCTION public.finish_agent_verification (), public.guard_agent_verification () FROM service_role |
| 42 @ byte 10510 | GrantStmt | Object owner or grant option | REVOKE TRUNCATE, REFERENCES, TRIGGER ON TABLE public.agent_conversations, public.agent_runs, public.agent_tool_calls, pu |
| 43 @ byte 7 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.agent_messages DROP CONSTRAINT agent_messages_tool_check |
| 43 @ byte 84 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.agent_messages ADD CONSTRAINT agent_messages_tool_check CHECK (tool IN ('receipt_summary', 'admin_hea |
| 43 @ byte 460 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.mcp_servers (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), target text UNIQUE NOT NULL, name text N |
| 43 @ byte 1359 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.mcp_tools (server_id uuid REFERENCES public.mcp_servers, name text NOT NULL, alias text UNIQUE NOT N |
| 43 @ byte 2003 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.mcp_executions (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), user_id uuid NOT NULL, conversation_i |
| 43 @ byte 3015 | IndexStmt | Object owner or delegated DDL rights | CREATE INDEX mcp_budget ON public.mcp_executions (user_id, server_id, tool, started_at DESC) |
| 43 @ byte 3105 | IndexStmt | Object owner or delegated DDL rights | CREATE INDEX mcp_recent ON public.mcp_executions (created_at DESC) |
| 43 @ byte 3172 | CreateStmt | Schema CREATE and referenced object rights | CREATE TABLE public.mcp_audit (execution_id uuid PRIMARY KEY, user_id uuid NOT NULL, conversation_id uuid NOT NULL, serv |
| 43 @ byte 3583 | IndexStmt | Object owner or delegated DDL rights | CREATE INDEX mcp_audit_recent ON public.mcp_audit (server_id, created_at DESC) |
| 43 @ byte 3661 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE FUNCTION public.mcp_record() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'pg_catalog', ' |
| 43 @ byte 4470 | CreateTrigStmt | Object owner or delegated DDL rights | CREATE TRIGGER mcp_log AFTER INSERT OR DELETE OR UPDATE ON public.mcp_executions FOR EACH ROW EXECUTE PROCEDURE public.m |
| 43 @ byte 4602 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE FUNCTION public.mcp_actor(_actor uuid, _conversation uuid, _run uuid) RETURNS jsonb LANGUAGE sql STABLE SECURITY  |
| 43 @ byte 5350 | CreateFunctionStmt | Schema CREATE and referenced object rights | CREATE FUNCTION public.mcp_cleanup() RETURNS void LANGUAGE sql SECURITY DEFINER SET search_path TO 'pg_catalog', 'pg_tem |
| 43 @ byte 5758 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.mcp_servers ENABLE ROW LEVEL SECURITY  |
| 43 @ byte 5816 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.mcp_tools ENABLE ROW LEVEL SECURITY  |
| 43 @ byte 5872 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.mcp_executions ENABLE ROW LEVEL SECURITY  |
| 43 @ byte 5933 | AlterTableStmt | Object owner or delegated DDL rights | ALTER TABLE public.mcp_audit ENABLE ROW LEVEL SECURITY  |
| 43 @ byte 5989 | GrantStmt | Object owner or grant option | REVOKE ALL PRIVILEGES ON TABLE public.mcp_servers, public.mcp_tools, public.mcp_executions, public.mcp_audit FROM PUBLIC |
| 43 @ byte 6123 | GrantStmt | Object owner or grant option | REVOKE ALL PRIVILEGES ON FUNCTION public.mcp_actor (uuid, uuid, uuid), public.mcp_cleanup (), public.mcp_record () FROM  |
| 43 @ byte 6265 | CreateRoleStmt | Role creator | CREATE ROLE verifai_gateway WITH NOLOGIN |
| 43 @ byte 6302 | GrantStmt | Object owner or grant option | GRANT USAGE ON SCHEMA public TO verifai_gateway |
| 43 @ byte 6351 | GrantStmt | Object owner or grant option | GRANT SELECT ON TABLE public.mcp_servers, public.mcp_tools, public.mcp_executions TO verifai_gateway |
| 43 @ byte 6445 | GrantStmt | Object owner or grant option | GRANT INSERT (target, name, description, endpoint, identity, auth), UPDATE (name, description, approval, status, generat |
| 43 @ byte 6687 | GrantStmt | Object owner or grant option | GRANT INSERT (server_id, name, alias, definition, schema_hash), UPDATE (present, definition, schema_hash, enabled, revis |
| 43 @ byte 6882 | GrantStmt | Object owner or grant option | GRANT INSERT (user_id, conversation_id, run_id, server_id, tool, revision, digest, sealed, input_bytes, locale), UPDATE  |
| 43 @ byte 7142 | GrantStmt | Object owner or grant option | GRANT SELECT ON TABLE public.mcp_audit TO verifai_gateway |
| 43 @ byte 7195 | GrantStmt | Object owner or grant option | GRANT EXECUTE ON FUNCTION public.mcp_actor (uuid, uuid, uuid), public.mcp_cleanup () TO verifai_gateway |
| 43 @ byte 7295 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY gateway_servers ON public.mcp_servers AS PERMISSIVE FOR all TO verifai_gateway USING (CURRENT_USER = 'veri |
| 43 @ byte 7526 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY gateway_tools ON public.mcp_tools AS PERMISSIVE FOR all TO verifai_gateway USING (CURRENT_USER = 'verifai_ |
| 43 @ byte 7753 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY gateway_jobs ON public.mcp_executions AS PERMISSIVE FOR all TO verifai_gateway USING (CURRENT_USER = 'veri |
| 43 @ byte 7984 | CreatePolicyStmt | Object owner or delegated DDL rights | CREATE POLICY gateway_logs ON public.mcp_audit AS PERMISSIVE FOR select TO verifai_gateway USING (CURRENT_USER = 'verifa |
| 43 @ byte 8166 | GrantStmt | Object owner or grant option | REVOKE ALL PRIVILEGES ON TABLE public.mcp_servers, public.mcp_tools, public.mcp_executions, public.mcp_audit FROM verifa |
| 43 @ byte 8276 | GrantStmt | Object owner or grant option | REVOKE TRUNCATE, REFERENCES, TRIGGER ON TABLE public.mcp_servers, public.mcp_tools, public.mcp_executions, public.mcp_au |
