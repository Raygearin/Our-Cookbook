-- Our-Cookbook: gemeinsame Datenbank fuer zwei (oder mehr) Personen
-- Im Supabase SQL Editor ausfuehren.
create extension if not exists pgcrypto;

create table if not exists public.households (
  id uuid primary key default gen_random_uuid(),
  name text not null default 'Unser Zuhause',
  invite_code text not null unique default upper(substr(encode(gen_random_bytes(6),'hex'),1,10)),
  created_by uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.household_members (
  household_id uuid not null references public.households(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  display_name text,
  joined_at timestamptz not null default now(),
  primary key (household_id,user_id)
);

create table if not exists public.recipes (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  title text not null,
  category text not null default 'Hauptgericht',
  prep_minutes integer not null default 30,
  ingredients jsonb not null default '[]'::jsonb,
  instructions text not null default '',
  image_url text,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.pantry_items (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  name text not null,
  quantity text,
  checked boolean not null default true,
  updated_by uuid references auth.users(id) on delete set null,
  updated_at timestamptz not null default now(),
  unique(household_id,name)
);

create table if not exists public.shopping_items (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  name text not null,
  checked boolean not null default false,
  added_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);

create table if not exists public.recipe_favorites (
  recipe_id uuid not null references public.recipes(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key(recipe_id,user_id)
);

create or replace function public.is_household_member(target_household uuid)
returns boolean language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1 from public.household_members
    where household_id = target_household and user_id = auth.uid()
  );
$$;

alter table public.households enable row level security;
alter table public.household_members enable row level security;
alter table public.recipes enable row level security;
alter table public.pantry_items enable row level security;
alter table public.shopping_items enable row level security;
alter table public.recipe_favorites enable row level security;

create policy "Members can view their households" on public.households
for select using (public.is_household_member(id) or created_by = auth.uid());
create policy "Signed in users can create households" on public.households
for insert to authenticated with check (created_by = auth.uid());
create policy "Members can view household members" on public.household_members
for select using (public.is_household_member(household_id) or user_id = auth.uid());
create policy "Users can join a household as themselves" on public.household_members
for insert to authenticated with check (user_id = auth.uid());
create policy "Members can manage recipes" on public.recipes
for all using (public.is_household_member(household_id))
with check (public.is_household_member(household_id));
create policy "Members can manage pantry" on public.pantry_items
for all using (public.is_household_member(household_id))
with check (public.is_household_member(household_id));
create policy "Members can manage shopping list" on public.shopping_items
for all using (public.is_household_member(household_id))
with check (public.is_household_member(household_id));
create policy "Users can manage own favorites" on public.recipe_favorites
for all using (user_id = auth.uid() and exists (
  select 1 from public.recipes r where r.id = recipe_id and public.is_household_member(r.household_id)
))
with check (user_id = auth.uid() and exists (
  select 1 from public.recipes r where r.id = recipe_id and public.is_household_member(r.household_id)
));

-- Zum Beitritt: Nach sicherer Einladung den Haushaltscode serverseitig validieren
-- und den eingeloggten Nutzer in household_members eintragen.
-- Niemals den service_role-Schluessel im Browser hinterlegen.
