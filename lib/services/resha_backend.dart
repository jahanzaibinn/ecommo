import '../models/banner_model.dart';
import '../models/product_line_model.dart';
import '../models/product_model.dart';
import '../models/site_settings_model.dart';

/// Backend contract for Resha.
///
/// Read methods return live streams. When a row changes in the database,
/// the stream emits a new list and the UI rebuilds with no page refresh.
abstract class ReshaBackend {
  /// Short label shown in the admin panel. Example: "Supabase live".
  String get modeLabel;

  /// True when changes are shared between devices (remote database).
  bool get isRemote;

  /// Live list of product lines, sorted by `sort_order`.
  Stream<List<ProductLineModel>> watchProductLines();

  /// Live list of products.
  Stream<List<ProductModel>> watchProducts();

  /// Live list of banners.
  Stream<List<BannerModel>> watchBanners();

  /// Live site name and logo (one settings row).
  Stream<SiteSettingsModel> watchSettings();

  // ---- Site settings -------------------------------------------

  /// Saves the site name, slogan and logo. Adds the settings row if missing.
  Future<void> updateSettings({
    required String siteName,
    required String slogan,
    required String logoUrl,
  });

  // ---- Banners -------------------------------------------------

  /// Saves all editable fields of one banner.
  Future<void> updateBanner({
    required String id,
    required String title,
    required String subtitle,
    required String imageUrl,
    String? targetLineId,
    required bool isActive,
  });

  /// Adds a new banner. The backend picks the id.
  Future<void> createBanner({
    required String title,
    required String subtitle,
    required String imageUrl,
    String? targetLineId,
    required bool isActive,
  });

  /// Removes one banner.
  Future<void> deleteBanner(String id);

  // ---- Products ------------------------------------------------

  /// Saves only the fields that are not null.
  ///
  /// Set [clearPrice] to true to set the price to null ("Price TBD").
  Future<void> updateProduct({
    required String id,
    String? sku,
    String? lineId,
    String? title,
    String? vendorName,
    double? price,
    bool clearPrice = false,
    String? size,
    String? description,
    bool? inStock,
    String? imageUrl,
  });

  /// Adds a new product. The backend picks the id.
  Future<void> createProduct({
    required String title,
    required String sku,
    required String lineId,
    required String vendorName,
    double? price,
    required String size,
    required String description,
    required String imageUrl,
    required bool inStock,
  });

  /// Removes one product.
  Future<void> deleteProduct(String id);

  // ---- Product lines (categories) ------------------------------

  /// Adds a new product line with the given id.
  Future<void> createProductLine({
    required String id,
    required String name,
    required String slug,
    required int sortOrder,
    required bool isActive,
  });

  /// Saves all editable fields of one product line.
  Future<void> updateProductLine({
    required String id,
    required String name,
    required String slug,
    required int sortOrder,
    required bool isActive,
  });

  /// Removes a product line, its products, and clears banner links to it.
  Future<void> deleteProductLine(String id);

  // ---- Vendor --------------------------------------------------

  /// Renames a vendor on all products that use the old name.
  Future<void> renameVendor({required String from, required String to});
}
