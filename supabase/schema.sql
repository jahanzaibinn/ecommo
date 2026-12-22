-- ============================================================
-- Resha prototype: schema, demo access rules, realtime, seed data
-- Run once in Supabase: Dashboard -> SQL Editor -> New query -> Run
--
-- WARNING: This file drops and recreates the tables, so it
-- RESETS the demo data. To keep your current rows, run
-- supabase/migration_admin_crud.sql and supabase/migration_branding.sql
-- instead.
-- ============================================================

-- 1) Tables ---------------------------------------------------

drop table if exists public.products;
drop table if exists public.banners;
drop table if exists public.product_lines;
drop table if exists public.site_settings;

create table public.product_lines (
  id text primary key,
  name text not null,
  slug text not null unique,
  sort_order integer not null default 0,
  is_active boolean not null default true
);

create table public.products (
  id text primary key,
  sku text not null unique,
  line_id text not null references public.product_lines(id) on delete cascade,
  vendor_name text not null default 'Resha',
  title text not null,
  size text not null default '',
  description text not null default '',   -- clean text shown on product cards
  best_for text not null default '',      -- optional detail on the detail page
  price numeric(10, 2),                   -- null shows "Price TBD"
  image_url text not null default '',     -- https URL or bundled asset path
  in_stock boolean not null default true
);

create table public.banners (
  id text primary key,
  title text not null,
  subtitle text not null default '',
  image_url text not null default '',
  target_line_id text references public.product_lines(id) on delete set null,
  is_active boolean not null default true
);

-- One row (id = 'default'): brand name and logo for the storefront.
create table public.site_settings (
  id text primary key,
  site_name text not null default 'Resha',
  slogan text not null default 'Made from what''s left behind',
  logo_url text not null default '',   -- https URL, asset path or data:image/... from an upload
  updated_at timestamptz not null default now()
);

-- 2) Demo access rules (prototype only) ----------------------
-- The storefront reads with the public anon key. The /admin demo
-- panel also writes with the anon key. Anyone with the anon key
-- can add, update or delete rows while these rules are active.
-- For a real shop, add Supabase Auth and allow writes only for
-- signed-in admins.
alter table public.product_lines enable row level security;
alter table public.products enable row level security;
alter table public.banners enable row level security;
alter table public.site_settings enable row level security;

create policy "demo read product_lines"
  on public.product_lines for select to anon, authenticated using (true);
create policy "demo insert product_lines"
  on public.product_lines for insert to anon, authenticated with check (true);
create policy "demo update product_lines"
  on public.product_lines for update to anon, authenticated using (true) with check (true);
create policy "demo delete product_lines"
  on public.product_lines for delete to anon, authenticated using (true);

create policy "demo read products"
  on public.products for select to anon, authenticated using (true);
create policy "demo insert products"
  on public.products for insert to anon, authenticated with check (true);
create policy "demo update products"
  on public.products for update to anon, authenticated using (true) with check (true);
create policy "demo delete products"
  on public.products for delete to anon, authenticated using (true);

create policy "demo read banners"
  on public.banners for select to anon, authenticated using (true);
create policy "demo insert banners"
  on public.banners for insert to anon, authenticated with check (true);
create policy "demo update banners"
  on public.banners for update to anon, authenticated using (true) with check (true);
create policy "demo delete banners"
  on public.banners for delete to anon, authenticated using (true);

create policy "demo read site_settings"
  on public.site_settings for select to anon, authenticated using (true);
create policy "demo insert site_settings"
  on public.site_settings for insert to anon, authenticated with check (true);
create policy "demo update site_settings"
  on public.site_settings for update to anon, authenticated using (true) with check (true);

grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on public.product_lines to anon, authenticated;
grant select, insert, update, delete on public.products to anon, authenticated;
grant select, insert, update, delete on public.banners to anon, authenticated;
grant select, insert, update on public.site_settings to anon, authenticated;

-- 3) Realtime -------------------------------------------------
-- Realtime sends every INSERT, UPDATE and DELETE to open apps.
-- `.stream(primaryKey: ['id'])` in the app listens on these tables.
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
  begin
    alter publication supabase_realtime add table public.site_settings;
  exception when others then null;
  end;
end $$;

-- 4) Seed: product lines (3) ---------------------------------
insert into public.product_lines (id, name, slug, sort_order, is_active) values
  ('line-bamboo',  'Bamboo',             'bamboo',             1, true),
  ('line-bagasse', 'Sugarcane Bagasse',  'sugarcane-bagasse',  2, true),
  ('line-textile', 'Textile Leftovers',  'textile-leftovers',  3, true)
on conflict (id) do update set
  name = excluded.name,
  slug = excluded.slug,
  sort_order = excluded.sort_order,
  is_active = excluded.is_active;

-- 5) Seed: banners (3) ---------------------------------------
insert into public.banners (id, title, subtitle, image_url, target_line_id, is_active) values
  ('banner-bamboo',  'Made from what''s left behind',          'Bamboo essentials for home, cafés and travel.',        'assets/images/banners/banner-bamboo.jpg',  'line-bamboo',  true),
  ('banner-bagasse', 'Bagasse tableware for every gathering',  'Plates, trays and cutlery made from sugarcane fibre.', 'assets/images/banners/banner-bagasse.jpg', 'line-bagasse', true),
  ('banner-textile', 'New life for leftover textiles',         'Pouches and handbags stitched from fabric offcuts.',   'assets/images/banners/banner-textile.jpg', 'line-textile', true)
on conflict (id) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  image_url = excluded.image_url,
  target_line_id = excluded.target_line_id,
  is_active = excluded.is_active;

