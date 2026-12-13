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
(1,'docs/database-initialization/baseline/20260522101609_36962a01-4cac-490f-9836-46ed3e0cdffb.sql','c2204d44c8820ae6e7970b1eb3c7dbfdfec9f82084f2880a4648412146ddf14d'),(2,'supabase/migrations/20260522101648_fa02e1de-5978-4170-8a8d-32ffdd939503.sql','60de1c99a2a0b5f504693e7045404398316ac8d4290fac8c5c389dd86bb4b72e'),(3,'docs/database-initialization/baseline/20260523201247_568aa9d6-0991-4baf-8985-3d6bcc88cf83.sql','d3986c3deaa70db9f1ce13ec50df666c6bc0fd577a14d487b7953b45e4e64b1b'),(4,'supabase/migrations/20260523201309_7aa63014-c89e-42db-af00-f608f61df2c5.sql','7d076494da9e467ad22e26061942c049b99daaa982ded3851f0b0c7d8b2f51e4'),(5,'supabase/migrations/20260524102409_e0bcd030-cecc-47ef-959d-a39296805ad5.sql','d0cccd0af67ec8a8b6d9580ce61a721659e7739dd5c1655cc9748bc11f327722'),(6,'supabase/migrations/20260526095457_3156ee32-bbd6-4027-a280-f1ac8a7fde89.sql','d76241c42dbb0c65effadae884ce25c5a5702d45eac3aa1ea8f898a2acb36ab2'),(7,'supabase/migrations/20260526095525_ff4d6341-289f-4b58-8ed3-0ff180fc10e9.sql','16bcad6fe10f041aee4cbd06a232d6c5cf06dc442e4f03b362e0cddce0341fca'),(8,'docs/database-initialization/baseline/20260526200330_eca43220-23ea-4340-a20b-160bb0f3afee.sql','67d55232532b18b0ca0455c7f0016e75eeef5f7bcbdc416401ef7ccfc0b4fc8a'),(9,'docs/database-initialization/baseline/20260526201810_dec54695-58c5-4b37-a06a-7adc03d84086.sql','776867212825ab047177ee5f8a7237ad3686f20c5b0f80d0f213bb1da2c41bae'),(10,'docs/database-initialization/baseline/20260526202844_eef62ee5-ca8e-4b2d-a19c-bef6ae115de2.sql','0aa196baf894398111e141145c2f7d38744b278ef5036465ebe6a1aa0178b5ec'),(11,'supabase/migrations/20260526204249_02268c22-b607-4d4c-8602-ff95b90d230d.sql','f918398786f86a29b2f14c2d89ed8c8a18db5d9fab078f5ef16b5b16f0aed67f'),(12,'supabase/migrations/20260527083443_68dc1fdb-a05d-4b27-9f24-9b72742a3650.sql','711e58c63b2460d05f9487bd2b712018b942c39f69af02b68c11b6696041fe48'),(13,'supabase/migrations/20260527083521_0eced833-a396-4772-b769-15ccc8fbaf49.sql','c30cb7b4f06a6be07ea7de764cbf0520abf90d6efad08681b79c4f2350c60615'),(14,'supabase/migrations/20260527090603_bfe91305-dcc8-4c05-a394-313e2c7b5ec2.sql','def1e35ec65e23a0a604f69d2fcc28a99348996142fb9e9b910fc677be20d8db'),(15,'docs/database-initialization/baseline/20260527092107_68b81778-584a-4b9b-b76f-538e8a491d6f.sql','ecc64d9b5733dbf926dd0a2836278517510dcda32d166f4fe1d58ed0368acd7d'),(16,'supabase/migrations/20260527093828_fb9251c1-a7d4-4f9b-95f3-65fdf945187d.sql','72b219e935b58381f0da2326d39e7a51ea06faa2ff01ce3cb38346bdbe5cd1c0'),(17,'supabase/migrations/20260527102640_74207224-de6b-49d6-9653-9b44495b686b.sql','4f422b51361d77a85251191febc8c9c0a8887ceaf81eac193cd1c6b5767b9329'),(18,'supabase/migrations/20260527133055_07044a9f-d7d0-4dce-92b7-15bb5723bc5d.sql','b9cdef1fe62cb09bf5f3574bd760882ed75d246ad13d3a25060b11c4ee97275b'),(19,'supabase/migrations/20260529141444_ff16599e-29c6-4f2d-9797-d84f8ea19eb9.sql','449c79f8f8280eb62d60fbb7e6904e2324f22fb5f8588714f70bb28fa3167687'),(20,'supabase/migrations/20260530065309_015b59c3-5164-4e5e-a130-1fee4263db5d.sql','6008daf025b4d0243eb48a7fb054124e55fd4494874df0faf8dcf247d18b9e85'),(21,'docs/database-initialization/baseline/20260530151138_89e9ad27-5690-4d3b-b270-b0ac56e1e912.sql','6cf34809964eab053736064eee32de04869f2c08fbd2f6b74e91c33e1cb4726a'),(22,'docs/database-initialization/baseline/20260530151215_786bd136-fbc7-4225-bf5f-231a371c4f83.sql','577be6868fe08a494c4f8b4ccd7c907bc7f3a6e5bbc1448c562a998e6e28e067'),(23,'docs/database-initialization/baseline/20260606203436_ed6d884c-85ab-4d78-9a78-d99d0bbd3db0.sql','a93ab30565dcc042b5e0e807b3188ba94230a7ad3b0c44e867872d058ca27de9'),(24,'supabase/migrations/20260606204433_422b7971-0183-49fb-a53f-556e7b2cddce.sql','ba70d98a3e83753cf3d9e892cb7da1ba21e00df566805205e345464192c859ad'),(25,'docs/database-initialization/baseline/20260608153357_69e5e078-2271-41f7-af8f-32ff8f44e046.sql','83db4dfd9eb851ae50f952e740629951af02f28523cd0409456b01fde0521ecc'),(26,'supabase/migrations/20260609200655_9f0f3cd2-fad1-4121-b66a-cc5b69c3a00e.sql','ff4fbae54378ee0175929d3d06ce3e380b26e4ba572af444632b10fb73db96e6'),(27,'docs/database-initialization/baseline/20260611054321_4f5bef76-eee2-4523-8d62-e28b8e36de03.sql','fab88e6538e4b216ae97a6fe6c2c1a0b006a54c38d4a337b7d0b10a3072a989a'),(28,'supabase/migrations/20260611065655_c6cf9b1d-250c-49c3-822d-008e1bde087c.sql','e91074a0f8e2a135aca26f8afc02b69fd781b0fd2440b60243dfeef317d5bdd4'),(29,'drizzle/migrations/0000_trust_receipts_api.sql','fdacd838d538fce87e3c2261aab27a5c018c5e3efbb7e57457216e9e80620efc'),(30,'drizzle/migrations/0001_reports_feedback_ratelimit.sql','e21084d13b52d339656e7c93636a5ba610a1110297387c235376f546e3da51a2'),(31,'drizzle/migrations/0002_sandbox_keys.sql','a66edf1f423696efcb7174db40bd363d2f6c0f88f92013aefaca28d9393bef69'),(32,'docs/database-initialization/baseline/0003_pilots_reviews_health.sql','d1cef11399bc239a4d964a236bc32f185f4a9754e001eacdf8106a5f866adfcb'),(33,'drizzle/migrations/0004_tighten_open_policies.sql','e656e5085d3428afaf8ddecb60fcc18396d71618008175fb0a4c19b77cff10a4'),(34,'docs/database-initialization/baseline/0005_credits_foundation.sql','ab6b24948227b24378d17b25260165b8ab93af01475d15028a1681a28b97ba01'),(35,'docs/database-initialization/baseline/0006_billing_and_org_teams.sql','bfcf969b9dbc35f115f3353c0aed5b6c497be38a9345d8b696023cca69aed5f1'),(36,'drizzle/migrations/0007_restrict_app_settings_reads.sql','02128b35957bf6b3dde1c7f33b489e76c93cc43a926780b4414deeb27cdcdc34'),(37,'docs/database-initialization/baseline/0008_credit_allocations_and_pricing.sql','ce75f53508fd9478e1859c6aabe1ea448b49c7874f3dbf669f7e44330239eb03'),(38,'docs/database-initialization/baseline/0009_owner_admin_on_confirm.sql','40e2f958d05d39faefd50d29771b64dfae2c876c606dba78c46c42741e52b290'),(39,'docs/database-initialization/baseline/20261212000100_verification_settlement.sql','a843c3b625d8b188efd942e8ec0e63c3c7879312eda19fcec5e4ea4270549df3'))
 SELECT FROM expected FULL JOIN verifai_init.baseline_v411 USING(position,source,checksum)
 WHERE expected.position IS NULL OR baseline_v411.position IS NULL)
 THEN RAISE EXCEPTION 'Unexpected migration history. Stop and reconcile'; END IF;
