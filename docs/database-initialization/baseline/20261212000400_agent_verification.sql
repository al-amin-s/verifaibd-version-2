begin;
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
commit;
