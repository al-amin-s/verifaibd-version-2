
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  display_name text,
  role text not null default 'citizen' check (role in ('citizen','journalist','researcher','organization','admin')),
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

create policy "users can read own profile" on public.profiles for select using (auth.uid() = id);
create policy "users can update own profile" on public.profiles for update using (auth.uid() = id);
create policy "users can insert own profile" on public.profiles for insert to authenticated with check (auth.uid() = id AND role <> 'admin');

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
SET search_path = pg_catalog, pg_temp
as $$
begin
  insert into public.profiles (id, email, display_name, role)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data->>'display_name', split_part(new.email, '@', 1)),
    CASE WHEN NEW.raw_user_meta_data->>'role' IN ('journalist','researcher','organization') THEN NEW.raw_user_meta_data->>'role' ELSE 'citizen' END
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();
