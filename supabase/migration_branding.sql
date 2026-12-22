-- ============================================================
-- Resha: site name and logo (safe migration)
-- Run once in Supabase: Dashboard -> SQL Editor -> New query -> Run
--
-- This script is safe on a live database:
-- - it only adds a new table, public.site_settings
-- - it does NOT touch products, banners or product_lines
-- - you can run it again without errors
--
-- After this, open /admin and use the "Site name & logo" card.
-- Type a new name (for example "Ecora"), upload a logo, then Save.
-- Every open storefront updates live.
-- ============================================================

-- 1) Settings table (one row: id = 'default') ------------------
create table if not exists public.site_settings (
  id text primary key,
  site_name text not null default 'Resha',
  logo_url text not null default '',   -- https URL, asset path or data:image/... from an upload
  updated_at timestamptz not null default now()
);

-- Keep updated_at current on every change.
create or replace function public.touch_site_settings()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists site_settings_touch on public.site_settings;
create trigger site_settings_touch
  before insert or update on public.site_settings
  for each row execute function public.touch_site_settings();

-- 2) Demo access rules: read + insert + update ----------------
-- Prototype only: anyone with the public anon key can write.
-- Add Supabase Auth before a real launch.
alter table public.site_settings enable row level security;

drop policy if exists "demo read site_settings"   on public.site_settings;
drop policy if exists "demo insert site_settings" on public.site_settings;
drop policy if exists "demo update site_settings" on public.site_settings;

create policy "demo read site_settings"
  on public.site_settings for select to anon, authenticated using (true);
create policy "demo insert site_settings"
  on public.site_settings for insert to anon, authenticated with check (true);
create policy "demo update site_settings"
  on public.site_settings for update to anon, authenticated using (true) with check (true);

grant usage on schema public to anon, authenticated;
grant select, insert, update on public.site_settings to anon, authenticated;

-- 3) Default row ---------------------------------------------
-- Keeps your current brand ("Resha") until you change it in /admin.
insert into public.site_settings (id, site_name, logo_url)
values ('default', 'Resha', '')
on conflict (id) do nothing;

-- 4) Realtime ------------------------------------------------
-- Realtime sends every INSERT or UPDATE to open apps.
do $$
begin
  begin
    alter publication supabase_realtime add table public.site_settings;
  exception when others then null;
  end;
end $$;

-- 5) Check ---------------------------------------------------
-- select * from public.site_settings;
