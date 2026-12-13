ALTER TABLE public.credit_ledger ADD COLUMN IF NOT EXISTS source text, ADD COLUMN IF NOT EXISTS expires_at timestamptz;

CREATE TABLE public.credit_allocations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  source text NOT NULL CHECK (source IN ('welcome','subscription','purchased','promo','legacy')),
  original_amount integer NOT NULL CHECK (original_amount > 0),
  remaining_amount integer NOT NULL CHECK (remaining_amount >= 0 AND remaining_amount <= original_amount),
  issued_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz,
  ledger_id uuid UNIQUE
);
CREATE INDEX credit_allocations_user_idx ON public.credit_allocations(user_id, expires_at);
GRANT ALL ON public.credit_allocations TO service_role;
ALTER TABLE public.credit_allocations ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.credit_draws (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  ledger_id uuid NOT NULL,
  allocation_id uuid NOT NULL REFERENCES public.credit_allocations(id),
  amount integer NOT NULL CHECK (amount > 0)
);
CREATE INDEX credit_draws_ledger_idx ON public.credit_draws(ledger_id);
GRANT ALL ON public.credit_draws TO service_role;
ALTER TABLE public.credit_draws ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.account_flags (
  user_id uuid PRIMARY KEY,
  suspended_at timestamptz,
  suspend_reason text,
  updated_at timestamptz NOT NULL DEFAULT now()
);
GRANT ALL ON public.account_flags TO service_role;
ALTER TABLE public.account_flags ENABLE ROW LEVEL SECURITY;

-- Backfill: existing positive balances become one non-expiring legacy allocation.
INSERT INTO public.credit_allocations(user_id, source, original_amount, remaining_amount)
SELECT user_id, 'legacy', s, s FROM (SELECT user_id, SUM(delta)::int s FROM public.credit_ledger GROUP BY user_id) t WHERE s > 0;

CREATE OR REPLACE FUNCTION public.credit_ledger_allocate() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
DECLARE need int; a record; take int; orig uuid;
BEGIN
  IF NEW.reason = 'refund' AND right(NEW.idempotency_key,7)=':refund' THEN
    SELECT id INTO orig FROM public.credit_ledger WHERE idempotency_key = left(NEW.idempotency_key, length(NEW.idempotency_key) - 7) AND user_id=NEW.user_id AND delta=-NEW.delta AND reason='reserve';
    IF orig IS NULL OR (SELECT coalesce(sum(amount),0) FROM public.credit_draws WHERE ledger_id=orig) <> NEW.delta
      THEN RAISE EXCEPTION 'INVALID_DRAW'; ELSE
      UPDATE public.credit_allocations c SET remaining_amount = c.remaining_amount + d.amount
      FROM public.credit_draws d WHERE d.ledger_id = orig AND d.allocation_id = c.id;
      RETURN NEW;
    END IF;
  END IF;
  IF NEW.delta > 0 THEN
    INSERT INTO public.credit_allocations(user_id, source, original_amount, remaining_amount, expires_at, ledger_id)
    VALUES (NEW.user_id, COALESCE(NEW.source, CASE WHEN NEW.reason = 'purchase' THEN 'purchased' ELSE 'promo' END), NEW.delta, NEW.delta, NEW.expires_at, NEW.id);
  ELSIF NEW.delta < 0 THEN
    need := -NEW.delta;
    FOR a IN SELECT id, remaining_amount FROM public.credit_allocations
      WHERE user_id = NEW.user_id AND remaining_amount > 0 AND (expires_at IS NULL OR expires_at > now())
      ORDER BY expires_at ASC NULLS LAST, issued_at ASC FOR UPDATE
    LOOP
      EXIT WHEN need <= 0;
      take := LEAST(need, a.remaining_amount);
      UPDATE public.credit_allocations SET remaining_amount = remaining_amount - take WHERE id = a.id;
      INSERT INTO public.credit_draws(ledger_id, allocation_id, amount) VALUES (NEW.id, a.id, take);
      need := need - take;
    END LOOP;
    IF need > 0 THEN RAISE EXCEPTION 'INSUFFICIENT_CREDITS'; END IF;
  END IF;
  RETURN NEW;
END $$;
REVOKE EXECUTE ON FUNCTION public.credit_ledger_allocate() FROM PUBLIC, anon, authenticated;

CREATE TRIGGER credit_ledger_allocate AFTER INSERT ON public.credit_ledger
FOR EACH ROW EXECUTE FUNCTION public.credit_ledger_allocate();

CREATE OR REPLACE FUNCTION public.credit_balance(_user uuid) RETURNS integer
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
  SELECT COALESCE(SUM(remaining_amount),0)::int FROM public.credit_allocations
  WHERE user_id = _user AND (expires_at IS NULL OR expires_at > now())
$$;

CREATE OR REPLACE FUNCTION public.grant_credits_src(_user uuid, _amount int, _reason text, _note text, _key text, _source text, _expires timestamptz) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
  IF nullif(btrim(_key),'') IS NULL OR right(_key,7)=':refund'
    OR _amount IS NULL OR _amount=0 OR (_amount<0 AND _reason<>'adjustment')
    OR _reason NOT IN ('adjustment','grant','purchase','refund')
    OR (_reason='refund' AND _key NOT LIKE 'admin:%') THEN RAISE EXCEPTION 'INVALID_GRANT'; END IF;
  PERFORM pg_advisory_xact_lock(hashtext(_user::text));
  IF _reason='purchase' THEN
    PERFORM pg_advisory_xact_lock(411,hashtext(_key));
    IF EXISTS (SELECT FROM public.org_ledger WHERE idempotency_key=_key) THEN RAISE EXCEPTION 'KEY_MISMATCH'; END IF;
  END IF;
  INSERT INTO public.credit_ledger(user_id, delta, reason, note, idempotency_key, source, expires_at)
  VALUES (_user, _amount, _reason, _note, _key, _source, _expires)
  ON CONFLICT (idempotency_key) DO NOTHING;
  IF NOT FOUND AND NOT EXISTS (SELECT FROM public.credit_ledger WHERE idempotency_key=_key AND user_id=_user AND delta=_amount AND reason=_reason AND source IS NOT DISTINCT FROM _source AND expires_at IS NOT DISTINCT FROM _expires)
  THEN RAISE EXCEPTION 'KEY_MISMATCH'; END IF;
END $$;
REVOKE EXECUTE ON FUNCTION public.grant_credits_src(uuid,int,text,text,text,text,timestamptz) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.grant_credits_src(uuid,int,text,text,text,text,timestamptz) TO service_role;

CREATE OR REPLACE FUNCTION public.credit_breakdown(_user uuid) RETURNS TABLE(source text, remaining integer, next_expiry timestamptz)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
  SELECT source, SUM(remaining_amount)::int, MIN(expires_at) FROM public.credit_allocations
  WHERE user_id = _user AND remaining_amount > 0 AND (expires_at IS NULL OR expires_at > now())
  GROUP BY source
$$;
REVOKE EXECUTE ON FUNCTION public.credit_breakdown(uuid) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.credit_breakdown(uuid) TO service_role;

INSERT INTO public.app_settings(key, value) VALUES
 ('pricing_rules', '{"video_unit_seconds":10,"video_multipliers":{"480":1,"720":1,"1080":2},"video_max_height":1080,"video_surcharge_enabled":false,"video_surcharge_mb":15,"image_tiers_mp":[2,8],"image_tier_credits":[1,2,3],"image_surcharge_enabled":false,"image_surcharge_mb":5,"max_aspect_ratio":4,"welcome_credits":10}')
ON CONFLICT (key) DO NOTHING;