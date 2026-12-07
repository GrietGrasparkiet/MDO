-- MDO Dartstoernooi: database voor Supabase
-- Plak dit in Supabase > SQL Editor > New query en klik op Run.
-- VERVANG EERST het e-mailadres hieronder (3x) door het adres van je organisator-account.
-- Dit script mag je vaker uitvoeren: bestaande tabellen en gegevens blijven staan.

create table if not exists public.matches (
  n          int primary key check (n between 1 and 200),
  data       jsonb not null,
  updated_at timestamptz not null default now()
);

create table if not exists public.settings (
  id         text primary key check (id = 'main'),
  data       jsonb not null,
  updated_at timestamptz not null default now()
);

alter table public.matches  enable row level security;
alter table public.settings enable row level security;

-- Regels opnieuw aanmaken (eerst de oude weghalen)
drop policy if exists "iedereen leest wedstrijden"          on public.matches;
drop policy if exists "iedereen leest instellingen"         on public.settings;
drop policy if exists "ingelogd voegt wedstrijd toe"        on public.matches;
drop policy if exists "ingelogd wijzigt wedstrijd"          on public.matches;
drop policy if exists "organisator voegt instellingen toe"  on public.settings;
drop policy if exists "organisator wijzigt instellingen"    on public.settings;

-- Iedereen (ook zonder account) mag meekijken
create policy "iedereen leest wedstrijden"  on public.matches  for select to anon, authenticated using (true);
create policy "iedereen leest instellingen" on public.settings for select to anon, authenticated using (true);

-- Ingelogde accounts (scorer en organisator) mogen wedstrijden bijhouden
create policy "ingelogd voegt wedstrijd toe" on public.matches for insert to authenticated with check (true);
create policy "ingelogd wijzigt wedstrijd"   on public.matches for update to authenticated using (true) with check (true);

-- Alleen de organisator mag spelers en speelvorm wijzigen
create policy "organisator voegt instellingen toe" on public.settings for insert to authenticated
  with check ((auth.jwt() ->> 'email') = 'organisator@voorbeeld.nl');
create policy "organisator wijzigt instellingen" on public.settings for update to authenticated
  using ((auth.jwt() ->> 'email') = 'organisator@voorbeeld.nl')
  with check ((auth.jwt() ->> 'email') = 'organisator@voorbeeld.nl');

-- Rechten voor de Data API (nieuwere projecten zetten deze niet altijd automatisch)
grant usage on schema public to anon, authenticated;
grant select on public.matches, public.settings to anon, authenticated;
grant insert, update on public.matches, public.settings to authenticated;

-- Live updates naar alle schermen (alleen toevoegen als dat nog niet is gebeurd)
do $$
begin
  if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'matches') then
    alter publication supabase_realtime add table public.matches;
  end if;
  if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'settings') then
    alter publication supabase_realtime add table public.settings;
  end if;
end $$;
