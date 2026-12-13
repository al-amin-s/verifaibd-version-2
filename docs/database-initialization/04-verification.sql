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
(1,'docs/database-initialization/baseline/20260522101609_36962a01-4cac-490f-9836-46ed3e0cdffb.sql','c2204d44c8820ae6e7970b1eb3c7dbfdfec9f82084f2880a4648412146ddf14d'),(2,'supabase/migrations/20260522101648_fa02e1de-5978-4170-8a8d-32ffdd939503.sql','60de1c99a2a0b5f504693e7045404398316ac8d4290fac8c5c389dd86bb4b72e'),(3,'docs/database-initialization/baseline/20260523201247_568aa9d6-0991-4baf-8985-3d6bcc88cf83.sql','d3986c3deaa70db9f1ce13ec50df666c6bc0fd577a14d487b7953b45e4e64b1b'),(4,'supabase/migrations/20260523201309_7aa63014-c89e-42db-af00-f608f61df2c5.sql','7d076494da9e467ad22e26061942c049b99daaa982ded3851f0b0c7d8b2f51e4'),(5,'supabase/migrations/20260524102409_e0bcd030-cecc-47ef-959d-a39296805ad5.sql','d0cccd0af67ec8a8b6d9580ce61a721659e7739dd5c1655cc9748bc11f327722'),(6,'supabase/migrations/20260526095457_3156ee32-bbd6-4027-a280-f1ac8a7fde89.sql','d76241c42dbb0c65effadae884ce25c5a5702d45eac3aa1ea8f898a2acb36ab2'),(7,'supabase/migrations/20260526095525_ff4d6341-289f-4b58-8ed3-0ff180fc10e9.sql','16bcad6fe10f041aee4cbd06a232d6c5cf06dc442e4f03b362e0cddce0341fca'),(8,'docs/database-initialization/baseline/20260526200330_eca43220-23ea-4340-a20b-160bb0f3afee.sql','67d55232532b18b0ca0455c7f0016e75eeef5f7bcbdc416401ef7ccfc0b4fc8a'),(9,'docs/database-initialization/baseline/20260526201810_dec54695-58c5-4b37-a06a-7adc03d84086.sql','776867212825ab047177ee5f8a7237ad3686f20c5b0f80d0f213bb1da2c41bae'),(10,'docs/database-initialization/baseline/20260526202844_eef62ee5-ca8e-4b2d-a19c-bef6ae115de2.sql','0aa196baf894398111e141145c2f7d38744b278ef5036465ebe6a1aa0178b5ec'),(11,'supabase/migrations/20260526204249_02268c22-b607-4d4c-8602-ff95b90d230d.sql','f918398786f86a29b2f14c2d89ed8c8a18db5d9fab078f5ef16b5b16f0aed67f'),(12,'supabase/migrations/20260527083443_68dc1fdb-a05d-4b27-9f24-9b72742a3650.sql','711e58c63b2460d05f9487bd2b712018b942c39f69af02b68c11b6696041fe48'),(13,'supabase/migrations/20260527083521_0eced833-a396-4772-b769-15ccc8fbaf49.sql','c30cb7b4f06a6be07ea7de764cbf0520abf90d6efad08681b79c4f2350c60615'),(14,'supabase/migrations/20260527090603_bfe91305-dcc8-4c05-a394-313e2c7b5ec2.sql','def1e35ec65e23a0a604f69d2fcc28a99348996142fb9e9b910fc677be20d8db'),(15,'docs/database-initialization/baseline/20260527092107_68b81778-584a-4b9b-b76f-538e8a491d6f.sql','ecc64d9b5733dbf926dd0a2836278517510dcda32d166f4fe1d58ed0368acd7d'),(16,'supabase/migrations/20260527093828_fb9251c1-a7d4-4f9b-95f3-65fdf945187d.sql','72b219e935b58381f0da2326d39e7a51ea06faa2ff01ce3cb38346bdbe5cd1c0'),(17,'supabase/migrations/20260527102640_74207224-de6b-49d6-9653-9b44495b686b.sql','4f422b51361d77a85251191febc8c9c0a8887ceaf81eac193cd1c6b5767b9329'),(18,'supabase/migrations/20260527133055_07044a9f-d7d0-4dce-92b7-15bb5723bc5d.sql','b9cdef1fe62cb09bf5f3574bd760882ed75d246ad13d3a25060b11c4ee97275b'),(19,'supabase/migrations/20260529141444_ff16599e-29c6-4f2d-9797-d84f8ea19eb9.sql','449c79f8f8280eb62d60fbb7e6904e2324f22fb5f8588714f70bb28fa3167687'),(20,'supabase/migrations/20260530065309_015b59c3-5164-4e5e-a130-1fee4263db5d.sql','6008daf025b4d0243eb48a7fb054124e55fd4494874df0faf8dcf247d18b9e85'),(21,'docs/database-initialization/baseline/20260530151138_89e9ad27-5690-4d3b-b270-b0ac56e1e912.sql','6cf34809964eab053736064eee32de04869f2c08fbd2f6b74e91c33e1cb4726a'),(22,'docs/database-initialization/baseline/20260530151215_786bd136-fbc7-4225-bf5f-231a371c4f83.sql','577be6868fe08a494c4f8b4ccd7c907bc7f3a6e5bbc1448c562a998e6e28e067'),(23,'docs/database-initialization/baseline/20260606203436_ed6d884c-85ab-4d78-9a78-d99d0bbd3db0.sql','a93ab30565dcc042b5e0e807b3188ba94230a7ad3b0c44e867872d058ca27de9'),(24,'supabase/migrations/20260606204433_422b7971-0183-49fb-a53f-556e7b2cddce.sql','ba70d98a3e83753cf3d9e892cb7da1ba21e00df566805205e345464192c859ad'),(25,'docs/database-initialization/baseline/20260608153357_69e5e078-2271-41f7-af8f-32ff8f44e046.sql','83db4dfd9eb851ae50f952e740629951af02f28523cd0409456b01fde0521ecc'),(26,'supabase/migrations/20260609200655_9f0f3cd2-fad1-4121-b66a-cc5b69c3a00e.sql','ff4fbae54378ee0175929d3d06ce3e380b26e4ba572af444632b10fb73db96e6'),(27,'docs/database-initialization/baseline/20260611054321_4f5bef76-eee2-4523-8d62-e28b8e36de03.sql','fab88e6538e4b216ae97a6fe6c2c1a0b006a54c38d4a337b7d0b10a3072a989a'),(28,'supabase/migrations/20260611065655_c6cf9b1d-250c-49c3-822d-008e1bde087c.sql','e91074a0f8e2a135aca26f8afc02b69fd781b0fd2440b60243dfeef317d5bdd4'),(29,'drizzle/migrations/0000_trust_receipts_api.sql','fdacd838d538fce87e3c2261aab27a5c018c5e3efbb7e57457216e9e80620efc'),(30,'drizzle/migrations/0001_reports_feedback_ratelimit.sql','e21084d13b52d339656e7c93636a5ba610a1110297387c235376f546e3da51a2'),(31,'drizzle/migrations/0002_sandbox_keys.sql','a66edf1f423696efcb7174db40bd363d2f6c0f88f92013aefaca28d9393bef69'),(32,'docs/database-initialization/baseline/0003_pilots_reviews_health.sql','d1cef11399bc239a4d964a236bc32f185f4a9754e001eacdf8106a5f866adfcb'),(33,'drizzle/migrations/0004_tighten_open_policies.sql','e656e5085d3428afaf8ddecb60fcc18396d71618008175fb0a4c19b77cff10a4'),(34,'docs/database-initialization/baseline/0005_credits_foundation.sql','ab6b24948227b24378d17b25260165b8ab93af01475d15028a1681a28b97ba01'),(35,'docs/database-initialization/baseline/0006_billing_and_org_teams.sql','bfcf969b9dbc35f115f3353c0aed5b6c497be38a9345d8b696023cca69aed5f1'),(36,'drizzle/migrations/0007_restrict_app_settings_reads.sql','02128b35957bf6b3dde1c7f33b489e76c93cc43a926780b4414deeb27cdcdc34'),(37,'docs/database-initialization/baseline/0008_credit_allocations_and_pricing.sql','ce75f53508fd9478e1859c6aabe1ea448b49c7874f3dbf669f7e44330239eb03'),(38,'docs/database-initialization/baseline/0009_owner_admin_on_confirm.sql','40e2f958d05d39faefd50d29771b64dfae2c876c606dba78c46c42741e52b290'))
 SELECT FROM expected FULL JOIN verifai_init.baseline_v411 USING(position,source,checksum)
 WHERE expected.position IS NULL OR baseline_v411.position IS NULL)
 THEN RAISE EXCEPTION 'Unexpected migration history. Stop and reconcile'; END IF;
