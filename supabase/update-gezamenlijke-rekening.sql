-- Aanvulling (december 2026): gezamenlijke rekening.
--  * nieuw soort post "inleg" (geld van je eigen rekening naar de gezamenlijke rekening)
--  * beginsaldo + startdatum van de gezamenlijke rekening
-- Plak dit in Supabase → SQL Editor → New query → Run. Je kunt het veilig vaker uitvoeren.

alter table public.transactions drop constraint if exists transactions_type_check;
alter table public.transactions add constraint transactions_type_check
  check (type in ('inkomst', 'uitgave', 'sparen', 'inleg'));

alter table public.recurring drop constraint if exists recurring_type_check;
alter table public.recurring add constraint recurring_type_check
  check (type in ('inkomst', 'uitgave', 'sparen', 'inleg'));

alter table public.households add column if not exists joint_start_balance numeric(12,2);
alter table public.households add column if not exists joint_start_date date;
