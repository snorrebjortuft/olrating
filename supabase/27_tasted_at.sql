-- Issue #27: Tidspunkt for smak
-- Legger til en kolonne for når ølen ble smakt. Kjør i Supabase: SQL Editor.
alter table public.beers
  add column if not exists tasted_at timestamptz;

-- Valgfritt: gi eksisterende øl samme tidspunkt som da de ble lagt til
update public.beers
  set tasted_at = created_at
  where tasted_at is null;