END;
$guard$;
-- 39: docs/database-initialization/baseline/20261212000100_verification_settlement.sql
-- Requires Drizzle 0000 through 0009. No backfill or change to existing reservations.


create table public.verification_jobs (
  job_key text primary key check (length(job_key) between 1 and 180),
  user_id uuid not null,
  state text not null default 'reserved' check (state in ('reserved','consumed','refunded')),
  started_at timestamptz not null default now(),
  receipt_id uuid unique,
  check ((state='consumed') = (receipt_id is not null))
);
alter table public.verification_jobs enable row level security;
revoke all on public.verification_jobs from public,anon,authenticated;
grant select on public.verification_jobs to service_role;
create index verification_retry on public.verification_jobs(user_id,started_at desc);
create index verification_pending on public.verification_jobs(started_at) where state='reserved';
alter table public.verification_receipts add column reservation_key text unique references public.verification_jobs(job_key);

create function public.reserve_verification(_user uuid,_amount int,_key text) returns int
language plpgsql security definer SET search_path = pg_catalog, pg_temp as $$
begin
  perform pg_advisory_xact_lock(hashtext(_user::text));
  -- Compare the SHA-256 portion under the same account lock as the reservation.
  if left(_key,5)='auto:' and exists (
    select from public.verification_jobs where user_id=_user and left(job_key,70)=left(_key,70)
      and (state='reserved' or (state='consumed' and started_at>now()-interval '5 minutes'))
  ) then raise exception 'DUPLICATE_JOB'; end if;
  if exists(select from public.credit_ledger where idempotency_key in (_key,_key||':refund')) then
    raise exception 'DUPLICATE_JOB';
  end if;
  insert into public.verification_jobs(job_key,user_id) values (_key,_user)
    on conflict do nothing;
  if not found then raise exception 'DUPLICATE_JOB'; end if;
  return public.reserve_credits(_user,_amount,_key);
