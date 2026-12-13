begin;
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
commit;
