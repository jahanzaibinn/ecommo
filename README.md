# Resha — Made from what's left behind

An eco-friendly e-commerce prototype built with **Flutter Web + GetX + Supabase**.
The storefront updates in real time: change a banner, a product price or a vendor
name in the `/admin` panel (or the Supabase dashboard) and every open storefront
updates with **no page refresh**.

| Choice | Value used in this project |
| --- | --- |
| Backend | Supabase (Postgres + Realtime) |
| Currency | PKR (`Rs.`), sample prices seeded, `Price TBD` when price is null |
| Hosting | GitHub Pages (workflow included) |
| State + routing | `get` (GetX 4.7.3): `GetMaterialApp`, controllers, `Obx`, bindings |

---

## What is in the box

- **Home (`/`)**: navbar with brand + tagline, live search (title, SKU, "best for"),
  cart badge, auto-rotating live banner carousel, product line chips (`All`,
  `Bamboo`, `Sugarcane Bagasse`, `Textile Leftovers`), responsive product grid
  (1 column phone, 2–3 tablet, 4–5 desktop) with product image, title, clean
  description (max 2 lines), size, live vendor badge, price (`Price TBD` when
  null) and Add to Cart. Raw SKU codes and "Best for" do not show on the cards.
- **Product detail (`/product/:id`)**: big image, line, SKU, stock status,
  description, size, optional "Best for", vendor badge, live price, quantity
  selector, Add to Cart.
- **Cart drawer + cart page (`/cart`)**: add/remove, quantity, live subtotal
  (items with `Price TBD` are listed separately), mock "Place Order" dialog.
- **Admin panel (`/admin`)**:
  - **Site name & logo**: change the brand name (for example `Resha` to
    `Ecora`) and upload a logo from your computer (PNG, JPG or WebP). Big
    images are shrunk to 256 px on upload and scaled to fit the navbar. A
    logo URL or asset path works too. The browser tab title follows the name.
  - **Categories (Product Lines)**: add a category (name, auto-generated slug,
    sort order, active toggle), edit/rename it live, delete it (with a warning
    when products are still assigned to it).
  - **Banners**: add a banner, edit title/subtitle/image URL/target line/active,
    delete with a confirmation. The "Button filters to line" dropdown reads live
    from `product_lines` and includes "None (shows all products)".
  - **Rename vendor**: change `vendor_name` on all products that use the old name.
  - **Products**: add a product (title, live category dropdown, vendor, optional
    price, size, description, image, in stock, optional auto SKU), edit title,
    vendor, price, size, description, image URL and stock, delete with a
    confirmation.
  Every add, edit and delete goes to Supabase and streams back to the storefront.
- **Works without keys**: if `SUPABASE_URL` and `SUPABASE_ANON_KEY` are not set,
  the app runs on an in-memory demo catalog (same 3 lines, 18 products, 3 banners)
  with the same live stream behaviour. The admin panel shows which mode is active.

### Folder structure

```
lib/
  main.dart                     app entry, GetMaterialApp, routes
  bindings/                     initial_binding.dart, admin_binding.dart
  controllers/                  catalog_controller.dart, cart_controller.dart, admin_controller.dart
  core/                         app_theme.dart, format.dart (PKR), line_style.dart, ui_helpers.dart
  models/                       product_line_model.dart, product_model.dart, banner_model.dart, json_helpers.dart
  routes/                       app_pages.dart (AppRoutes + AppPages)
  services/                     resha_backend.dart (contract), supabase_backend.dart,
                                local_backend.dart, backend_factory.dart, seed_data.dart
  views/                        home_view.dart, product_detail_view.dart, cart_view.dart, admin_view.dart
  widgets/                      navbar.dart, banner_carousel.dart, product_card.dart,
                                cart_drawer.dart, cart_panel.dart, resha_image.dart
assets/images/
  banners/                      banner-bamboo.jpg, banner-bagasse.jpg, banner-textile.jpg
  products/                     bb-cup-01.jpg, bb-tmb-l.jpg, bb-cut-01.jpg, bb-try-01.jpg, bb-box-l.jpg
supabase/schema.sql             fresh install: tables, demo rules, realtime, seed for 3 lines / 18 products / 3 banners
supabase/migration_admin_crud.sql  safe update for live data: description column, insert/delete rules, keeps rows
supabase/migration_branding.sql    safe update for live data: adds site_settings table (site name, slogan + logo)
.github/workflows/deploy.yml    free GitHub Pages deploy
```