end $$;

-- Receipt insertion and settlement commit together. A client timeout cannot undo a committed result.
create function public.settle_verified_receipt() returns trigger
language plpgsql security definer SET search_path = pg_catalog, pg_temp as $$
begin
  if new.reservation_key is null then return new; end if;
  update public.verification_jobs set state='consumed',receipt_id=new.id
    where job_key=new.reservation_key and user_id=new.user_id and state='reserved';
  if not found then raise exception 'INVALID_RESERVATION'; end if;
  perform public.consume_credits(new.reservation_key,new.id::text);
  if not exists(select from public.credit_ledger where idempotency_key=new.reservation_key
    and user_id=new.user_id and reason='usage' and ref_id=new.id::text) then
    raise exception 'UNSETTLED_USAGE';
  end if;
  return new;
end $$;
create trigger settle_verified_receipt after insert on public.verification_receipts
for each row execute function public.settle_verified_receipt();

create function public.confirm_verification(_key text,_ref text) returns void
language plpgsql security definer SET search_path = pg_catalog, pg_temp as $$
begin
  if not exists(select from public.verification_jobs where job_key=_key and state='consumed'
    and receipt_id::text=_ref) then raise exception 'UNSETTLED_USAGE'; end if;
end $$;

create function public.refund_verification(_key text) returns void
language plpgsql security definer SET search_path = pg_catalog, pg_temp as $$
declare current_state text;
begin
  select state into current_state from public.verification_jobs where job_key=_key for update;
  if current_state='refunded' then return; end if;
  if current_state is distinct from 'reserved' then raise exception 'NOT_REFUNDABLE'; end if;
  perform public.refund_credits(_key);
  if not exists(select from public.credit_ledger where idempotency_key=_key||':refund' and reason='refund')
    then raise exception 'REFUND_FAILED'; end if;
  update public.verification_jobs set state='refunded' where job_key=_key;