END;
$guard$;
-- 40: docs/database-initialization/baseline/20261212000200_agent_foundation.sql
-- No free-form messages, payloads, outputs, URLs or binary columns in Phase 1.
create table public.agent_conversations (
  user_id uuid not null references auth.users(id) on delete cascade,
  id uuid not null default gen_random_uuid(),
  created_at timestamptz not null default now(),
  primary key(user_id,id)
);
create table public.agent_runs (
  user_id uuid not null,
  id uuid not null,
  conversation_id uuid not null,
  started_at timestamptz not null default now(),
  finished_at timestamptz,
  status text not null default 'running' check(status in ('running','succeeded','failed','cancelled','timeout')),
  primary key(user_id,id),
  foreign key(user_id,conversation_id) references public.agent_conversations(user_id,id) on delete cascade,
  check((finished_at is null) = (status='running'))
);
create index agent_runs_history on public.agent_runs(user_id,conversation_id,started_at desc);
create index agent_runs_budget on public.agent_runs(user_id,started_at desc);
-- One call per run. No approval issuance or paid capability in this phase.
create table public.agent_tool_calls (
  user_id uuid not null,
  run_id uuid not null,
  tool text not null check(tool in ('receipt_summary','admin_health_count')),
  approval_id uuid check(approval_id is null),
  primary key(user_id,run_id),
  foreign key(user_id,run_id) references public.agent_runs(user_id,id) on delete cascade
);
alter table public.agent_conversations enable row level security;
alter table public.agent_runs enable row level security;
alter table public.agent_tool_calls enable row level security;
revoke all on public.agent_conversations,public.agent_runs,public.agent_tool_calls from public,anon,authenticated;
grant select on public.agent_conversations,public.agent_runs,public.agent_tool_calls to authenticated,service_role;
create policy own_conversations on public.agent_conversations for select to authenticated using (auth.uid()=user_id);
create policy own_runs on public.agent_runs for select to authenticated using (auth.uid()=user_id);
create policy own_calls on public.agent_tool_calls for select to authenticated using (auth.uid()=user_id);