> Product photos: 5 Bamboo products and all 3 banners have generated photos
> bundled in `assets/images/`. The other 13 products have `image_url = ''` and
> show the built-in fallback panel (soft line colour + line icon + product name).
> Paste any `https://...` image URL in `/admin` to give them a photo live.

---

## Step 1 — Create the project and install packages

Already done in this repo. To recreate it from zero:

```bash
flutter create . --project-name resha --platforms web --org com.resha
flutter pub add get supabase_flutter
```

`pubspec.yaml` dependencies (resolved with Flutter 3.50.0 / Dart 3.14.0):

```yaml
dependencies:
  flutter:
    sdk: flutter
  get: ^4.7.3
  supabase_flutter: ^2.18.5
  web: ^1.1.2

flutter:
  uses-material-design: true
  assets:
    - assets/images/products/
    - assets/images/banners/
```

**Note on Flutter 3.50:** this Flutter version moved Material into the new
`package:material_ui/material_ui.dart` package, but GetX 4.7.3 still builds on
Flutter's built-in `package:flutter/material.dart` (now marked deprecated).
Mixing both would give two different `Theme` classes, so every file in `lib/`
imports `package:flutter/material.dart` and starts with
`// ignore_for_file: deprecated_member_use`. `flutter analyze` reports
**No issues found**.

---

## Step 2 — Supabase setup (about 5 minutes, no credit card)

1. Go to <https://supabase.com> → **Start your project** → sign in with GitHub.
2. **New project**: name `resha`, pick a region near you, set a database
   password, choose the **Free** plan. Wait about 2 minutes for it to be ready.
3. Open **SQL Editor → New query**, paste all of `supabase/schema.sql`, click
   **Run**. It creates the tables, demo rules, realtime publication and seed data.
   Re-run it any time to reset the demo data.
   **Already have data?** Run `supabase/migration_admin_crud.sql` and
   `supabase/migration_branding.sql` instead. They add the `description`
   column, `INSERT`/`DELETE` rules and the `site_settings` table, and keep
   your rows.
4. Copy your keys from **Project Settings → API Keys** (or **Data API** in older
   dashboards): the **Project URL** and the **anon / publishable** key.
   Never use the `service_role` / secret key in the app.
5. Check **Table Editor**: `product_lines` has 3 rows, `products` has 18 rows,
   `banners` has 3 rows.

### Tables (exact field names)

**`product_lines`**: `id` (text PK), `name`, `slug`, `sort_order` (int), `is_active` (bool)

**`products`**: `id` (text PK), `sku` (unique), `line_id` (→ `product_lines.id`),
`vendor_name` (default `'Resha'`), `title`, `size`, `description` (clean card
text, default `''`), `best_for` (optional detail on the detail page), `price`
(numeric, nullable → `Price TBD`), `image_url`, `in_stock` (bool)

**`banners`**: `id` (text PK), `title`, `subtitle`, `image_url`,
`target_line_id` (→ `product_lines.id`, nullable), `is_active` (bool)

### Public access rules for the prototype

The app uses the anon/publishable key only. The SQL script enables Row Level
Security and adds, for `anon` and `authenticated`:

- `SELECT` on all three tables → storefront can read.
- `INSERT`, `UPDATE` and `DELETE` on all three tables → the `/admin` demo panel
  can add, save and delete categories, banners and products.

Realtime is enabled by adding the three tables to the `supabase_realtime`
publication (the SQL script does this). Without it, `.stream()` loads once but
will not receive changes.

> **Security note:** this is a classroom prototype. Anyone with the anon key and
> the URL can add, update or delete rows while these rules are active. For a
> real shop, add Supabase Auth, remove the `demo insert/update/delete ...` rules,
> and add write policies for signed-in admin users only.

### Optional: images in Supabase Storage

Seeded `image_url` values are **asset paths** bundled with the app
(`assets/images/...`). To use Supabase Storage instead:

1. **Storage → New bucket** → name `product-images` → enable **Public bucket**.
2. Upload an image and copy its public URL
   (`https://<project>.supabase.co/storage/v1/object/public/product-images/...`).
3. Paste that URL into the banner or product image field in `/admin`.

`ReshaImage` loads `http(s)://` URLs from the network and anything else as a
bundled asset. Both have a fallback panel on error.

### Seed data

SQL seed: `supabase/schema.sql`. Same data in Dart: `lib/services/seed_data.dart`.

