-- Requires Drizzle 0000 through 0009. No backfill or change to existing reservations.
begin;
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
commit;
