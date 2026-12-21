-- =====================================================================
--  HUISHOUDBOEKJE – database voor Supabase  (versie 2)
--  Plak dit HELE bestand in Supabase > SQL Editor > New query > Run.
--  Gebruik een NIEUW (leeg) Supabase-project.
-- =====================================================================

-- ---------- 1. Huishouden en leden ------------------------------------

create table if not exists public.households (
  id           uuid primary key default gen_random_uuid(),
  name         text not null,
  invite_code  text not null unique default upper(substr(md5(random()::text), 1, 6)),
  split_mode   text not null default 'gelijk' check (split_mode in ('gelijk', 'inkomen')),
  joint_start_balance numeric(12,2),   -- beginsaldo gezamenlijke rekening
  joint_start_date    date,
  created_at   timestamptz not null default now()
);

create table if not exists public.household_members (
  household_id uuid not null references public.households (id) on delete cascade,
  user_id      uuid not null references auth.users (id) on delete cascade,
  display_name text not null,
  joined_at    timestamptz not null default now(),
  primary key (household_id, user_id)
);
create unique index if not exists household_members_one_per_user on public.household_members (user_id);

-- ---------- 2. Categorieën (in groepen) -------------------------------

create table if not exists public.categories (
  id             uuid primary key default gen_random_uuid(),
  household_id   uuid not null references public.households (id) on delete cascade,
  name           text not null,
  type           text not null check (type in ('inkomst', 'uitgave')),
  group_key      text not null default 'overig'
                 check (group_key in ('inkomen','wonen','vast','dagelijks','vervoer','vrijetijd','overig')),
  icon           text not null default '📦',
  is_fixed       boolean not null default false,
  monthly_budget numeric(12,2) check (monthly_budget is null or monthly_budget >= 0),
  created_at     timestamptz not null default now(),
  unique (household_id, name, type)
);

-- ---------- 3. Sparen & beleggen --------------------------------------

create table if not exists public.savings_accounts (
  id            uuid primary key default gen_random_uuid(),
  household_id  uuid not null references public.households (id) on delete cascade,
  name          text not null,
  kind          text not null default 'sparen' check (kind in ('sparen', 'beleggen', 'pensioen')),
  owner_user_id uuid references auth.users (id) on delete set null,   -- leeg = van ons samen
  goal_amount   numeric(12,2),
  goal_date     date,
  created_at    timestamptz not null default now()
);

-- Stand van een rekening op een datum (beginsaldo, of "stand bijwerken")
create table if not exists public.savings_snapshots (
  id           uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households (id) on delete cascade,
  account_id   uuid not null references public.savings_accounts (id) on delete cascade,
  date         date not null default current_date,
  value        numeric(14,2) not null,
  created_at   timestamptz not null default now()
);

-- ---------- 4. Losse transacties --------------------------------------

create table if not exists public.transactions (
  id           uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households (id) on delete cascade,
  user_id      uuid not null default auth.uid() references auth.users (id) on delete cascade,
  type         text not null check (type in ('inkomst', 'uitgave', 'sparen', 'inleg')),
  category_id  uuid references public.categories (id) on delete set null,
  account_id   uuid references public.savings_accounts (id) on delete set null,  -- bij 'sparen'
  amount       numeric(12,2) not null check (amount > 0),
  date         date not null default current_date,
  description  text,
  shared       boolean not null default false,
  recurring_id uuid,   -- ingevuld als dit een aangepaste vaste post is
  created_at   timestamptz not null default now()
);
create index if not exists transactions_household_date on public.transactions (household_id, date);

-- ---------- 5. Vaste posten (lopen automatisch door) ------------------

create table if not exists public.recurring (
  id            uuid primary key default gen_random_uuid(),
  household_id  uuid not null references public.households (id) on delete cascade,
  user_id       uuid not null default auth.uid() references auth.users (id) on delete cascade, -- wie betaalt/ontvangt
  type          text not null check (type in ('inkomst', 'uitgave', 'sparen', 'inleg')),
  category_id   uuid references public.categories (id) on delete set null,
  account_id    uuid references public.savings_accounts (id) on delete cascade,
  amount        numeric(12,2) not null check (amount > 0),
  description   text not null,
  every_months  int not null default 1 check (every_months in (1, 3, 6, 12)),
  day_of_month  int not null default 1 check (day_of_month between 1 and 31),
  start_month   date not null,          -- eerste maand (1e van de maand)
  end_month     date,                   -- laatste maand, leeg = loopt door
  shared        boolean not null default false,
  skip_months   text[] not null default '{}',  -- maanden die overgeslagen/aangepast zijn, bijv. {'2027-03'}
  created_at    timestamptz not null default now()
);

-- ---------- 6. Hypotheek ----------------------------------------------

