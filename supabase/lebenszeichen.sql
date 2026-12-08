-- Lebenszeichen: hält das kostenlose Supabase-Projekt aktiv.
-- Die GitHub-Aufgabe „Supabase wach halten“ ruft täglich die Funktion lebenszeichen() auf.
-- Das ist ein echter Schreibzugriff auf die Datenbank (zählt als Aktivität),
-- betrifft aber nur diese eine Zeile – deine Spieldaten bleiben unberührt.
-- In Supabase unter „SQL Editor“ → „New query“ einfügen und auf „Run“ klicken.

create table if not exists public.lebenszeichen (
  id     int primary key default 1 check (id = 1),
  zeit   timestamptz not null default now(),
  anzahl bigint not null default 0
);

-- Kein direkter Zugriff (keine Policies) – nur über die Funktion unten
alter table public.lebenszeichen enable row level security;

create or replace function public.lebenszeichen()
returns timestamptz
language sql
security definer
set search_path = public
as $$
  insert into public.lebenszeichen (id, zeit, anzahl) values (1, now(), 1)
  on conflict (id) do update set zeit = now(), anzahl = public.lebenszeichen.anzahl + 1
  returning zeit;
$$;

revoke all on function public.lebenszeichen() from public;
grant execute on function public.lebenszeichen() to anon, authenticated;
