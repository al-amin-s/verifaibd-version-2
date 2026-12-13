CREATE TABLE public.community_posts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  username_anon text NOT NULL,
  body text NOT NULL CHECK (char_length(body) BETWEEN 1 AND 500),
  tags text[] NOT NULL DEFAULT '{}',
  support_count int NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now()
);

GRANT SELECT, INSERT ON public.community_posts TO anon, authenticated;
GRANT UPDATE (support_count) ON public.community_posts TO anon, authenticated;
GRANT ALL ON public.community_posts TO service_role;

ALTER TABLE public.community_posts ENABLE ROW LEVEL SECURITY;

CREATE POLICY "anyone can read posts"
  ON public.community_posts FOR SELECT
  USING (true);

CREATE POLICY "anyone can create posts"
  ON public.community_posts FOR INSERT
  WITH CHECK (
    char_length(body) BETWEEN 1 AND 500
    AND (array_length(tags, 1) IS NULL OR array_length(tags, 1) <= 8)
  );

CREATE POLICY "anyone can increment support"
  ON public.community_posts FOR UPDATE
  USING (true)
  WITH CHECK (true);