create function public.claim_agent_run(_user uuid,_conversation uuid,_run uuid,_tool text) returns text
language plpgsql security definer SET search_path = pg_catalog, pg_temp as $$
begin
  perform pg_advisory_xact_lock(hashtext('agent:'||_user::text));
  if exists(select from public.account_flags where user_id=_user and suspended_at is not null)
    or (_tool='admin_health_count' and public.is_admin(_user) is not true) then return 'FORBIDDEN'; end if;
  if exists(select from public.agent_runs where user_id=_user and id=_run) then return 'DUPLICATE'; end if;
  if (select count(*) from public.agent_runs where user_id=_user and started_at>now()-interval '1 minute')>=10
    then return 'BUDGET'; end if;
  insert into public.agent_conversations(user_id,id) values(_user,_conversation) on conflict do nothing;
  insert into public.agent_runs(user_id,id,conversation_id) values(_user,_run,_conversation);
  insert into public.agent_tool_calls(user_id,run_id,tool) values(_user,_run,_tool);
  return 'CLAIMED';
end $$;

create function public.finish_agent_run(_user uuid,_run uuid,_status text) returns void
language plpgsql security definer SET search_path = pg_catalog, pg_temp as $$
begin
  update public.agent_runs set status=_status, finished_at=now()
    where user_id=_user and id=_run and status='running';
  if not found then raise exception 'NOT_RUNNING'; end if;
end $$;

create function public.expire_agent_runs() returns void
language sql security definer SET search_path = pg_catalog, pg_temp as $$
  update public.agent_runs set status='timeout', finished_at=now()
    where status='running' and started_at<now()-interval '5 minutes';
$$;
revoke all on function public.claim_agent_run(uuid,uuid,uuid,text), public.finish_agent_run(uuid,uuid,text),public.expire_agent_runs() from public,anon,authenticated;
grant execute on function public.claim_agent_run(uuid,uuid,uuid,text), public.finish_agent_run(uuid,uuid,text),public.expire_agent_runs() to service_role;
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (40,'docs/database-initialization/baseline/20261212000200_agent_foundation.sql','a8c05d7b980272c57e3b153916d56b37677c62e711619f8a63c65d156739f518');
-- 41: docs/database-initialization/baseline/20261212000300_agent_chat.sql
-- This migration follows the Phase 1 agent schema. Only text and bounded, typed proposals.
alter table public.agent_conversations
  add column language text not null default 'auto' check(language in ('auto','bn','en','banglish')),
  add column updated_at timestamptz not null default now();
create index agent_recent on public.agent_conversations(user_id,updated_at desc);
alter table public.agent_runs add constraint agent_run_owner unique(user_id,conversation_id,id);
create table public.agent_messages (
  seq bigint generated always as identity primary key,
  user_id uuid not null, conversation_id uuid not null, run_id uuid not null,
  role text not null check(role in ('user','assistant')),
  content text not null check(length(content) between 1 and 12000 and
    content !~* '(data:[^[:space:]]*,|[a-z0-9+/=_-]{160,}|[[:cntrl:]]{10,})'),
  tool text check(tool in ('receipt_summary','admin_health_count')),
  receipt_id uuid, tool_run_id uuid unique,
  check ((tool is null) = (tool_run_id is null)),
  created_at timestamptz not null default now(),
  unique(user_id,run_id,role),
  check(role='assistant' or tool is null),
  check((receipt_id is not null) = coalesce(tool='receipt_summary',false)),
  foreign key(user_id,conversation_id,run_id)
     references public.agent_runs(user_id,conversation_id,id) on delete cascade
);
create index agent_message_history on public.agent_messages(user_id,conversation_id,seq);
alter table public.agent_messages enable row level security;
revoke all on public.agent_messages from public,anon,authenticated;
grant select on public.agent_messages to authenticated,service_role;
create policy own_messages on public.agent_messages for select to authenticated using (auth.uid()=user_id);

-- Serialize state changes across Worker instances. The server supplies _user from verified auth.
create function public.agent_chat(_user uuid,_action text,_conversation uuid default null,
  _run uuid default null,_language text default null,_content text default null,
  _tool text default null,_receipt uuid default null) returns jsonb
