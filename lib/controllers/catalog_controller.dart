import 'dart:async';

import 'package:get/get.dart';

import '../models/banner_model.dart';
import '../models/product_line_model.dart';
import '../models/product_model.dart';
import '../models/site_settings_model.dart';
import '../core/page_title.dart';
import '../services/resha_backend.dart';

/// Holds the live catalog: product lines, products and banners.
///
/// The controller subscribes to backend streams. Each stream event updates
/// the reactive lists, so every `Obx` widget rebuilds at once.
class CatalogController extends GetxController {
  CatalogController(this._backend);

  final ReshaBackend _backend;

  /// Active product lines, sorted by `sort_order`.
  final RxList<ProductLineModel> productLines = <ProductLineModel>[].obs;

  /// Every product line from the database, including inactive ones.
  /// The admin panel reads this list, so new categories appear at once.
  final RxList<ProductLineModel> allProductLines = <ProductLineModel>[].obs;

  /// All products from the database.
  final RxList<ProductModel> products = <ProductModel>[].obs;

  /// All banners from the database, including inactive ones.
  final RxList<BannerModel> banners = <BannerModel>[].obs;

  /// Text typed in the navbar search bar.
  final RxString searchQuery = ''.obs;

  /// Selected product line id. Null means "All".
  final RxnString selectedLineId = RxnString();

  /// True until the three streams send their first value.
  final RxBool isLoading = true.obs;

  /// Error text shown when a stream fails. Empty when all is well.
  final RxString errorMessage = ''.obs;

  /// Brand name shown in the navbar, footer and helper text.
  final RxString siteName = SiteSettingsModel.defaultSiteName.obs;

  /// Slogan shown under the site name in the navbar and footer.
  final RxString slogan = SiteSettingsModel.defaultSlogan.obs;

  /// Logo image source: https URL, asset path or `data:` URL. Empty means
  /// "show the default letter badge".
  final RxString logoUrl = ''.obs;

  final List<StreamSubscription<dynamic>> _subscriptions =
      <StreamSubscription<dynamic>>[];
  final Set<String> _loadedStreams = <String>{};
  int _runId = 0;

  bool get isRemote => _backend.isRemote;

  String get modeLabel => _backend.modeLabel;

  @override
  void onInit() {
    super.onInit();
    _listen();
  }

  @override
  void onClose() {
    _cancel();
    super.onClose();
  }

  /// Stops the old streams and starts new ones. Used by the "Retry" button.
  void reload() {
    _cancel();
    _loadedStreams.clear();
    errorMessage.value = '';
    isLoading.value = true;
    _listen();
  }

  void _cancel() {
    _runId++;
    for (final StreamSubscription<dynamic> subscription in _subscriptions) {
      subscription.cancel();
    }
    _subscriptions.clear();
  }

  void _listen() {
    final int runId = ++_runId;

    _subscriptions.add(
      _backend.watchProductLines().listen(
        (List<ProductLineModel> lines) {
          if (runId != _runId) return;
          final List<ProductLineModel> allSorted =
              List<ProductLineModel>.of(lines)
                ..sort((ProductLineModel a, ProductLineModel b) {
                  final int byOrder = a.sortOrder.compareTo(b.sortOrder);
                  if (byOrder != 0) return byOrder;
                  return a.name.toLowerCase().compareTo(b.name.toLowerCase());
                });
          allProductLines.assignAll(allSorted);
          final List<ProductLineModel> active = allSorted
              .where((ProductLineModel line) => line.isActive)
              .toList();
          productLines.assignAll(active);
          final String? selected = selectedLineId.value;
          if (selected != null &&
              !active.any((ProductLineModel line) => line.id == selected)) {
            selectedLineId.value = null;
          }
          _markLoaded(runId, 'lines');
        },
        onError: (Object _) => _handleError(runId, 'lines', 'product lines'),
        cancelOnError: false,
      ),
    );

    _subscriptions.add(
      _backend.watchProducts().listen(
        (List<ProductModel> rows) {
          if (runId != _runId) return;
          products.assignAll(rows);
          _markLoaded(runId, 'products');
        },
        onError: (Object _) => _handleError(runId, 'products', 'products'),
        cancelOnError: false,
      ),
    );

    _subscriptions.add(
      _backend.watchBanners().listen(
        (List<BannerModel> rows) {
          if (runId != _runId) return;
          banners.assignAll(rows);
          _markLoaded(runId, 'banners');
        },
        onError: (Object _) => _handleError(runId, 'banners', 'banners'),
        cancelOnError: false,
      ),
    );

    _subscriptions.add(
      _backend.watchSettings().listen(
        (SiteSettingsModel settings) {
          if (runId != _runId) return;
          final String cleanName = settings.siteName.trim();
          siteName.value = cleanName.isEmpty
              ? SiteSettingsModel.defaultSiteName
              : cleanName;
          final String cleanSlogan = settings.slogan.trim();
          slogan.value = cleanSlogan.isEmpty
              ? SiteSettingsModel.defaultSlogan
              : cleanSlogan;
          logoUrl.value = settings.logoUrl.trim();
          setPageTitle('${siteName.value} — ${slogan.value}');
        },
        // The settings table is optional for old databases. Keep the
        // default name and logo when it is missing.
        onError: (Object _) {},
        cancelOnError: false,
      ),
    );
  }

