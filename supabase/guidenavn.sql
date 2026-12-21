-- Fritt valgt navn på ølguiden
-- Kjør i Supabase: SQL Editor -> New query -> lim inn -> Run. Kan trygt kjøres flere ganger.
-- display_name er fortsatt personens navn (vises som «av <navn>»),
-- guide_name er tittelen på guiden som brukeren velger selv.

alter table public.profiles
  add column if not exists guide_name text;

-- Eksisterende guider får et standardnavn som kan endres på «Rediger guide».
-- Navn som slutter på s, x eller z får apostrof: «Marcus' ølguide», ellers «Snorres ølguide».
update public.profiles
set guide_name = case
    when display_name ~* '[sxz]$' then display_name || '''' || ' ølguide'
    else display_name || 's ølguide'
  end
where guide_name is null or btrim(guide_name) = '';

alter table public.profiles
  drop constraint if exists profiles_guide_name_length;
alter table public.profiles
  add constraint profiles_guide_name_length check (guide_name is null or char_length(guide_name) <= 60);