language plpgsql security definer SET search_path = pg_catalog, pg_temp as $$
declare result jsonb; lang text; proposal_id uuid;
begin
  if _user is null or exists(select from public.account_flags where user_id=_user and suspended_at is not null)
    then return '{"code":"FORBIDDEN"}'; end if;
  if _action='list' then
    select coalesce(jsonb_agg(item order by item.updated_at desc),'[]') into result from (
      select c.id,c.language,c.updated_at,
        (select left(m.content,64) from public.agent_messages m where m.user_id=_user and m.conversation_id=c.id
          and m.role='user' order by seq limit 1) title
      from public.agent_conversations c where c.user_id=_user
    ) item;
    return jsonb_build_object('conversations',result);
  end if;
  if _action<>'get' then perform pg_advisory_xact_lock(hashtext('agent:'||_user::text)); end if;
  if _action='create' then
    insert into public.agent_conversations(user_id,id,language) values(_user,_conversation,_language)
    on conflict do nothing;
    return jsonb_build_object('id',_conversation);
  end if;
  select language into lang from public.agent_conversations where user_id=_user and id=_conversation;
  if not found then return '{"code":"NOT_FOUND"}'; end if;
  if _action='preference' then
    update public.agent_conversations set language=_language where user_id=_user and id=_conversation;
    return jsonb_build_object('language',_language);
  elsif _action='delete' then
    delete from public.agent_conversations where user_id=_user and id=_conversation;
    return '{"deleted":true}';
  elsif _action='get' then
    select coalesce(jsonb_agg(jsonb_build_object('runId',m.run_id,'role',m.role,'content',m.content,
      'time',m.created_at,'status',r.status,'tool',m.tool,'receiptId',m.receipt_id,
      'toolRunId',m.tool_run_id,'toolStatus',tr.status) order by m.seq),'[]')
      into result from public.agent_messages m join public.agent_runs r on r.user_id=m.user_id and r.id=m.run_id
      left join public.agent_runs tr on tr.user_id=m.user_id and tr.conversation_id=m.conversation_id
        and tr.id=m.tool_run_id and exists(select from public.agent_tool_calls tc
          where tc.user_id=m.user_id and tc.run_id=tr.id and tc.tool=m.tool)
      where m.user_id=_user and m.conversation_id=_conversation;
    return jsonb_build_object('id',_conversation,'language',lang,'messages',result);
  elsif _action='begin' then
    if exists(select from public.agent_runs where user_id=_user and id=_run) then return '{"code":"DUPLICATE"}'; end if;
    if (select count(*) from public.agent_runs where user_id=_user and started_at>now()-interval '1 minute')>=10
      then return '{"code":"BUDGET"}'; end if;
    if exists(select from public.agent_runs where user_id=_user and conversation_id=_conversation
      and status='running' and started_at>now()-interval '90 seconds') then return '{"code":"BUSY"}'; end if;
    insert into public.agent_runs(user_id,id,conversation_id) values(_user,_run,_conversation);
    insert into public.agent_messages(user_id,conversation_id,run_id,role,content)
      values(_user,_conversation,_run,'user',_content);
    update public.agent_conversations set language=_language,updated_at=now() where user_id=_user and id=_conversation;
    select coalesce(jsonb_agg(item order by item.seq),'[]') into result from (
      select seq,role,content from public.agent_messages where user_id=_user and conversation_id=_conversation
      order by seq desc limit 12
    ) item;
    return jsonb_build_object('history',result);
  elsif _action in ('cancelled','timeout','failed','succeeded') then
    update public.agent_runs set status=_action,finished_at=now() where user_id=_user and conversation_id=_conversation
      and id=_run and status='running' and exists(select from public.agent_messages
        where user_id=_user and conversation_id=_conversation and run_id=_run and role='user');
    if not found then return '{"code":"NOT_RUNNING"}'; end if;
    if _action='succeeded' then
      if _tool is not null then proposal_id:=gen_random_uuid(); end if;
      insert into public.agent_messages(user_id,conversation_id,run_id,role,content,tool,receipt_id,tool_run_id)
        values(_user,_conversation,_run,'assistant',_content,_tool,_receipt,proposal_id);
    end if;
    return jsonb_build_object('status',_action,'toolRunId',proposal_id);
  end if;
  raise exception 'INVALID_ACTION';
end $$;
revoke all on function public.agent_chat(uuid,text,uuid,uuid,text,text,text,uuid) from public,anon,authenticated;
grant execute on function public.agent_chat(uuid,text,uuid,uuid,text,text,text,uuid) to service_role;
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (41,'docs/database-initialization/baseline/20261212000300_agent_chat.sql','e7b2446e3bffe694396ccf87bfd7c33151d437b7db5c96e680ff2ad79c588eea');
-- 42: docs/database-initialization/baseline/20261212000400_agent_verification.sql
-- Only server-validated proposal parameters. Never carry approval or price in a proposal.
alter table public.agent_messages drop constraint agent_messages_tool_check;
alter table public.agent_messages add constraint agent_messages_tool_check check (
 tool in ('receipt_summary','admin_health_count') or
 tool ~ '^(get_capabilities|get_credit_balance|estimate_analysis_cost|analyze_media|get_verification_report|verify_receipt_signature|explain_report|export_report|list_analysis_history):[0-9a-f-]{0,36}:[0-9]{1,2}:(bn|en|banglish)$');