create table if not exists public.mortgages (
  id               uuid primary key default gen_random_uuid(),
  household_id     uuid not null references public.households (id) on delete cascade,
  name             text not null,                -- bijv. "Leningdeel 1"
  lender           text,
  principal        numeric(14,2) not null check (principal > 0),  -- oorspronkelijk bedrag
  interest_rate    numeric(6,3) not null default 0,              -- in procenten per jaar
  kind             text not null default 'annuiteit' check (kind in ('annuiteit', 'lineair', 'aflossingsvrij')),
  start_date       date not null,
  term_months      int not null default 360,
  fixed_rate_until date,                          -- einde rentevaste periode
  house_value      numeric(14,2),                 -- WOZ- of geschatte waarde (alleen invullen bij 1 deel)
  category_id      uuid references public.categories (id) on delete set null,
  payer_user_id    uuid references auth.users (id) on delete set null,
  auto_book        boolean not null default true, -- termijn automatisch als uitgave tonen
  shared           boolean not null default true,
  created_at       timestamptz not null default now()
);

-- Het aflossingsschema: één regel per maand
create table if not exists public.mortgage_schedule (
  id           uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households (id) on delete cascade,
  mortgage_id  uuid not null references public.mortgages (id) on delete cascade,
  period       int not null,
  date         date not null,
  interest     numeric(12,2) not null default 0,
  principal    numeric(12,2) not null default 0,   -- aflossing
  balance      numeric(14,2) not null,             -- restschuld na deze termijn
  unique (mortgage_id, period)
);

-- ---------- 7. Hulpfunctie --------------------------------------------

create or replace function public.my_household_id()
returns uuid language sql stable security definer set search_path = public
as $$ select household_id from public.household_members where user_id = auth.uid() limit 1; $$;

-- ---------- 8. Beveiliging (Row Level Security) -----------------------

alter table public.households        enable row level security;
alter table public.household_members enable row level security;
alter table public.categories        enable row level security;
alter table public.savings_accounts  enable row level security;
alter table public.savings_snapshots enable row level security;
alter table public.transactions      enable row level security;
alter table public.recurring         enable row level security;
alter table public.mortgages         enable row level security;
alter table public.mortgage_schedule enable row level security;

drop policy if exists "hh lezen" on public.households;
drop policy if exists "hh wijzigen" on public.households;
create policy "hh lezen"    on public.households for select using (id = public.my_household_id());
create policy "hh wijzigen" on public.households for update using (id = public.my_household_id());

drop policy if exists "leden lezen" on public.household_members;
drop policy if exists "eigen naam wijzigen" on public.household_members;
create policy "leden lezen"         on public.household_members for select using (household_id = public.my_household_id());
create policy "eigen naam wijzigen" on public.household_members for update using (user_id = auth.uid());