end $$;

-- Operator or trusted scheduler only. A late receipt cannot settle an expired job.
create function public.reconcile_verifications() returns int
language plpgsql security definer SET search_path = pg_catalog, pg_temp as $$
declare k text; n int := 0;
begin
  for k in select job_key from public.verification_jobs where state='reserved'
    and started_at < now()-interval '1 hour' order by started_at limit 100 for update skip locked
  loop
    perform public.refund_verification(k);
    n := n+1;
  end loop;
  return n;
end $$;
revoke all on function public.reserve_verification(uuid,int,text), public.settle_verified_receipt(),
 public.confirm_verification(text,text), public.refund_verification(text), public.reconcile_verifications()
 from public,anon,authenticated;
grant execute on function public.reserve_verification(uuid,int,text), public.confirm_verification(text,text),
 public.refund_verification(text), public.reconcile_verifications() to service_role;
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (39,'docs/database-initialization/baseline/20261212000100_verification_settlement.sql','a843c3b625d8b188efd942e8ec0e63c3c7879312eda19fcec5e4ea4270549df3');
REVOKE INSERT,UPDATE,DELETE,TRUNCATE ON public.verification_jobs FROM PUBLIC,anon,authenticated,service_role;
REVOKE EXECUTE ON FUNCTION public.settle_verified_receipt() FROM service_role;