create table public.agent_verifications (
 id uuid primary key, user_id uuid not null, conversation_id uuid not null, run_id uuid not null,
 foreign key(user_id,conversation_id,run_id) references public.agent_runs(user_id,conversation_id,id) on delete cascade,
 unique(user_id,run_id), operation text not null default 'analyze_media' check(operation='analyze_media'),
 hash text not null check(hash ~ '^[0-9a-f]{64}$'), mime text not null check(mime in ('video/mp4','video/webm','video/quicktime')),
 bytes integer not null check(bytes between 1 and 26214400), seconds float8 not null check(seconds>0 and seconds<=30),
 cost integer not null check(cost>=0), quote_id uuid unique not null default gen_random_uuid(),
 expires timestamptz not null default now()+interval '10 minutes',
 approval_id uuid unique references public.consent_records(id), approved_at timestamptz,
 reservation text unique references public.verification_jobs(job_key),
 receipt uuid unique, verified boolean not null default false,
 state text not null default 'awaiting_approval' check(state in ('awaiting_approval','processing','completed','cancelled','failed','refund_pending','refunded')),
 error_code text, retries integer not null default 0, created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 check((state='completed')=(receipt is not null and verified))
);
create index verification_context on public.agent_verifications(user_id,conversation_id,updated_at desc);
alter table public.agent_verifications enable row level security;
revoke all on public.agent_verifications from public,anon,authenticated;
grant select on public.agent_verifications to service_role;

-- Record settlement failures separately so recovery does not overwrite the incident.
create table public.agent_refund_events (
 execution_id uuid not null references public.agent_verifications(id) on delete cascade,
 attempt integer not null, occurred_at timestamptz not null default now(),
 primary key(execution_id,attempt)
);
alter table public.agent_refund_events enable row level security;
revoke all on public.agent_refund_events from public,anon,authenticated;
grant select on public.agent_refund_events to service_role;

-- A browser cannot discard a reservation by deleting its conversation.
create function public.guard_agent_verification() returns trigger language plpgsql SET search_path = pg_catalog, pg_temp as $$
begin
 if tg_op='DELETE' then
   if old.state in ('processing','refund_pending') then raise exception 'ACTIVE_JOB'; end if;
   return old;
 end if;
 if new.state='completed' then
   if old.state<>'processing' or new.approval_id is null then raise exception 'INVALID_STATE'; end if;
 elsif not ((old.state='awaiting_approval' and new.state in ('processing','cancelled')) or
   (old.state in ('processing','refund_pending') and new.state in ('failed','refund_pending','refunded'))) then
   raise exception 'INVALID_STATE';
 end if;
 new.updated_at:=now();
 return new;
end $$;
create trigger guard_job before update or delete on public.agent_verifications for each row execute function public.guard_agent_verification();

-- Runs after Phase 1 settlement, inside the same transaction, including unlimited accounts.
create function public.finish_agent_verification() returns trigger language plpgsql security definer SET search_path = pg_catalog, pg_temp as $$
begin
 if new.consent_id is null then return new; end if;
 if exists(select from public.agent_verifications where approval_id=new.consent_id) then
   update public.agent_verifications set state='completed',receipt=new.id,verified=true
    where approval_id=new.consent_id and user_id=new.user_id and hash=new.media_sha256
      and reservation is not distinct from new.reservation_key and state='processing';
   if not found then raise exception 'INVALID_APPROVAL'; end if;
 end if;
 return new;
end $$;
create trigger z_agent_receipt after insert on public.verification_receipts for each row execute function public.finish_agent_verification();