-- 6) Seed: products (18) -------------------------------------
-- Prices are sample values in PKR (Rs.). Edit them in /admin or here.
insert into public.products (id, sku, line_id, vendor_name, title, size, description, best_for, price, image_url, in_stock) values
  -- Bamboo (7)
  ('bb-cup-01', 'BB-CUP-01', 'line-bamboo', 'Resha', 'Coffee Cup',                       '350 ml',     'Reusable bamboo cup with a smooth finish for everyday coffee.', 'Home, cafés',               950,  'assets/images/products/bb-cup-01.jpg',  true),
  ('bb-tmb-s',  'BB-TMB-S',  'line-bamboo', 'Resha', 'Coffee Tumbler, Small',            '350 ml',     'Small bamboo tumbler, sized for your daily commute.',           'Commuting',                 1450,  '',                                     true),
  ('bb-tmb-l',  'BB-TMB-L',  'line-bamboo', 'Resha', 'Coffee Tumbler, Large',            '500 ml',     'Large bamboo tumbler for the office and for travel.',           'Office, travel',            1850,  'assets/images/products/bb-tmb-l.jpg',   true),
  ('bb-cut-01', 'BB-CUT-01', 'line-bamboo', 'Resha', 'Cutlery Set (Spoon, Fork, Knife)', '7–8 in',     'Bamboo spoon, fork and knife set for home or on the go.',       'Home, travel',               650,  'assets/images/products/bb-cut-01.jpg',  true),
  ('bb-try-01', 'BB-TRY-01', 'line-bamboo', 'Resha', 'Serving Tray',                     '14×10 in',   'Wide bamboo serving tray for tea, snacks and guests.',          'Serving guests',            2350,  'assets/images/products/bb-try-01.jpg',  true),
  ('bb-box-s',  'BB-BOX-S',  'line-bamboo', 'Resha', 'Gift Box, Small',                  '6×6×3 in',   'Small bamboo gift box for thoughtful presents.',                'Small gifts',               1150,  '',                                     true),
  ('bb-box-l',  'BB-BOX-L',  'line-bamboo', 'Resha', 'Gift Box, Large',                  '12×9×4 in',  'Large bamboo gift box for hampers and corporate gifts.',        'Hampers, corporate gifts',  2650,  'assets/images/products/bb-box-l.jpg',   true),

  -- Sugarcane Bagasse (5)
  ('sb-cut-01', 'SB-CUT-01', 'line-bagasse', 'Resha', 'Cutlery Set (Spoon, Fork, Knife)', '6–7 in',   'Strong bagasse cutlery set for parties and takeaway.',          'Parties, takeaway',          150,  '', true),
  ('sb-plt-s',  'SB-PLT-S',  'line-bagasse', 'Resha', 'Small Plate',                      '6 in',     'Small bagasse plate for snacks and dessert.',                   'Snacks, dessert',            120,  '', true),
  ('sb-srv-01', 'SB-SRV-01', 'line-bagasse', 'Resha', 'Serving Plate',                    '10 in',    'Sturdy bagasse serving plate for meals and events.',            'Meals, events',              280,  '', true),
  ('sb-try-01', 'SB-TRY-01', 'line-bagasse', 'Resha', 'Serving Tray',                     '12×9 in',  'Bagasse serving tray for catering and gatherings.',             'Catering',                   420,  '', true),
  ('sb-try-02', 'SB-TRY-02', 'line-bagasse', 'Resha', 'Compartment Tray',                 '10×8 in',  'Bagasse tray with compartments for meal service.',              'Meal service',               380,  '', true),

  -- Textile Leftovers (6)
  ('tx-pch-01', 'TX-PCH-01', 'line-textile', 'Resha', 'Zip Pouch',          '9×6 in',     'Zip pouch stitched from leftover fabric for accessories.', 'Accessories',      890,  '', true),
  ('tx-pch-02', 'TX-PCH-02', 'line-textile', 'Resha', 'Coin & Card Pouch',  '5×4 in',     'Small fabric pouch for coins and cards.',                  'Everyday carry',   550,  '', true),
  ('tx-pch-03', 'TX-PCH-03', 'line-textile', 'Resha', 'Cosmetic Pouch',     '8×5×3 in',   'Soft fabric pouch for makeup and toiletries.',             'Makeup, toiletries', 990, '', true),
  ('tx-hnd-01', 'TX-HND-01', 'line-textile', 'Resha', 'Classic Handbag',    '12×9×4 in',  'Classic handbag made from leftover textile offcuts.',      'Daily use',        2450, '', true),
  ('tx-hnd-02', 'TX-HND-02', 'line-textile', 'Resha', 'Tote Handbag',       '14×13×4 in', 'Roomy tote handbag for work and shopping.',                'Work, shopping',   2850, '', true),
  ('tx-hnd-03', 'TX-HND-03', 'line-textile', 'Resha', 'Sling Handbag',      '10×8×3 in',  'Compact sling handbag for casual outings.',                'Casual outings',   2150, '', true)
on conflict (id) do update set
  sku = excluded.sku,
  line_id = excluded.line_id,
  vendor_name = excluded.vendor_name,
  title = excluded.title,
  size = excluded.size,
  description = excluded.description,
  best_for = excluded.best_for,
  price = excluded.price,
  image_url = excluded.image_url,
  in_stock = excluded.in_stock;

-- 7) Seed: site settings (site name + logo) -----------------
insert into public.site_settings (id, site_name, slogan, logo_url) values
  ('default', 'Resha', 'Made from what''s left behind', '')
on conflict (id) do update set
  site_name = excluded.site_name,
  slogan = excluded.slogan,
  logo_url = excluded.logo_url;

-- 8) Check ----------------------------------------------------
-- select count(*) from public.product_lines;  -- 3
-- select count(*) from public.products;       -- 18
-- select count(*) from public.banners;        -- 3
-- select * from public.site_settings;
