-- ============================================================
-- Resha: admin CRUD update (safe migration)
-- Run once in Supabase: Dashboard -> SQL Editor -> New query -> Run
--
-- This script is safe on a live database:
-- - it does NOT drop tables
-- - it does NOT wipe your current rows
-- - you can run it again without errors
-- ============================================================

-- 1) New description column on products -----------------------
alter table public.products add column if not exists description text;

-- Safe defaults so the admin panel can insert a product with
-- fewer fields. Existing rows are not changed by these lines.
alter table public.products alter column description set default '';
alter table public.products alter column vendor_name set default 'Resha';
alter table public.products alter column size set default '';
alter table public.products alter column best_for set default '';
alter table public.products alter column image_url set default '';
alter table public.products alter column in_stock set default true;
alter table public.banners alter column subtitle set default '';
alter table public.banners alter column image_url set default '';
alter table public.banners alter column is_active set default true;
alter table public.product_lines alter column sort_order set default 0;
alter table public.product_lines alter column is_active set default true;

-- Fill a short description for the original demo rows only.
-- Any row that already has a description keeps its text.
update public.products as p
set description = v.description
from (values
  ('BB-CUP-01', 'Reusable bamboo cup with a smooth finish for everyday coffee.'),
  ('BB-TMB-S',  'Small bamboo tumbler, sized for your daily commute.'),
  ('BB-TMB-L',  'Large bamboo tumbler for the office and for travel.'),
  ('BB-CUT-01', 'Bamboo spoon, fork and knife set for home or on the go.'),
  ('BB-TRY-01', 'Wide bamboo serving tray for tea, snacks and guests.'),
  ('BB-BOX-S',  'Small bamboo gift box for thoughtful presents.'),
  ('BB-BOX-L',  'Large bamboo gift box for hampers and corporate gifts.'),
  ('SB-CUT-01', 'Strong bagasse cutlery set for parties and takeaway.'),
  ('SB-PLT-S',  'Small bagasse plate for snacks and dessert.'),
  ('SB-SRV-01', 'Sturdy bagasse serving plate for meals and events.'),
  ('SB-TRY-01', 'Bagasse serving tray for catering and gatherings.'),
  ('SB-TRY-02', 'Bagasse tray with compartments for meal service.'),
  ('TX-PCH-01', 'Zip pouch stitched from leftover fabric for accessories.'),
  ('TX-PCH-02', 'Small fabric pouch for coins and cards.'),
  ('TX-PCH-03', 'Soft fabric pouch for makeup and toiletries.'),
  ('TX-HND-01', 'Classic handbag made from leftover textile offcuts.'),
  ('TX-HND-02', 'Roomy tote handbag for work and shopping.'),
  ('TX-HND-03', 'Compact sling handbag for casual outings.')
) as v(sku, description)
where p.sku = v.sku
  and (p.description is null or btrim(p.description) = '');

-- 2) Demo access rules: read + insert + update + delete -------
-- Prototype only: anyone with the public anon key can write.
-- Add Supabase Auth before a real launch.
alter table public.product_lines enable row level security;
alter table public.products enable row level security;
alter table public.banners enable row level security;

drop policy if exists "demo read product_lines"   on public.product_lines;
drop policy if exists "demo insert product_lines" on public.product_lines;
drop policy if exists "demo update product_lines" on public.product_lines;
drop policy if exists "demo delete product_lines" on public.product_lines;

create policy "demo read product_lines"
  on public.product_lines for select to anon, authenticated using (true);
create policy "demo insert product_lines"
  on public.product_lines for insert to anon, authenticated with check (true);
create policy "demo update product_lines"
  on public.product_lines for update to anon, authenticated using (true) with check (true);
create policy "demo delete product_lines"
  on public.product_lines for delete to anon, authenticated using (true);

drop policy if exists "demo read products"   on public.products;
drop policy if exists "demo insert products" on public.products;
drop policy if exists "demo update products" on public.products;
drop policy if exists "demo delete products" on public.products;

create policy "demo read products"
  on public.products for select to anon, authenticated using (true);
create policy "demo insert products"
  on public.products for insert to anon, authenticated with check (true);
create policy "demo update products"
  on public.products for update to anon, authenticated using (true) with check (true);
create policy "demo delete products"
  on public.products for delete to anon, authenticated using (true);

drop policy if exists "demo read banners"   on public.banners;
drop policy if exists "demo insert banners" on public.banners;
drop policy if exists "demo update banners" on public.banners;
drop policy if exists "demo delete banners" on public.banners;

create policy "demo read banners"
  on public.banners for select to anon, authenticated using (true);
create policy "demo insert banners"
  on public.banners for insert to anon, authenticated with check (true);
create policy "demo update banners"
  on public.banners for update to anon, authenticated using (true) with check (true);
create policy "demo delete banners"
  on public.banners for delete to anon, authenticated using (true);

grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on public.product_lines to anon, authenticated;
grant select, insert, update, delete on public.products to anon, authenticated;
grant select, insert, update, delete on public.banners to anon, authenticated;

-- 3) Realtime ---------------------------------------------------
-- Realtime sends every INSERT, UPDATE and DELETE to open apps.
do $$
begin
  begin
    alter publication supabase_realtime add table public.product_lines;
  exception when others then null;
  end;
  begin
    alter publication supabase_realtime add table public.products;
  exception when others then null;
  end;
  begin
    alter publication supabase_realtime add table public.banners;
  exception when others then null;
  end;
end $$;

-- 4) Check ------------------------------------------------------
-- select column_name from information_schema.columns
--   where table_name = 'products' and column_name = 'description';
-- select count(*) from public.product_lines;  -- your categories
-- select count(*) from public.products;       -- your products
-- select count(*) from public.banners;        -- your banners
