import 'package:get/get.dart';

import '../services/resha_backend.dart';

/// Sends edits from the admin panel to the backend.
///
/// After a successful save, the backend stream sends fresh rows to
/// [CatalogController], and the storefront updates with no page refresh.
class AdminController extends GetxController {
  AdminController(this._backend);

  final ReshaBackend _backend;

  final RxBool isSaving = false.obs;

  /// Short error text for the last failed action. Empty on success.
  final RxString lastError = ''.obs;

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

  Future<bool> saveProduct({
    required String id,
    String? title,
    String? vendorName,
    double? price,
    bool clearPrice = false,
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
    if (price != null && price < 0) {
      lastError.value = 'Price cannot be negative.';
      return false;
    }
    if (price != null && price > 99999999) {
      lastError.value = 'Price is too large.';
      return false;
    }
    return _run(
      () => _backend.updateProduct(
        id: id,
        title: title?.trim(),
        vendorName: vendorName?.trim(),
        price: price,
        clearPrice: clearPrice,
        inStock: inStock,
        imageUrl: imageUrl?.trim(),
      ),
    );
  }

  /// Renames a vendor on every product that uses the old name.
  Future<bool> renameVendor({
    required String from,
    required String to,
  }) async {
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
      lastError.value = 'A save is already in progress.';
      return false;
    }
    isSaving.value = true;
    lastError.value = '';
    try {
      await action();
      return true;
    } catch (_) {
      lastError.value =
          'Save failed. Check your connection, Supabase keys and table rules.';
      return false;
    } finally {
      isSaving.value = false;
    }
  }
}
