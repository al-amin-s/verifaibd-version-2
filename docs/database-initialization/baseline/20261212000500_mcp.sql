begin;
alter table public.agent_messages drop constraint agent_messages_tool_check;
alter table public.agent_messages add constraint agent_messages_tool_check check (
 tool in ('receipt_summary','admin_health_count','mcp') or
 tool ~ '^(get_capabilities|get_credit_balance|estimate_analysis_cost|analyze_media|get_verification_report|verify_receipt_signature|explain_report|export_report|list_analysis_history):[0-9a-f-]{0,36}:[0-9]{1,2}:(bn|en|banglish)$');

create table public.mcp_servers(
 id uuid primary key default gen_random_uuid(), target text unique not null, name text not null, description text not null,
 transport text not null default 'streamable-http' check(transport='streamable-http'),
 endpoint text not null unique check(endpoint like 'https://%'), identity text not null, auth text not null check(auth in ('none','bearer')),
 approval text not null default 'pending' check(approval in ('pending','approved','disabled','revoked')),
 status text not null default 'disconnected' check(status in ('disconnected','connecting','connected','unhealthy')),
 created_at timestamptz not null default now(), last_connection timestamptz,last_health timestamptz,last_failure timestamptz,
 protocol text, version text, latency_ms integer, failures integer not null default 0, retry_at timestamptz,
 generation uuid not null default gen_random_uuid()
);
create table public.mcp_tools(
 server_id uuid references public.mcp_servers, name text not null, alias text unique not null,
 definition jsonb not null,schema_hash text not null, present boolean not null default true,
 enabled boolean not null default false,permission text not null default 'admin' check(permission in ('public','authenticated','owned','admin')),
 effects boolean not null default true,timeout_ms integer not null default 12000 check(timeout_ms between 1000 and 20000),
 per_minute integer not null default 3 check(per_minute between 1 and 30),
 revision uuid not null default gen_random_uuid(),primary key(server_id,name)
);
create table public.mcp_executions(
 id uuid primary key default gen_random_uuid(), user_id uuid not null,conversation_id uuid not null,run_id uuid not null,
 foreign key(user_id,conversation_id,run_id) references public.agent_runs(user_id,conversation_id,id) on delete cascade,
 unique(user_id,run_id),server_id uuid not null,tool text not null,foreign key(server_id,tool) references public.mcp_tools,
 revision uuid not null,digest text not null, sealed text,input_bytes integer not null,output_bytes integer,
 decision text not null default 'pending',state text not null default 'pending' check(state in ('pending','declined','expired','running','success','failed','unknown','denied')),
 locale text not null,created_at timestamptz not null default now(),expires timestamptz not null default now()+interval '5 minutes',
 approval_id uuid unique, approved_at timestamptz,started_at timestamptz,finished_at timestamptz,duration_ms integer,error_code text,
 check((approval_id is null)=(approved_at is null))
);
create index mcp_budget on public.mcp_executions(user_id,server_id,tool,started_at desc);
create index mcp_recent on public.mcp_executions(created_at desc);
create table public.mcp_audit(
 execution_id uuid primary key,user_id uuid not null,conversation_id uuid not null,server_id uuid not null references public.mcp_servers,
 tool text not null, decision text not null,approval_id uuid,state text not null,started_at timestamptz,finished_at timestamptz,
 duration_ms integer,error_code text,input_bytes integer,output_bytes integer,created_at timestamptz not null
);
create index mcp_audit_recent on public.mcp_audit(server_id,created_at desc);
create function public.mcp_record() returns trigger language plpgsql security definer SET search_path = pg_catalog, pg_temp as $$
begin
 if tg_op='DELETE' then
   if old.state='running' then raise exception 'ACTIVE_JOB'; end if;
   return old;
 end if;
 insert into public.mcp_audit values(new.id,new.user_id,new.conversation_id,new.server_id,new.tool,new.decision,new.approval_id,new.state,new.started_at,new.finished_at,new.duration_ms,new.error_code,new.input_bytes,new.output_bytes,new.created_at)
 on conflict(execution_id) do update set decision=excluded.decision,approval_id=excluded.approval_id,state=excluded.state,started_at=excluded.started_at,finished_at=excluded.finished_at,duration_ms=excluded.duration_ms,error_code=excluded.error_code,output_bytes=excluded.output_bytes;
 return new;