-- Gedeelde instellingen: allebei mogen beheren
do $$
declare t text;
begin
  foreach t in array array['categories','savings_accounts','savings_snapshots','recurring','mortgages','mortgage_schedule'] loop
    execute format('drop policy if exists "samen beheren" on public.%I', t);
    execute format('create policy "samen beheren" on public.%I for all
                    using (household_id = public.my_household_id())
                    with check (household_id = public.my_household_id())', t);
  end loop;
end $$;

-- Losse transacties: alles zien, alleen je EIGEN regels wijzigen
drop policy if exists "tx lezen" on public.transactions;
drop policy if exists "tx toevoegen" on public.transactions;
drop policy if exists "tx wijzigen" on public.transactions;
drop policy if exists "tx verwijderen" on public.transactions;
create policy "tx lezen"       on public.transactions for select using (household_id = public.my_household_id());
create policy "tx toevoegen"   on public.transactions for insert with check (household_id = public.my_household_id() and user_id = auth.uid());
create policy "tx wijzigen"    on public.transactions for update using (user_id = auth.uid())
                                 with check (household_id = public.my_household_id() and user_id = auth.uid());
create policy "tx verwijderen" on public.transactions for delete using (user_id = auth.uid());

-- ---------- 9. Huishouden aanmaken / meedoen --------------------------

create or replace function public.create_household(p_name text, p_display_name text)
returns uuid language plpgsql security definer set search_path = public
as $$
declare hid uuid;
begin
  if auth.uid() is null then raise exception 'Niet ingelogd'; end if;
  if exists (select 1 from household_members where user_id = auth.uid()) then
    raise exception 'Je hoort al bij een huishouden';
  end if;

  insert into households (name) values (coalesce(nullif(trim(p_name), ''), 'Ons huishouden')) returning id into hid;
  insert into household_members (household_id, user_id, display_name)
  values (hid, auth.uid(), coalesce(nullif(trim(p_display_name), ''), 'Ik'));

  insert into categories (household_id, name, type, group_key, icon, is_fixed) values
    (hid, 'Salaris',                   'inkomst', 'inkomen',   '💼', true),
    (hid, 'Toeslagen & uitkeringen',   'inkomst', 'inkomen',   '🏛️', true),
    (hid, 'Overig inkomen',            'inkomst', 'inkomen',   '➕', false),
    (hid, 'Hypotheek / huur',          'uitgave', 'wonen',     '🏠', true),
    (hid, 'Energie & water',           'uitgave', 'wonen',     '⚡', true),
    (hid, 'Gemeentelijke belastingen', 'uitgave', 'wonen',     '🏛️', true),
    (hid, 'Onderhoud & inrichting',    'uitgave', 'wonen',     '🛠️', false),
    (hid, 'Verzekeringen',             'uitgave', 'vast',      '🛡️', true),
    (hid, 'Telefoon & internet',       'uitgave', 'vast',      '📱', true),
    (hid, 'Abonnementen & streaming',  'uitgave', 'vast',      '📺', true),
    (hid, 'Boodschappen',              'uitgave', 'dagelijks', '🛒', false),
    (hid, 'Drogist & huishouden',      'uitgave', 'dagelijks', '🧴', false),
    (hid, 'Zorg & gezondheid',         'uitgave', 'dagelijks', '💊', false),
    (hid, 'Kleding',                   'uitgave', 'dagelijks', '👕', false),
    (hid, 'Auto & brandstof',          'uitgave', 'vervoer',   '🚗', false),
    (hid, 'OV & fiets',                'uitgave', 'vervoer',   '🚲', false),
    (hid, 'Uit eten & horeca',         'uitgave', 'vrijetijd', '🍽️', false),
    (hid, 'Uitjes & hobby''s',         'uitgave', 'vrijetijd', '🎉', false),
    (hid, 'Vakantie',                  'uitgave', 'vrijetijd', '✈️', false),
    (hid, 'Cadeaus',                   'uitgave', 'vrijetijd', '🎁', false),
    (hid, 'Overige uitgaven',          'uitgave', 'overig',    '📦', false);
  return hid;
end; $$;

create or replace function public.join_household(p_code text, p_display_name text)
returns uuid language plpgsql security definer set search_path = public
as $$
declare hid uuid;
begin
  if auth.uid() is null then raise exception 'Niet ingelogd'; end if;
  if exists (select 1 from household_members where user_id = auth.uid()) then
    raise exception 'Je hoort al bij een huishouden';
  end if;
  select id into hid from households where invite_code = replace(replace(upper(trim(p_code)), ' ', ''), 'O', '0');
  if hid is null then raise exception 'Deze uitnodigingscode bestaat niet'; end if;
  insert into household_members (household_id, user_id, display_name)
  values (hid, auth.uid(), coalesce(nullif(trim(p_display_name), ''), 'Partner'));
  return hid;
end; $$;

-- ---------- 10. Rechten -----------------------------------------------

grant usage on schema public to authenticated;
grant select, update on public.households, public.household_members to authenticated;
grant select, insert, update, delete on
  public.categories, public.savings_accounts, public.savings_snapshots, public.transactions,
  public.recurring, public.mortgages, public.mortgage_schedule to authenticated;
grant execute on function public.my_household_id()            to authenticated;
grant execute on function public.create_household(text, text) to authenticated;
grant execute on function public.join_household(text, text)   to authenticated;

-- ---------- 11. Overstappen naar je partner ----------------------------

-- Overstappen naar het huishouden van je partner.
-- Alleen toegestaan als jij de enige in je huidige huishouden bent;
-- dat lege huishouden (met wat je erin had gezet) wordt dan opgeruimd.
create or replace function public.switch_household(p_code text, p_display_name text)
returns uuid language plpgsql security definer set search_path = public
as $$
declare old_hid uuid; new_hid uuid;
begin
  if auth.uid() is null then raise exception 'Niet ingelogd'; end if;
  select id into new_hid from households
   where invite_code = replace(replace(upper(trim(p_code)), ' ', ''), 'O', '0');
  if new_hid is null then raise exception 'Deze uitnodigingscode bestaat niet'; end if;
  select household_id into old_hid from household_members where user_id = auth.uid();
  if old_hid = new_hid then raise exception 'Je zit al in dit huishouden'; end if;
  if old_hid is not null then
    if exists (select 1 from household_members where household_id = old_hid and user_id <> auth.uid()) then
      raise exception 'Je huidige huishouden heeft al een partner. Overstappen kan dan niet.';
    end if;
    delete from households where id = old_hid;
  end if;
  insert into household_members (household_id, user_id, display_name)
  values (new_hid, auth.uid(), coalesce(nullif(trim(p_display_name), ''), 'Partner'));
  return new_hid;
end; $$;
grant execute on function public.switch_household(text, text) to authenticated;

-- Klaar! 🎉