create function public.agent_verify(_user uuid,_conversation uuid,_id uuid,_action text,_input jsonb)
returns jsonb language plpgsql security definer SET search_path = pg_catalog, pg_temp as $$
declare j public.agent_verifications; r uuid; k text; a uuid; bal int; claimed boolean:=false;
begin
 perform pg_advisory_xact_lock(hashtext('agent:'||_user::text));
 select run_id into r from public.agent_messages where user_id=_user and conversation_id=_conversation
   and tool_run_id=_id and split_part(tool,':',1) in ('analyze_media','estimate_analysis_cost');
 if not found then raise exception 'NOT_FOUND'; end if;
 select * into j from public.agent_verifications where id=_id and user_id=_user and conversation_id=_conversation for update;
 if _action='quote' and j.id is null then
   insert into public.agent_verifications(id,user_id,conversation_id,run_id,hash,mime,bytes,seconds,cost)
     values(_id,_user,_conversation,r,_input->>'hash',_input->>'mime',(_input->>'bytes')::int,(_input->>'seconds')::float8,(_input->>'cost')::int)
     returning * into j;
 elsif j.id is null then return null;
 elsif _action='cancel' and j.state='awaiting_approval' then
   update public.agent_verifications set state='cancelled' where id=_id returning * into j;
 elsif _action='approve' and j.state='awaiting_approval' then
   if j.expires<=now() or _input->>'quote' is distinct from j.quote_id::text or
     _input->>'hash' is distinct from j.hash or (_input->>'cost')::int is distinct from j.cost or
     _input->>'mime' is distinct from j.mime or _input->>'consent' is distinct from 'true'
     then raise exception 'REQUOTE'; end if;
   if exists(select from public.agent_verifications where user_id=_user and hash=j.hash and
     (state in ('processing','refund_pending') or (state='completed' and updated_at>now()-interval '5 minutes')))
     then raise exception 'DUPLICATE_JOB'; end if;
   if j.cost>0 then
     k:='agent:'||_id;
     bal:=public.reserve_verification(_user,j.cost,k);
     if bal is null or bal<0 then raise exception 'RESERVATION_FAILED'; end if;
   elsif public.is_admin(_user) is not true then raise exception 'REQUOTE'; end if;
   insert into public.consent_records(purpose,retention_text,language) values
    ('Analyze one clip with Hugging Face','Temporary app upload. Provider retention unknown. Hash, receipt and execution metadata retained.',_input->>'language') returning id into a;
   update public.agent_verifications set state='processing',reservation=k,approval_id=a,approved_at=now() where id=_id returning * into j;
   claimed:=true;
 elsif (_action='fail' and j.state='processing') or (_action='recover' and
   (j.state='refund_pending' or (j.state='processing' and j.updated_at<now()-interval '1 hour'))) then
   if j.reservation is null then
     j.state:='failed';
   else
     begin
       perform public.refund_verification(j.reservation);
       j.state:='refunded';
     exception when others then
         j.state:='refund_pending';
         insert into public.agent_refund_events(execution_id,attempt) values(_id,j.retries+1);
       end;
   end if;
   update public.agent_verifications set state=j.state,retries=retries+1,
    error_code=coalesce(error_code,case when _input->>'error' in ('SIGNATURE','PROVIDER','TIMEOUT') then _input->>'error' else 'INTERRUPTED' end)
    where id=_id returning * into j;
 end if;
 return to_jsonb(j)||jsonb_build_object('claimed',claimed);
end $$;
create function public.recover_agent_verifications() returns void language plpgsql security definer SET search_path = pg_catalog, pg_temp as $$
declare j public.agent_verifications;
begin
 for j in select * from public.agent_verifications where state='refund_pending' or
 (state='processing' and updated_at<now()-interval '1 hour') order by updated_at limit 100 loop
 perform public.agent_verify(j.user_id,j.conversation_id,j.id,'recover','{}');
 end loop;
end $$;
revoke all on function public.agent_verify(uuid,uuid,uuid,text,jsonb),public.recover_agent_verifications(),public.finish_agent_verification(),public.guard_agent_verification() from public,anon,authenticated;
grant execute on function public.agent_verify(uuid,uuid,uuid,text,jsonb),public.recover_agent_verifications() to service_role;
-- Resolve once, using only operations available before this message.
alter table public.agent_messages add column report_ref uuid;
create function public.agent_report_ref(_user uuid,_conversation uuid,_id uuid,_requested uuid)
returns uuid language plpgsql security definer SET search_path = pg_catalog, pg_temp as $$
declare m public.agent_messages; target uuid;
begin
 select * into m from public.agent_messages where user_id=_user and conversation_id=_conversation and tool_run_id=_id for update;
 if not found then raise exception 'NOT_FOUND'; end if;
 target:=coalesce(_requested,m.report_ref);
 if target is null then
   select coalesce(p.report_ref,v.receipt,p.receipt_id) into target
    from public.agent_messages p left join public.agent_verifications v on v.id=p.tool_run_id and v.updated_at<=m.created_at
    where p.user_id=_user and p.conversation_id=_conversation and p.seq<m.seq and coalesce(p.report_ref,v.receipt,p.receipt_id) is not null
    order by p.seq desc limit 1;
   if target is null then
    select id into target from public.verification_receipts where user_id=_user and created_at<=m.created_at order by created_at desc limit 1;
   end if;
 end if;
 if not exists(select from public.verification_receipts where id=target and user_id=_user) then raise exception 'NOT_FOUND'; end if;
 update public.agent_messages set report_ref=target where seq=m.seq;
 return target;
end $$;
revoke all on function public.agent_report_ref(uuid,uuid,uuid,uuid) from public,anon,authenticated;
grant execute on function public.agent_report_ref(uuid,uuid,uuid,uuid) to service_role;
INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES (42,'docs/database-initialization/baseline/20261212000400_agent_verification.sql','6c65598ea638d0aa0ece4daa41c031d43bf23f82bc3a1abe1884616a168420b2');
REVOKE EXECUTE ON FUNCTION public.finish_agent_verification(),public.guard_agent_verification() FROM service_role;

