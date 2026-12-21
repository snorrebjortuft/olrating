-- «Om meg»-tekst for hver ølguide
-- Kjør i Supabase: SQL Editor -> New query -> lim inn -> Run. Kan trygt kjøres flere ganger.
-- Reglene fra issue-8-flere-brukere.sql gjelder fortsatt: alle kan lese profiler,
-- og bare eieren kan endre sin egen.

alter table public.profiles
  add column if not exists bio text;

alter table public.profiles
  drop constraint if exists profiles_bio_length;
alter table public.profiles
  add constraint profiles_bio_length check (bio is null or char_length(bio) <= 1000);