  void _markLoaded(int runId, String key) {
    if (runId != _runId) return;
    _loadedStreams.add(key);
    isLoading.value = !(_loadedStreams.containsAll(<String>[
      'lines',
      'products',
      'banners',
    ]));
  }

  void _handleError(int runId, String key, String label) {
    if (runId != _runId) return;
    if (errorMessage.value.isEmpty) {
      errorMessage.value =
          'Could not load $label from the backend. Check your Supabase URL, '
          'anon key and table rules.';
    }
    _markLoaded(runId, key);
  }

  /// Active banners only. These are shown in the hero carousel.
  List<BannerModel> get activeBanners =>
      banners.where((BannerModel banner) => banner.isActive).toList()
        ..sort((BannerModel a, BannerModel b) => a.id.compareTo(b.id));

  /// Products after the line filter and the search query are applied.
  ///
  /// Search checks title, SKU and "Best for". Products of inactive lines are
  /// hidden. The list is sorted by product line, then by title.
  List<ProductModel> get visibleProducts {
    final String query = searchQuery.value.trim().toLowerCase();
    final String? lineId = selectedLineId.value;
    final Set<String> activeLineIds = productLines
        .map((ProductLineModel line) => line.id)
        .toSet();

    final List<ProductModel> result = products.where((ProductModel product) {
      if (!activeLineIds.contains(product.lineId)) return false;
      if (lineId != null && product.lineId != lineId) return false;
      if (query.isEmpty) return true;
      return product.title.toLowerCase().contains(query) ||
          product.sku.toLowerCase().contains(query) ||
          product.bestFor.toLowerCase().contains(query);
    }).toList();

    final Map<String, int> lineOrder = <String, int>{
      for (final ProductLineModel line in productLines) line.id: line.sortOrder,
    };
    result.sort((ProductModel a, ProductModel b) {
      final int byLine = (lineOrder[a.lineId] ?? 999).compareTo(
        lineOrder[b.lineId] ?? 999,
      );
      if (byLine != 0) return byLine;
      return a.title.compareTo(b.title);
    });
    return result;
  }

  bool get hasActiveFilters =>
      searchQuery.value.trim().isNotEmpty || selectedLineId.value != null;

  /// Finds a product by id. Returns null when it is not loaded or not found.
  ProductModel? productById(String id) {
    for (final ProductModel product in products) {
      if (product.id == id) return product;
    }
    return null;
  }

  /// Finds a product line by id. Returns null for null or unknown ids.
  ProductLineModel? lineById(String? id) {
    if (id == null) return null;
    for (final ProductLineModel line in productLines) {
      if (line.id == id) return line;
    }
    return null;
  }

  String lineName(String? id) {
    if (id == null) return siteName.value;
    for (final ProductLineModel line in allProductLines) {
      if (line.id == id) return line.name;
    }
    for (final ProductLineModel line in productLines) {
      if (line.id == id) return line.name;
    }
    return siteName.value;
  }

  /// Number of active products in a line. Pass null for all products.
  int countForLine(String? lineId) {
    final Set<String> activeLineIds = productLines
        .map((ProductLineModel line) => line.id)
        .toSet();
    return products
        .where(
          (ProductModel product) =>
              activeLineIds.contains(product.lineId) &&
              (lineId == null || product.lineId == lineId),
        )
        .length;
  }

  /// Filters the grid to one product line. Pass null to show all.
  ///
  /// Unknown or inactive lines fall back to "All". The search text is cleared
  /// so the selected line is always visible.
  void selectLine(String? lineId) {
    selectedLineId.value = (lineId != null && lineById(lineId) != null)
        ? lineId
        : null;
    if (searchQuery.value.isNotEmpty) {
      searchQuery.value = '';
    }
  }

  void setSearchQuery(String value) {
    searchQuery.value = value;
  }

  void clearFilters() {
    searchQuery.value = '';
    selectedLineId.value = null;
  }
}