REVOKE TRUNCATE,REFERENCES,TRIGGER ON public.agent_conversations,public.agent_runs,public.agent_tool_calls,public.agent_messages,public.agent_verifications,public.agent_refund_events FROM PUBLIC,anon,authenticated,service_role;
DO $guard$
BEGIN
 IF current_database()<>'postgres' OR current_user<>'postgres' OR session_user<>'postgres'
 OR to_regclass('supabase_migrations.schema_migrations') IS NOT NULL
 OR to_regclass('drizzle.__drizzle_migrations') IS NOT NULL
 OR EXISTS (WITH expected(position,source,checksum) AS (VALUES
(1,'docs/database-initialization/baseline/20260522101609_36962a01-4cac-490f-9836-46ed3e0cdffb.sql','c2204d44c8820ae6e7970b1eb3c7dbfdfec9f82084f2880a4648412146ddf14d'),(2,'supabase/migrations/20260522101648_fa02e1de-5978-4170-8a8d-32ffdd939503.sql','60de1c99a2a0b5f504693e7045404398316ac8d4290fac8c5c389dd86bb4b72e'),(3,'docs/database-initialization/baseline/20260523201247_568aa9d6-0991-4baf-8985-3d6bcc88cf83.sql','d3986c3deaa70db9f1ce13ec50df666c6bc0fd577a14d487b7953b45e4e64b1b'),(4,'supabase/migrations/20260523201309_7aa63014-c89e-42db-af00-f608f61df2c5.sql','7d076494da9e467ad22e26061942c049b99daaa982ded3851f0b0c7d8b2f51e4'),(5,'supabase/migrations/20260524102409_e0bcd030-cecc-47ef-959d-a39296805ad5.sql','d0cccd0af67ec8a8b6d9580ce61a721659e7739dd5c1655cc9748bc11f327722'),(6,'supabase/migrations/20260526095457_3156ee32-bbd6-4027-a280-f1ac8a7fde89.sql','d76241c42dbb0c65effadae884ce25c5a5702d45eac3aa1ea8f898a2acb36ab2'),(7,'supabase/migrations/20260526095525_ff4d6341-289f-4b58-8ed3-0ff180fc10e9.sql','16bcad6fe10f041aee4cbd06a232d6c5cf06dc442e4f03b362e0cddce0341fca'),(8,'docs/database-initialization/baseline/20260526200330_eca43220-23ea-4340-a20b-160bb0f3afee.sql','67d55232532b18b0ca0455c7f0016e75eeef5f7bcbdc416401ef7ccfc0b4fc8a'),(9,'docs/database-initialization/baseline/20260526201810_dec54695-58c5-4b37-a06a-7adc03d84086.sql','776867212825ab047177ee5f8a7237ad3686f20c5b0f80d0f213bb1da2c41bae'),(10,'docs/database-initialization/baseline/20260526202844_eef62ee5-ca8e-4b2d-a19c-bef6ae115de2.sql','0aa196baf894398111e141145c2f7d38744b278ef5036465ebe6a1aa0178b5ec'),(11,'supabase/migrations/20260526204249_02268c22-b607-4d4c-8602-ff95b90d230d.sql','f918398786f86a29b2f14c2d89ed8c8a18db5d9fab078f5ef16b5b16f0aed67f'),(12,'supabase/migrations/20260527083443_68dc1fdb-a05d-4b27-9f24-9b72742a3650.sql','711e58c63b2460d05f9487bd2b712018b942c39f69af02b68c11b6696041fe48'),(13,'supabase/migrations/20260527083521_0eced833-a396-4772-b769-15ccc8fbaf49.sql','c30cb7b4f06a6be07ea7de764cbf0520abf90d6efad08681b79c4f2350c60615'),(14,'supabase/migrations/20260527090603_bfe91305-dcc8-4c05-a394-313e2c7b5ec2.sql','def1e35ec65e23a0a604f69d2fcc28a99348996142fb9e9b910fc677be20d8db'),(15,'docs/database-initialization/baseline/20260527092107_68b81778-584a-4b9b-b76f-538e8a491d6f.sql','ecc64d9b5733dbf926dd0a2836278517510dcda32d166f4fe1d58ed0368acd7d'),(16,'supabase/migrations/20260527093828_fb9251c1-a7d4-4f9b-95f3-65fdf945187d.sql','72b219e935b58381f0da2326d39e7a51ea06faa2ff01ce3cb38346bdbe5cd1c0'),(17,'supabase/migrations/20260527102640_74207224-de6b-49d6-9653-9b44495b686b.sql','4f422b51361d77a85251191febc8c9c0a8887ceaf81eac193cd1c6b5767b9329'),(18,'supabase/migrations/20260527133055_07044a9f-d7d0-4dce-92b7-15bb5723bc5d.sql','b9cdef1fe62cb09bf5f3574bd760882ed75d246ad13d3a25060b11c4ee97275b'),(19,'supabase/migrations/20260529141444_ff16599e-29c6-4f2d-9797-d84f8ea19eb9.sql','449c79f8f8280eb62d60fbb7e6904e2324f22fb5f8588714f70bb28fa3167687'),(20,'supabase/migrations/20260530065309_015b59c3-5164-4e5e-a130-1fee4263db5d.sql','6008daf025b4d0243eb48a7fb054124e55fd4494874df0faf8dcf247d18b9e85'),(21,'docs/database-initialization/baseline/20260530151138_89e9ad27-5690-4d3b-b270-b0ac56e1e912.sql','6cf34809964eab053736064eee32de04869f2c08fbd2f6b74e91c33e1cb4726a'),(22,'docs/database-initialization/baseline/20260530151215_786bd136-fbc7-4225-bf5f-231a371c4f83.sql','577be6868fe08a494c4f8b4ccd7c907bc7f3a6e5bbc1448c562a998e6e28e067'),(23,'docs/database-initialization/baseline/20260606203436_ed6d884c-85ab-4d78-9a78-d99d0bbd3db0.sql','a93ab30565dcc042b5e0e807b3188ba94230a7ad3b0c44e867872d058ca27de9'),(24,'supabase/migrations/20260606204433_422b7971-0183-49fb-a53f-556e7b2cddce.sql','ba70d98a3e83753cf3d9e892cb7da1ba21e00df566805205e345464192c859ad'),(25,'docs/database-initialization/baseline/20260608153357_69e5e078-2271-41f7-af8f-32ff8f44e046.sql','83db4dfd9eb851ae50f952e740629951af02f28523cd0409456b01fde0521ecc'),(26,'supabase/migrations/20260609200655_9f0f3cd2-fad1-4121-b66a-cc5b69c3a00e.sql','ff4fbae54378ee0175929d3d06ce3e380b26e4ba572af444632b10fb73db96e6'),(27,'docs/database-initialization/baseline/20260611054321_4f5bef76-eee2-4523-8d62-e28b8e36de03.sql','fab88e6538e4b216ae97a6fe6c2c1a0b006a54c38d4a337b7d0b10a3072a989a'),(28,'supabase/migrations/20260611065655_c6cf9b1d-250c-49c3-822d-008e1bde087c.sql','e91074a0f8e2a135aca26f8afc02b69fd781b0fd2440b60243dfeef317d5bdd4'),(29,'drizzle/migrations/0000_trust_receipts_api.sql','fdacd838d538fce87e3c2261aab27a5c018c5e3efbb7e57457216e9e80620efc'),(30,'drizzle/migrations/0001_reports_feedback_ratelimit.sql','e21084d13b52d339656e7c93636a5ba610a1110297387c235376f546e3da51a2'),(31,'drizzle/migrations/0002_sandbox_keys.sql','a66edf1f423696efcb7174db40bd363d2f6c0f88f92013aefaca28d9393bef69'),(32,'docs/database-initialization/baseline/0003_pilots_reviews_health.sql','d1cef11399bc239a4d964a236bc32f185f4a9754e001eacdf8106a5f866adfcb'),(33,'drizzle/migrations/0004_tighten_open_policies.sql','e656e5085d3428afaf8ddecb60fcc18396d71618008175fb0a4c19b77cff10a4'),(34,'docs/database-initialization/baseline/0005_credits_foundation.sql','ab6b24948227b24378d17b25260165b8ab93af01475d15028a1681a28b97ba01'),(35,'docs/database-initialization/baseline/0006_billing_and_org_teams.sql','bfcf969b9dbc35f115f3353c0aed5b6c497be38a9345d8b696023cca69aed5f1'),(36,'drizzle/migrations/0007_restrict_app_settings_reads.sql','02128b35957bf6b3dde1c7f33b489e76c93cc43a926780b4414deeb27cdcdc34'),(37,'docs/database-initialization/baseline/0008_credit_allocations_and_pricing.sql','ce75f53508fd9478e1859c6aabe1ea448b49c7874f3dbf669f7e44330239eb03'),(38,'docs/database-initialization/baseline/0009_owner_admin_on_confirm.sql','40e2f958d05d39faefd50d29771b64dfae2c876c606dba78c46c42741e52b290'),(39,'docs/database-initialization/baseline/20261212000100_verification_settlement.sql','a843c3b625d8b188efd942e8ec0e63c3c7879312eda19fcec5e4ea4270549df3'),(40,'docs/database-initialization/baseline/20261212000200_agent_foundation.sql','a8c05d7b980272c57e3b153916d56b37677c62e711619f8a63c65d156739f518'),(41,'docs/database-initialization/baseline/20261212000300_agent_chat.sql','e7b2446e3bffe694396ccf87bfd7c33151d437b7db5c96e680ff2ad79c588eea'),(42,'docs/database-initialization/baseline/20261212000400_agent_verification.sql','6c65598ea638d0aa0ece4daa41c031d43bf23f82bc3a1abe1884616a168420b2'))
 SELECT FROM expected FULL JOIN verifai_init.baseline_v411 USING(position,source,checksum)
 WHERE expected.position IS NULL OR baseline_v411.position IS NULL)
 THEN RAISE EXCEPTION 'Unexpected migration history. Stop and reconcile'; END IF;
END;
$guard$;
SELECT position,source,checksum FROM verifai_init.baseline_v411 WHERE position>39 ORDER BY position;
COMMIT;
