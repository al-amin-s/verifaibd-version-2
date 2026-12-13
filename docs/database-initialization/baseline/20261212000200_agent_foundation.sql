begin;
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
commit;
