-- Publikumsrating (issue #28)
-- Kjør denne filen én gang i Supabase: Dashboard -> SQL Editor -> lim inn -> Run.

-- Tabell for ratinger og kommentarer fra besøkende.
-- Hver rad hører til ett øl i "beers"-tabellen. Slettes ølet, slettes ratingene også.
create table if not exists public.ratings (
  id         bigint generated always as identity primary key,
  beer_id    bigint not null references public.beers(id) on delete cascade,
  name       text   not null check (char_length(trim(name)) between 1 and 40),
  score      smallint not null check (score between 1 and 10),
  comment    text   check (comment is null or char_length(comment) <= 500),
  created_at timestamptz not null default now()
);

create index if not exists ratings_beer_id_idx on public.ratings (beer_id);

-- Row Level Security: styrer hvem som får lese, skrive og slette.
alter table public.ratings enable row level security;

-- Alle (også besøkende uten innlogging) kan lese ratingene.
drop policy if exists "Alle kan lese ratinger" on public.ratings;
create policy "Alle kan lese ratinger"
  on public.ratings for select
  to anon, authenticated
  using (true);

-- Alle kan legge inn en rating. Begrensningene over (score 1-10, lengde på navn
-- og kommentar) sjekkes av databasen.
drop policy if exists "Alle kan legge inn rating" on public.ratings;
create policy "Alle kan legge inn rating"
  on public.ratings for insert
  to anon, authenticated
  with check (true);

-- Bare eieren av ølet kan slette ratinger på det (for å fjerne spam eller upassende
-- kommentarer). Krever kolonnen beers.user_id fra supabase/issue-8-flere-brukere.sql.
drop policy if exists "Admin kan slette ratinger" on public.ratings;
drop policy if exists "Eier av ølet kan slette ratinger" on public.ratings;
create policy "Eier av ølet kan slette ratinger"
  on public.ratings for delete
  to authenticated
  using (exists (
    select 1 from public.beers b
    where b.id = ratings.beer_id and b.user_id = auth.uid()
  ));