| Line | SKU | Title | Size | Best for | Sample price (Rs.) |
| --- | --- | --- | --- | --- | --- |
| Bamboo | BB-CUP-01 | Coffee Cup | 350 ml | Home, cafés | 950 |
| Bamboo | BB-TMB-S | Coffee Tumbler, Small | 350 ml | Commuting | 1,450 |
| Bamboo | BB-TMB-L | Coffee Tumbler, Large | 500 ml | Office, travel | 1,850 |
| Bamboo | BB-CUT-01 | Cutlery Set (Spoon, Fork, Knife) | 7–8 in | Home, travel | 650 |
| Bamboo | BB-TRY-01 | Serving Tray | 14×10 in | Serving guests | 2,350 |
| Bamboo | BB-BOX-S | Gift Box, Small | 6×6×3 in | Small gifts | 1,150 |
| Bamboo | BB-BOX-L | Gift Box, Large | 12×9×4 in | Hampers, corporate gifts | 2,650 |
| Sugarcane Bagasse | SB-CUT-01 | Cutlery Set (Spoon, Fork, Knife) | 6–7 in | Parties, takeaway | 150 |
| Sugarcane Bagasse | SB-PLT-S | Small Plate | 6 in | Snacks, dessert | 120 |
| Sugarcane Bagasse | SB-SRV-01 | Serving Plate | 10 in | Meals, events | 280 |
| Sugarcane Bagasse | SB-TRY-01 | Serving Tray | 12×9 in | Catering | 420 |
| Sugarcane Bagasse | SB-TRY-02 | Compartment Tray | 10×8 in | Meal service | 380 |
| Textile Leftovers | TX-PCH-01 | Zip Pouch | 9×6 in | Accessories | 890 |
| Textile Leftovers | TX-PCH-02 | Coin & Card Pouch | 5×4 in | Everyday carry | 550 |
| Textile Leftovers | TX-PCH-03 | Cosmetic Pouch | 8×5×3 in | Makeup, toiletries | 990 |
| Textile Leftovers | TX-HND-01 | Classic Handbag | 12×9×4 in | Daily use | 2,450 |
| Textile Leftovers | TX-HND-02 | Tote Handbag | 14×13×4 in | Work, shopping | 2,850 |
| Textile Leftovers | TX-HND-03 | Sling Handbag | 10×8×3 in | Casual outings | 2,150 |

All products start with `vendor_name = 'Resha'` and `in_stock = true`.

---

## Step 3 — Code

Every file in `lib/` is complete and runnable. How the real-time flow works:

1. `createReshaBackend()` (`lib/services/backend_factory.dart`) reads
   `SUPABASE_URL` and `SUPABASE_ANON_KEY` from `--dart-define`. If they are
   present it starts Supabase and returns `SupabaseReshaBackend`; otherwise it
   returns `LocalReshaBackend`.
2. `SupabaseReshaBackend` (`lib/services/supabase_backend.dart`) opens three
   live streams: `product_lines`, `products`, `banners` with
   `.stream(primaryKey: ['id'])`.
3. `CatalogController` (`lib/controllers/catalog_controller.dart`) subscribes in
   `InitialBinding` and writes each event into `RxList`s (`productLines`,
   `products`, `banners`). It also holds `searchQuery` and `selectedLineId`, and
   exposes `visibleProducts` for the grid.
4. Views wrap reactive parts in `Obx`. When an admin save (or a dashboard edit)
   hits Postgres, Realtime pushes the changed rows, the controller updates its
   `RxList`, and every `Obx` that reads it rebuilds. The cart resolves products
   and prices live from the catalog, so cart totals change too.
5. `ReshaImage` (`lib/widgets/resha_image.dart`) handles network images, bundled
   assets, loading state and `errorBuilder` fallback.

Admin saves: `AdminController` (`lib/controllers/admin_controller.dart`) validates
input, calls `ReshaBackend.updateBanner / updateProduct / renameVendor`, and
stores a short error message on failure.

Routes (`lib/routes/app_pages.dart`): `/`, `/product/:id`, `/cart`, `/admin`.
GetX uses hash URLs (`/#/product/bb-cup-01`), so page refresh and deep links work
on GitHub Pages without extra server rules.

---

## Step 4 — Run, build, deploy (free)

### Run locally with live Supabase

```bash
flutter pub get
flutter run -d chrome \
  --dart-define=SUPABASE_URL=https://YOUR-PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_OR_PUBLISHABLE_KEY
```

Without the two `--dart-define` flags the app runs in local demo mode (in-memory
data, resets on refresh).

### Release build

```bash
flutter build web --release \
  --dart-define=SUPABASE_URL=https://YOUR-PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_OR_PUBLISHABLE_KEY
# output: build/web
```

