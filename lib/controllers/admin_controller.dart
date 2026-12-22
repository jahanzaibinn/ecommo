import 'package:get/get.dart';

import '../services/resha_backend.dart';

/// Sends adds, edits and deletes from the admin panel to the backend.
///
/// After a successful write, the backend stream sends fresh rows to
/// [CatalogController], and the storefront updates with no page refresh.
class AdminController extends GetxController {
  AdminController(this._backend);

  final ReshaBackend _backend;

  final RxBool isSaving = false.obs;

  /// Short error text for the last failed action. Empty on success.
  final RxString lastError = ''.obs;

  static const int _maxPrice = 99999999;

  /// Turns a name into a URL-safe slug.
  /// Example: "Coconut Shell" becomes "coconut-shell".
  static String slugify(String text) {
    final String lower = text.trim().toLowerCase();
    final StringBuffer buffer = StringBuffer();
    bool lastDash = false;
    for (final int code in lower.runes) {
      final bool isPlain =
          (code >= 97 && code <= 122) || (code >= 48 && code <= 57);
      if (isPlain) {
        buffer.write(String.fromCharCode(code));
        lastDash = false;
      } else if (!lastDash && buffer.isNotEmpty) {
        buffer.write('-');
        lastDash = true;
      }
    }
    String slug = buffer.toString();
    while (slug.endsWith('-')) {
      slug = slug.substring(0, slug.length - 1);
    }
    if (slug.isEmpty) {
      slug = 'line-${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}';
    }
    return slug;
  }

  /// Returns [base], or base-2, base-3 and so on when it is already taken.
  static String uniqueSlug(String base, Set<String> taken) {
    if (!taken.contains(base)) return base;
    int n = 2;
    while (taken.contains('$base-$n')) {
      n++;
    }
    return '$base-$n';
  }

  /// Returns `line-<slug>`, or a numbered version when the id is taken.
  static String lineIdFor(String slug, Set<String> takenIds) {
    final String base = 'line-$slug';
    if (!takenIds.contains(base)) return base;
    int n = 2;
    while (takenIds.contains('$base-$n')) {
      n++;
    }
    return '$base-$n';
  }

  /// Picks a short SKU when the admin leaves the SKU field empty.
  String _generateSku() {
    final String stamp = DateTime.now().millisecondsSinceEpoch
        .toRadixString(36)
        .toUpperCase();
    final String tail = stamp.length >= 6
        ? stamp.substring(stamp.length - 6)
        : stamp.padLeft(6, '0');
    return 'RSH-$tail';
  }

  // ---- Banners -------------------------------------------------

  Future<bool> saveBanner({
    required String id,
    required String title,
    required String subtitle,
    required String imageUrl,
    String? targetLineId,
    required bool isActive,
  }) async {
    final String cleanTitle = title.trim();
    if (cleanTitle.isEmpty) {
      lastError.value = 'Banner title cannot be empty.';
      return false;
    }
    return _run(
      () => _backend.updateBanner(
        id: id,
        title: cleanTitle,
        subtitle: subtitle.trim(),
        imageUrl: imageUrl.trim(),
        targetLineId: targetLineId,
        isActive: isActive,
      ),
    );
  }

  Future<bool> createBanner({
    required String title,
    required String subtitle,
    required String imageUrl,
    String? targetLineId,
    required bool isActive,
  }) async {
    final String cleanTitle = title.trim();
    if (cleanTitle.isEmpty) {
      lastError.value = 'Banner title cannot be empty.';
      return false;
    }
    return _run(
      () => _backend.createBanner(
        title: cleanTitle,
        subtitle: subtitle.trim(),
        imageUrl: imageUrl.trim(),
        targetLineId: targetLineId,
        isActive: isActive,
      ),
    );
  }

  Future<bool> deleteBanner(String id) async {
    if (id.trim().isEmpty) {
      lastError.value = 'Banner not found.';
      return false;
    }
    return _run(() => _backend.deleteBanner(id));
  }

  // ---- Products ------------------------------------------------

  Future<bool> saveProduct({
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
  }) async {
    if (title != null && title.trim().isEmpty) {
      lastError.value = 'Product title cannot be empty.';
      return false;
    }
    if (vendorName != null && vendorName.trim().isEmpty) {
      lastError.value = 'Vendor name cannot be empty.';
      return false;
    }
    if (sku != null && sku.trim().isEmpty) {
      lastError.value = 'SKU cannot be empty.';
      return false;
    }
    if (!clearPrice && price != null && price < 0) {
      lastError.value = 'Price cannot be negative.';
      return false;
    }
    if (price != null && price > _maxPrice) {
      lastError.value = 'Price is too large.';
      return false;
    }
    return _run(
      () => _backend.updateProduct(
        id: id,
        sku: sku?.trim().toUpperCase(),
        lineId: lineId?.trim(),
        title: title?.trim(),
        vendorName: vendorName?.trim(),
        price: price,
        clearPrice: clearPrice,
        size: size?.trim(),
        description: description?.trim(),
        inStock: inStock,
        imageUrl: imageUrl?.trim(),
      ),
    );
  }

