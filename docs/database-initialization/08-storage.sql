BEGIN;
SET LOCAL lock_timeout='5s';
SELECT pg_advisory_xact_lock(4120042);
DO $guard$
BEGIN
 IF session_user<>'postgres' OR current_user<>'postgres' OR current_database()<>'postgres'
 OR (SELECT count(*) FROM verifai_init.baseline_v411)<>43
 OR to_regclass('verifai_init.storage_v411') IS NOT NULL
 OR (SELECT count(*) FROM storage.buckets WHERE
 (id='uploads' AND NOT public) OR (id IN ('team-avatars','presentations') AND public)) <> 3
 THEN RAISE EXCEPTION 'Unexpected bucket configuration'; END IF;
END;
$guard$;
UPDATE storage.buckets SET file_size_limit=5242880,allowed_mime_types=ARRAY['image/png','image/jpeg','image/webp'] WHERE id='team-avatars';
UPDATE storage.buckets SET file_size_limit=20971520,allowed_mime_types=ARRAY['application/pdf','image/jpeg','image/png','image/webp','application/vnd.openxmlformats-officedocument.presentationml.presentation'] WHERE id='presentations';
UPDATE storage.buckets SET file_size_limit=10485760,allowed_mime_types=ARRAY['image/png','image/jpeg','image/webp','application/pdf'] WHERE id='uploads';
CREATE TABLE verifai_init.storage_v411 AS
 SELECT id,public,file_size_limit,allowed_mime_types FROM storage.buckets WHERE id IN ('uploads','team-avatars','presentations');
REVOKE ALL ON verifai_init.storage_v411 FROM PUBLIC,anon,authenticated,service_role;
SELECT id,public,file_size_limit,allowed_mime_types FROM storage.buckets WHERE id IN ('uploads','team-avatars','presentations');
COMMIT;