To preview the release build locally (hash routes, served at the root):

```bash
python -m http.server 8090 --bind 127.0.0.1 --directory build/web
# open http://127.0.0.1:8090
```

### Deploy free on GitHub Pages (included workflow)

This repo already has `.github/workflows/deploy.yml`. It builds with the correct
`--base-href` (`/<repo-name>/`), adds `.nojekyll`, and deploys `build/web`.

1. Push the repo to GitHub (for example `jahanzaibinn/ecommo`).
2. GitHub repo → **Settings → Secrets and variables → Actions → Variables tab →
   New repository variable**:
   - `SUPABASE_URL` = your project URL
   - `SUPABASE_ANON_KEY` = your anon/publishable key (public by design; never the
     service_role key)
3. GitHub repo → **Settings → Pages → Build and deployment → Source:
   GitHub Actions**.
4. Push to `main`, `master`, or `freebuff/resha-e-commerce-flutter-web-prototype`,
   or run the workflow by hand from the **Actions** tab.
5. Live URL: `https://<your-github-username>.github.io/<repo-name>/`
   For this repo: <https://jahanzaibinn.github.io/ecommo/>

If the variables are missing, the deployed site still works in local demo mode,
but changes are not shared between devices.

Manual alternative (without Actions):

```bash
flutter build web --release --base-href /ecommo/ \
  --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
touch build/web/.nojekyll
# publish the contents of build/web to the gh-pages branch
```

---

## Step 5 — 2-minute university demo checklist

Open the live URL in **two windows side by side**: window A on the storefront
(`/`), window B on `/admin` (the Admin pill in the navbar).

1. **(0:00) Show live data loading.** Window A: the hero carousel, chips with
   counts (All · 18, Bamboo · 7, Sugarcane Bagasse · 5, Textile Leftovers · 6)
   and the product grid. Window B: the green bar says
   `Connected: Supabase live`.
2. **(0:15) Banner live update.** In window B, under **Banners**, change the
   first banner title to `Demo: live banner update` and press **Save**. Window A:
   the carousel title changes at once, no refresh.
3. **(0:40) Price live update.** Under **Products**, find `BB-CUP-01`, change
   price `950` to `1200` and press **Save**. Window A: the Coffee Cup card shows
   `Rs. 1,200`. If Coffee Cup is in the cart, the cart subtotal changes too.
4. **(1:00) `Price TBD` update.** Clear the price of `SB-PLT-S` (Small Plate) and
   press **Save**. Window A: the card shows `Price TBD`. Add it to the cart: the
   subtotal lists it separately. (Type `120` again to restore.)
5. **(1:20) Vendor rename live.** Under **Rename vendor**, current `Resha`, new
   `Resha Eco`, press **Rename vendor**. Window A: every vendor badge and every
   detail page shows `Resha Eco`.
6. **(1:40) Stock update.** Switch `In stock` off on `TX-PCH-01` and **Save**.
   Window A: the Zip Pouch card shows `Out of stock` and its Add to Cart button
   is disabled.
7. **(1:55) Search and cart.** In window A, search `travel` (matches "Best for"
   text), or `BB-`, or `tumbler`. Click a banner button to filter to its line.
   Open the cart, change a quantity, press **Place Order (mock)** → confirmation
   dialog with an order ID.
8. **Backup trick.** If the internet is slow, open the Supabase dashboard →
   Table Editor → `products` → change a price there and press **Save**. Window A
   still updates live, because the app listens to Postgres Realtime, not only to
   the admin panel.
9. **Optional reset.** Re-run `supabase/schema.sql` in the SQL Editor to restore
   all demo values. In local demo mode, refresh the page.

---

## Known limits (by design for a prototype)

- `/admin` is open to anyone with the link; there is no login (demo rules allow
  anon updates). Add Supabase Auth before real use.
- The cart lives in memory for the session; it is not saved per user.
- "Place Order" is a mock: no payment, no order row.
- No test files are kept in the repo. Checks run: `flutter analyze` (No issues
  found), `flutter build web --release` (success), and a temporary widget check
  (deleted afterwards) that exercised the home page, line filter, search, live
  price / `Price TBD` / vendor / stock / banner updates, product detail, cart
  drawer, cart page, order dialog and admin panel at 360, 768, 1280 and 1440
  pixels wide. No overflow errors were reported after the fixes.
- The live Supabase path (`.stream()` + Realtime + RLS rules) was not run
  against a real Supabase project here, because no project keys were set. The
  local backend uses the same stream contract, so the UI flow is identical.
