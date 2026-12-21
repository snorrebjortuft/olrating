-- Festede guider (📌)
-- Kjør dette i Supabase: SQL Editor -> New query -> lim inn -> Run.
-- Skriptet kan trygt kjøres flere ganger. Krever tabellen "profiles" fra issue-8-flere-brukere.sql.

-- Én rad per guide en bruker har festet. Slettes brukeren eller guiden, slettes festet også.
create table if not exists public.pins (
  user_id    uuid not null default auth.uid() references auth.users (id) on delete cascade,
  guide_id   uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, guide_id)
);

-- Row Level Security: hver bruker ser og endrer bare sine egne fester
alter table public.pins enable row level security;

drop policy if exists "Brukere kan se egne fester" on public.pins;
create policy "Brukere kan se egne fester"
  on public.pins for select
  to authenticated
  using (auth.uid() = user_id);

drop policy if exists "Brukere kan feste guider" on public.pins;
create policy "Brukere kan feste guider"
  on public.pins for insert
  to authenticated
  with check (auth.uid() = user_id);

-- Trengs for upsert (insert ... on conflict do update)
drop policy if exists "Brukere kan endre egne fester" on public.pins;
create policy "Brukere kan endre egne fester"
  on public.pins for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Brukere kan løsne egne fester" on public.pins;
create policy "Brukere kan løsne egne fester"
  on public.pins for delete
  to authenticated
  using (auth.uid() = user_id);
