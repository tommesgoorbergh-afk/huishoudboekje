-- Aanvulling (december 2026): overstappen naar je partner + soepelere code.
-- Plak dit in Supabase → SQL Editor → New query → Run. Je kunt het veilig vaker uitvoeren.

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
