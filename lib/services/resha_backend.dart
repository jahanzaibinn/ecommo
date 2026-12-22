import '../models/banner_model.dart';
import '../models/product_line_model.dart';
import '../models/product_model.dart';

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

  /// Saves all editable fields of one banner.
  Future<void> updateBanner({
    required String id,
    required String title,
    required String subtitle,
    required String imageUrl,
    String? targetLineId,
    required bool isActive,
  });

  /// Saves only the fields that are not null.
  ///
  /// Set [clearPrice] to true to set the price to null ("Price TBD").
  Future<void> updateProduct({
    required String id,
    String? title,
    String? vendorName,
    double? price,
    bool clearPrice = false,
    bool? inStock,
    String? imageUrl,
  });

  /// Renames a vendor on all products that use the old name.
  Future<void> renameVendor({required String from, required String to});
}
