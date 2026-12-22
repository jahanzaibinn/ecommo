import '../models/banner_model.dart';
import '../models/product_line_model.dart';
import '../models/product_model.dart';

/// Sample catalog for Resha: 3 product lines, 18 products, 3 banners.
///
/// The same data is in `supabase/schema.sql`. The local demo backend uses
/// this file when Supabase keys are not set.
abstract final class SeedData {
  static const String lineBamboo = 'line-bamboo';
  static const String lineBagasse = 'line-bagasse';
  static const String lineTextile = 'line-textile';

  static List<ProductLineModel> lines() {
    return const <ProductLineModel>[
      ProductLineModel(
        id: lineBamboo,
        name: 'Bamboo',
        slug: 'bamboo',
        sortOrder: 1,
      ),
      ProductLineModel(
        id: lineBagasse,
        name: 'Sugarcane Bagasse',
        slug: 'sugarcane-bagasse',
        sortOrder: 2,
      ),
      ProductLineModel(
        id: lineTextile,
        name: 'Textile Leftovers',
        slug: 'textile-leftovers',
        sortOrder: 3,
      ),
    ];
  }

  static List<ProductModel> products() {
    return const <ProductModel>[
      // Bamboo (7 items)
      ProductModel(
        id: 'bb-cup-01',
        sku: 'BB-CUP-01',
        lineId: lineBamboo,
        title: 'Coffee Cup',
        size: '350 ml',
        bestFor: 'Home, cafés',
        price: 950,
        imageUrl: 'assets/images/products/bb-cup-01.jpg',
      ),
      ProductModel(
        id: 'bb-tmb-s',
        sku: 'BB-TMB-S',
        lineId: lineBamboo,
        title: 'Coffee Tumbler, Small',
        size: '350 ml',
        bestFor: 'Commuting',
        price: 1450,
      ),
      ProductModel(
        id: 'bb-tmb-l',
        sku: 'BB-TMB-L',
        lineId: lineBamboo,
        title: 'Coffee Tumbler, Large',
        size: '500 ml',
        bestFor: 'Office, travel',
        price: 1850,
        imageUrl: 'assets/images/products/bb-tmb-l.jpg',
      ),
      ProductModel(
        id: 'bb-cut-01',
        sku: 'BB-CUT-01',
        lineId: lineBamboo,
        title: 'Cutlery Set (Spoon, Fork, Knife)',
        size: '7–8 in',
        bestFor: 'Home, travel',
        price: 650,
        imageUrl: 'assets/images/products/bb-cut-01.jpg',
      ),
      ProductModel(
        id: 'bb-try-01',
        sku: 'BB-TRY-01',
        lineId: lineBamboo,
        title: 'Serving Tray',
        size: '14×10 in',
        bestFor: 'Serving guests',
        price: 2350,
        imageUrl: 'assets/images/products/bb-try-01.jpg',
      ),
      ProductModel(
        id: 'bb-box-s',
        sku: 'BB-BOX-S',
        lineId: lineBamboo,
        title: 'Gift Box, Small',
        size: '6×6×3 in',
        bestFor: 'Small gifts',
        price: 1150,
      ),
      ProductModel(
        id: 'bb-box-l',
        sku: 'BB-BOX-L',
        lineId: lineBamboo,
        title: 'Gift Box, Large',
        size: '12×9×4 in',
        bestFor: 'Hampers, corporate gifts',
        price: 2650,
        imageUrl: 'assets/images/products/bb-box-l.jpg',
      ),

      // Sugarcane Bagasse (5 items)
      ProductModel(
        id: 'sb-cut-01',
        sku: 'SB-CUT-01',
        lineId: lineBagasse,
        title: 'Cutlery Set (Spoon, Fork, Knife)',
        size: '6–7 in',
        bestFor: 'Parties, takeaway',
        price: 150,
      ),
      ProductModel(
        id: 'sb-plt-s',
        sku: 'SB-PLT-S',
        lineId: lineBagasse,
        title: 'Small Plate',
        size: '6 in',
        bestFor: 'Snacks, dessert',
        price: 120,
      ),
      ProductModel(
        id: 'sb-srv-01',
        sku: 'SB-SRV-01',
        lineId: lineBagasse,
        title: 'Serving Plate',
        size: '10 in',
        bestFor: 'Meals, events',
        price: 280,
      ),
      ProductModel(
        id: 'sb-try-01',
        sku: 'SB-TRY-01',
        lineId: lineBagasse,
        title: 'Serving Tray',
        size: '12×9 in',
        bestFor: 'Catering',
        price: 420,
      ),
      ProductModel(
        id: 'sb-try-02',
        sku: 'SB-TRY-02',
        lineId: lineBagasse,
        title: 'Compartment Tray',
        size: '10×8 in',
        bestFor: 'Meal service',
        price: 380,
      ),

      // Textile Leftovers (6 items)
      ProductModel(
        id: 'tx-pch-01',
        sku: 'TX-PCH-01',
        lineId: lineTextile,
        title: 'Zip Pouch',
        size: '9×6 in',
        bestFor: 'Accessories',
        price: 890,
      ),
      ProductModel(
        id: 'tx-pch-02',
        sku: 'TX-PCH-02',
        lineId: lineTextile,
        title: 'Coin & Card Pouch',
        size: '5×4 in',
        bestFor: 'Everyday carry',
        price: 550,
      ),
      ProductModel(
        id: 'tx-pch-03',
        sku: 'TX-PCH-03',
        lineId: lineTextile,
        title: 'Cosmetic Pouch',
        size: '8×5×3 in',
        bestFor: 'Makeup, toiletries',
        price: 990,
      ),
      ProductModel(
        id: 'tx-hnd-01',
        sku: 'TX-HND-01',
        lineId: lineTextile,
        title: 'Classic Handbag',
        size: '12×9×4 in',
        bestFor: 'Daily use',
        price: 2450,
      ),
      ProductModel(
        id: 'tx-hnd-02',
        sku: 'TX-HND-02',
        lineId: lineTextile,
        title: 'Tote Handbag',
        size: '14×13×4 in',
        bestFor: 'Work, shopping',
        price: 2850,
      ),
      ProductModel(
        id: 'tx-hnd-03',
        sku: 'TX-HND-03',
        lineId: lineTextile,
        title: 'Sling Handbag',
        size: '10×8×3 in',
        bestFor: 'Casual outings',
        price: 2150,
      ),
    ];
  }

  static List<BannerModel> banners() {
    return const <BannerModel>[
      BannerModel(
        id: 'banner-bamboo',
        title: "Made from what's left behind",
        subtitle: 'Bamboo essentials for home, cafés and travel.',
        imageUrl: 'assets/images/banners/banner-bamboo.jpg',
        targetLineId: lineBamboo,
      ),
      BannerModel(
        id: 'banner-bagasse',
        title: 'Bagasse tableware for every gathering',
        subtitle: 'Plates, trays and cutlery made from sugarcane fibre.',
        imageUrl: 'assets/images/banners/banner-bagasse.jpg',
        targetLineId: lineBagasse,
      ),
      BannerModel(
        id: 'banner-textile',
        title: 'New life for leftover textiles',
        subtitle: 'Pouches and handbags stitched from fabric offcuts.',
        imageUrl: 'assets/images/banners/banner-textile.jpg',
        targetLineId: lineTextile,
      ),
    ];
  }
}