REVOKE TRUNCATE,REFERENCES,TRIGGER ON public.verification_jobs FROM PUBLIC,anon,authenticated,service_role;
DO $guard$
BEGIN
 IF current_database()<>'postgres' OR current_user<>'postgres' OR session_user<>'postgres'
 OR to_regclass('supabase_migrations.schema_migrations') IS NOT NULL
 OR to_regclass('drizzle.__drizzle_migrations') IS NOT NULL
 OR EXISTS (WITH expected(position,source,checksum) AS (VALUES
(1,'docs/database-initialization/baseline/20260522101609_36962a01-4cac-490f-9836-46ed3e0cdffb.sql','c2204d44c8820ae6e7970b1eb3c7dbfdfec9f82084f2880a4648412146ddf14d'),(2,'supabase/migrations/20260522101648_fa02e1de-5978-4170-8a8d-32ffdd939503.sql','60de1c99a2a0b5f504693e7045404398316ac8d4290fac8c5c389dd86bb4b72e'),(3,'docs/database-initialization/baseline/20260523201247_568aa9d6-0991-4baf-8985-3d6bcc88cf83.sql','d3986c3deaa70db9f1ce13ec50df666c6bc0fd577a14d487b7953b45e4e64b1b'),(4,'supabase/migrations/20260523201309_7aa63014-c89e-42db-af00-f608f61df2c5.sql','7d076494da9e467ad22e26061942c049b99daaa982ded3851f0b0c7d8b2f51e4'),(5,'supabase/migrations/20260524102409_e0bcd030-cecc-47ef-959d-a39296805ad5.sql','d0cccd0af67ec8a8b6d9580ce61a721659e7739dd5c1655cc9748bc11f327722'),(6,'supabase/migrations/20260526095457_3156ee32-bbd6-4027-a280-f1ac8a7fde89.sql','d76241c42dbb0c65effadae884ce25c5a5702d45eac3aa1ea8f898a2acb36ab2'),(7,'supabase/migrations/20260526095525_ff4d6341-289f-4b58-8ed3-0ff180fc10e9.sql','16bcad6fe10f041aee4cbd06a232d6c5cf06dc442e4f03b362e0cddce0341fca'),(8,'docs/database-initialization/baseline/20260526200330_eca43220-23ea-4340-a20b-160bb0f3afee.sql','67d55232532b18b0ca0455c7f0016e75eeef5f7bcbdc416401ef7ccfc0b4fc8a'),(9,'docs/database-initialization/baseline/20260526201810_dec54695-58c5-4b37-a06a-7adc03d84086.sql','776867212825ab047177ee5f8a7237ad3686f20c5b0f80d0f213bb1da2c41bae'),(10,'docs/database-initialization/baseline/20260526202844_eef62ee5-ca8e-4b2d-a19c-bef6ae115de2.sql','0aa196baf894398111e141145c2f7d38744b278ef5036465ebe6a1aa0178b5ec'),(11,'supabase/migrations/20260526204249_02268c22-b607-4d4c-8602-ff95b90d230d.sql','f918398786f86a29b2f14c2d89ed8c8a18db5d9fab078f5ef16b5b16f0aed67f'),(12,'supabase/migrations/20260527083443_68dc1fdb-a05d-4b27-9f24-9b72742a3650.sql','711e58c63b2460d05f9487bd2b712018b942c39f69af02b68c11b6696041fe48'),(13,'supabase/migrations/20260527083521_0eced833-a396-4772-b769-15ccc8fbaf49.sql','c30cb7b4f06a6be07ea7de764cbf0520abf90d6efad08681b79c4f2350c60615'),(14,'supabase/migrations/20260527090603_bfe91305-dcc8-4c05-a394-313e2c7b5ec2.sql','def1e35ec65e23a0a604f69d2fcc28a99348996142fb9e9b910fc677be20d8db'),(15,'docs/database-initialization/baseline/20260527092107_68b81778-584a-4b9b-b76f-538e8a491d6f.sql','ecc64d9b5733dbf926dd0a2836278517510dcda32d166f4fe1d58ed0368acd7d'),(16,'supabase/migrations/20260527093828_fb9251c1-a7d4-4f9b-95f3-65fdf945187d.sql','72b219e935b58381f0da2326d39e7a51ea06faa2ff01ce3cb38346bdbe5cd1c0'),(17,'supabase/migrations/20260527102640_74207224-de6b-49d6-9653-9b44495b686b.sql','4f422b51361d77a85251191febc8c9c0a8887ceaf81eac193cd1c6b5767b9329'),(18,'supabase/migrations/20260527133055_07044a9f-d7d0-4dce-92b7-15bb5723bc5d.sql','b9cdef1fe62cb09bf5f3574bd760882ed75d246ad13d3a25060b11c4ee97275b'),(19,'supabase/migrations/20260529141444_ff16599e-29c6-4f2d-9797-d84f8ea19eb9.sql','449c79f8f8280eb62d60fbb7e6904e2324f22fb5f8588714f70bb28fa3167687'),(20,'supabase/migrations/20260530065309_015b59c3-5164-4e5e-a130-1fee4263db5d.sql','6008daf025b4d0243eb48a7fb054124e55fd4494874df0faf8dcf247d18b9e85'),(21,'docs/database-initialization/baseline/20260530151138_89e9ad27-5690-4d3b-b270-b0ac56e1e912.sql','6cf34809964eab053736064eee32de04869f2c08fbd2f6b74e91c33e1cb4726a'),(22,'docs/database-initialization/baseline/20260530151215_786bd136-fbc7-4225-bf5f-231a371c4f83.sql','577be6868fe08a494c4f8b4ccd7c907bc7f3a6e5bbc1448c562a998e6e28e067'),(23,'docs/database-initialization/baseline/20260606203436_ed6d884c-85ab-4d78-9a78-d99d0bbd3db0.sql','a93ab30565dcc042b5e0e807b3188ba94230a7ad3b0c44e867872d058ca27de9'),(24,'supabase/migrations/20260606204433_422b7971-0183-49fb-a53f-556e7b2cddce.sql','ba70d98a3e83753cf3d9e892cb7da1ba21e00df566805205e345464192c859ad'),(25,'docs/database-initialization/baseline/20260608153357_69e5e078-2271-41f7-af8f-32ff8f44e046.sql','83db4dfd9eb851ae50f952e740629951af02f28523cd0409456b01fde0521ecc'),(26,'supabase/migrations/20260609200655_9f0f3cd2-fad1-4121-b66a-cc5b69c3a00e.sql','ff4fbae54378ee0175929d3d06ce3e380b26e4ba572af444632b10fb73db96e6'),(27,'docs/database-initialization/baseline/20260611054321_4f5bef76-eee2-4523-8d62-e28b8e36de03.sql','fab88e6538e4b216ae97a6fe6c2c1a0b006a54c38d4a337b7d0b10a3072a989a'),(28,'supabase/migrations/20260611065655_c6cf9b1d-250c-49c3-822d-008e1bde087c.sql','e91074a0f8e2a135aca26f8afc02b69fd781b0fd2440b60243dfeef317d5bdd4'),(29,'drizzle/migrations/0000_trust_receipts_api.sql','fdacd838d538fce87e3c2261aab27a5c018c5e3efbb7e57457216e9e80620efc'),(30,'drizzle/migrations/0001_reports_feedback_ratelimit.sql','e21084d13b52d339656e7c93636a5ba610a1110297387c235376f546e3da51a2'),(31,'drizzle/migrations/0002_sandbox_keys.sql','a66edf1f423696efcb7174db40bd363d2f6c0f88f92013aefaca28d9393bef69'),(32,'docs/database-initialization/baseline/0003_pilots_reviews_health.sql','d1cef11399bc239a4d964a236bc32f185f4a9754e001eacdf8106a5f866adfcb'),(33,'drizzle/migrations/0004_tighten_open_policies.sql','e656e5085d3428afaf8ddecb60fcc18396d71618008175fb0a4c19b77cff10a4'),(34,'docs/database-initialization/baseline/0005_credits_foundation.sql','ab6b24948227b24378d17b25260165b8ab93af01475d15028a1681a28b97ba01'),(35,'docs/database-initialization/baseline/0006_billing_and_org_teams.sql','bfcf969b9dbc35f115f3353c0aed5b6c497be38a9345d8b696023cca69aed5f1'),(36,'drizzle/migrations/0007_restrict_app_settings_reads.sql','02128b35957bf6b3dde1c7f33b489e76c93cc43a926780b4414deeb27cdcdc34'),(37,'docs/database-initialization/baseline/0008_credit_allocations_and_pricing.sql','ce75f53508fd9478e1859c6aabe1ea448b49c7874f3dbf669f7e44330239eb03'),(38,'docs/database-initialization/baseline/0009_owner_admin_on_confirm.sql','40e2f958d05d39faefd50d29771b64dfae2c876c606dba78c46c42741e52b290'),(39,'docs/database-initialization/baseline/20261212000100_verification_settlement.sql','a843c3b625d8b188efd942e8ec0e63c3c7879312eda19fcec5e4ea4270549df3'))
 SELECT FROM expected FULL JOIN verifai_init.baseline_v411 USING(position,source,checksum)
 WHERE expected.position IS NULL OR baseline_v411.position IS NULL)
 THEN RAISE EXCEPTION 'Unexpected migration history. Stop and reconcile'; END IF;
END;
$guard$;
SELECT position,source,checksum FROM verifai_init.baseline_v411 WHERE position>38 ORDER BY position;
COMMIT;
