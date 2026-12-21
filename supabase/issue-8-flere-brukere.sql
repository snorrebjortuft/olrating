-- Issue #8: Flere brukere som har hver sin ølguide
--
-- Kjør dette i Supabase: SQL Editor -> New query -> lim inn -> Run.
-- Skriptet kan trygt kjøres flere ganger.

-- 1. Profiler: én rad per bruker med navnet som vises på forsiden
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

drop policy if exists "Alle kan se profiler" on public.profiles;
create policy "Alle kan se profiler"
  on public.profiles for select
  using (true);

drop policy if exists "Brukere kan opprette egen profil" on public.profiles;
create policy "Brukere kan opprette egen profil"
  on public.profiles for insert
  to authenticated
  with check (auth.uid() = id);

drop policy if exists "Brukere kan endre egen profil" on public.profiles;
create policy "Brukere kan endre egen profil"
  on public.profiles for update
  to authenticated
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- 2. Hvert øl tilhører en bruker
alter table public.beers
  add column if not exists user_id uuid references auth.users (id) on delete cascade default auth.uid();

create index if not exists beers_user_id_idx on public.beers (user_id);

-- 3. Eksisterende øl gis til den første brukeren som ble opprettet (den opprinnelige admin-brukeren).
--    Bytt ut underspørringen med en bestemt bruker-id hvis det er feil person.
update public.beers
set user_id = (select id from auth.users order by created_at limit 1)
where user_id is null;

-- Opprett profil for alle brukere som allerede finnes (navnet kan endres i admin etterpå)
insert into public.profiles (id, display_name)
select id, split_part(email, '@', 1) from auth.users
on conflict (id) do nothing;

-- 4. Tilgangsregler (RLS) for øl: alle kan lese, men bare eieren kan endre
alter table public.beers enable row level security;

-- Fjern gamle regler som lot alle innloggede endre alle øl.
-- Sjekk under Authentication -> Policies om det finnes andre gamle regler på "beers" som bør slettes.
drop policy if exists "Alle kan se øl" on public.beers;
drop policy if exists "Brukere kan legge til egne øl" on public.beers;
drop policy if exists "Brukere kan endre egne øl" on public.beers;
drop policy if exists "Brukere kan slette egne øl" on public.beers;

create policy "Alle kan se øl"
  on public.beers for select
  using (true);

create policy "Brukere kan legge til egne øl"
  on public.beers for insert
  to authenticated
  with check (auth.uid() = user_id);

create policy "Brukere kan endre egne øl"
  on public.beers for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "Brukere kan slette egne øl"
  on public.beers for delete
  to authenticated
  using (auth.uid() = user_id);

-- 5. Bilder: hver bruker laster opp i sin egen mappe i bøtta "beer-images" (<bruker-id>/fil.jpg)
drop policy if exists "Brukere kan laste opp egne bilder" on storage.objects;
create policy "Brukere kan laste opp egne bilder"
  on storage.objects for insert
  to authenticated
  with check (bucket_id = 'beer-images' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "Brukere kan slette egne bilder" on storage.objects;
create policy "Brukere kan slette egne bilder"
  on storage.objects for delete
  to authenticated
  using (bucket_id = 'beer-images' and (storage.foldername(name))[1] = auth.uid()::text);