end $$;
create trigger mcp_log after insert or update or delete on public.mcp_executions for each row execute function public.mcp_record();
create function public.mcp_actor(_actor uuid,_conversation uuid,_run uuid) returns jsonb language sql stable security definer SET search_path = pg_catalog, pg_temp as $$
 select jsonb_build_object('admin',exists(select from public.profiles where id=_actor and (is_admin or role='admin')),
 'active',exists(select from auth.users where id=_actor) and not exists(select from public.account_flags where user_id=_actor and suspended_at is not null),
 'running',exists(select from public.agent_runs where user_id=_actor and conversation_id=_conversation and id=_run and status='running'),
 'linked',exists(select from public.agent_messages where user_id=_actor and conversation_id=_conversation and run_id=_run and tool='mcp' and role='assistant'))
$$;
create function public.mcp_cleanup() returns void language sql security definer SET search_path = pg_catalog, pg_temp as $$
 update public.mcp_executions set state='expired',sealed=null,finished_at=now() where state='pending' and expires<=now();
 update public.mcp_executions set state='unknown',error_code='INTERRUPTED',finished_at=now() where state='running' and started_at<now()-interval '2 minutes';
$$;
alter table public.mcp_servers enable row level security;
alter table public.mcp_tools enable row level security;
alter table public.mcp_executions enable row level security;
alter table public.mcp_audit enable row level security;
revoke all on public.mcp_servers,public.mcp_tools,public.mcp_executions,public.mcp_audit from public,anon,authenticated,service_role;
revoke all on function public.mcp_actor(uuid,uuid,uuid),public.mcp_cleanup(),public.mcp_record() from public,anon,authenticated,service_role;
create role verifai_gateway nologin;
grant usage on schema public to verifai_gateway;
grant select on public.mcp_servers,public.mcp_tools,public.mcp_executions to verifai_gateway;
grant insert(target,name,description,endpoint,identity,auth),update(name,description,approval,status,generation,retry_at,protocol,version,latency_ms,last_connection,last_health,failures,last_failure) on public.mcp_servers to verifai_gateway;
grant insert(server_id,name,alias,definition,schema_hash),update(present,definition,schema_hash,enabled,revision,effects,permission,timeout_ms,per_minute) on public.mcp_tools to verifai_gateway;
grant insert(user_id,conversation_id,run_id,server_id,tool,revision,digest,sealed,input_bytes,locale),update(state,error_code,sealed,decision,finished_at,started_at,approved_at,approval_id,duration_ms,output_bytes) on public.mcp_executions to verifai_gateway;
grant select on public.mcp_audit to verifai_gateway;
grant execute on function public.mcp_actor(uuid,uuid,uuid),public.mcp_cleanup() to verifai_gateway;
create policy gateway_servers on public.mcp_servers to verifai_gateway using(current_user = 'verifai_gateway' OR pg_has_role(current_user,'verifai_gateway','USAGE')) with check(pg_has_role(current_user,'verifai_gateway','USAGE'));
create policy gateway_tools on public.mcp_tools to verifai_gateway using(current_user = 'verifai_gateway' OR pg_has_role(current_user,'verifai_gateway','USAGE')) with check(pg_has_role(current_user,'verifai_gateway','USAGE'));
create policy gateway_jobs on public.mcp_executions to verifai_gateway using(current_user = 'verifai_gateway' OR pg_has_role(current_user,'verifai_gateway','USAGE')) with check(pg_has_role(current_user,'verifai_gateway','USAGE'));
create policy gateway_logs on public.mcp_audit for select to verifai_gateway using(current_user = 'verifai_gateway' OR pg_has_role(current_user,'verifai_gateway','USAGE'));
commit;