  Future<bool> createProduct({
    required String title,
    required String lineId,
    required String vendorName,
    double? price,
    required String size,
    required String description,
    required String imageUrl,
    required String sku,
    required bool inStock,
  }) async {
    final String cleanTitle = title.trim();
    if (cleanTitle.isEmpty) {
      lastError.value = 'Product title cannot be empty.';
      return false;
    }
    if (lineId.trim().isEmpty) {
      lastError.value = 'Choose a category for the product.';
      return false;
    }
    if (price != null && price < 0) {
      lastError.value = 'Price cannot be negative.';
      return false;
    }
    if (price != null && price > _maxPrice) {
      lastError.value = 'Price is too large.';
      return false;
    }
    final String cleanVendor = vendorName.trim().isEmpty
        ? 'Resha'
        : vendorName.trim();
    final String cleanSku = sku.trim().isEmpty
        ? _generateSku()
        : sku.trim().toUpperCase();
    return _run(
      () => _backend.createProduct(
        title: cleanTitle,
        sku: cleanSku,
        lineId: lineId.trim(),
        vendorName: cleanVendor,
        price: price,
        size: size.trim(),
        description: description.trim(),
        imageUrl: imageUrl.trim(),
        inStock: inStock,
      ),
    );
  }

  Future<bool> deleteProduct(String id) async {
    if (id.trim().isEmpty) {
      lastError.value = 'Product not found.';
      return false;
    }
    return _run(() => _backend.deleteProduct(id));
  }

  // ---- Product lines (categories) ------------------------------

  Future<bool> createLine({
    required String id,
    required String name,
    required String slug,
    required int sortOrder,
    required bool isActive,
  }) async {
    final String cleanName = name.trim();
    if (cleanName.isEmpty) {
      lastError.value = 'Category name cannot be empty.';
      return false;
    }
    if (slug.trim().isEmpty) {
      lastError.value = 'Category slug cannot be empty.';
      return false;
    }
    if (sortOrder < 0) {
      lastError.value = 'Sort order cannot be negative.';
      return false;
    }
    return _run(
      () => _backend.createProductLine(
        id: id,
        name: cleanName,
        slug: slug.trim(),
        sortOrder: sortOrder,
        isActive: isActive,
      ),
    );
  }

  Future<bool> updateLine({
    required String id,
    required String name,
    required String slug,
    required int sortOrder,
    required bool isActive,
  }) async {
    final String cleanName = name.trim();
    if (cleanName.isEmpty) {
      lastError.value = 'Category name cannot be empty.';
      return false;
    }
    if (slug.trim().isEmpty) {
      lastError.value = 'Category slug cannot be empty.';
      return false;
    }
    if (sortOrder < 0) {
      lastError.value = 'Sort order cannot be negative.';
      return false;
    }
    return _run(
      () => _backend.updateProductLine(
        id: id,
        name: cleanName,
        slug: slug.trim(),
        sortOrder: sortOrder,
        isActive: isActive,
      ),
    );
  }

  Future<bool> deleteLine(String id) async {
    if (id.trim().isEmpty) {
      lastError.value = 'Category not found.';
      return false;
    }
    return _run(() => _backend.deleteProductLine(id));
  }

  // ---- Site settings -------------------------------------------

  /// Saves the site name, slogan and logo shown on the storefront.
  Future<bool> saveSettings({
    required String siteName,
    required String slogan,
    required String logoUrl,
  }) async {
    final String cleanName = siteName.trim();
    if (cleanName.isEmpty) {
      lastError.value = 'Site name cannot be empty.';
      return false;
    }
    if (cleanName.length > 40) {
      lastError.value = 'Site name is too long. Use 40 characters or fewer.';
      return false;
    }
    final String cleanSlogan = slogan.trim();
    if (cleanSlogan.isEmpty) {
      lastError.value = 'Slogan cannot be empty.';
      return false;
    }
    if (cleanSlogan.length > 80) {
      lastError.value = 'Slogan is too long. Use 80 characters or fewer.';
      return false;
    }
    return _run(
      () => _backend.updateSettings(
        siteName: cleanName,
        slogan: cleanSlogan,
        logoUrl: logoUrl.trim(),
      ),
    );
  }

  // ---- Vendor --------------------------------------------------

  /// Renames a vendor on every product that uses the old name.
  Future<bool> renameVendor({required String from, required String to}) async {
    final String oldName = from.trim();
    final String newName = to.trim();
    if (oldName.isEmpty || newName.isEmpty) {
      lastError.value = 'Enter both the current name and the new name.';
      return false;
    }
    if (oldName == newName) {
      lastError.value = 'The new name is the same as the current name.';
      return false;
    }
    return _run(() => _backend.renameVendor(from: oldName, to: newName));
  }

  Future<bool> _run(Future<void> Function() action) async {
    if (isSaving.value) {
      lastError.value = 'Another action is still running. Wait a moment.';
      return false;
    }
    isSaving.value = true;
    lastError.value = '';
    try {
      await action();
      return true;
    } catch (_) {
      lastError.value = 'Action failed. Check your connection, Supabase keys and table rules.';
      return false;
    } finally {
      isSaving.value = false;
    }
  }
}
