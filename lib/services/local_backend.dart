import 'dart:async';
import 'dart:math';

import '../models/banner_model.dart';
import '../models/product_line_model.dart';
import '../models/product_model.dart';
import '../models/site_settings_model.dart';
import 'resha_backend.dart';
import 'seed_data.dart';

/// In-memory backend. Used when Supabase keys are not set.
///
/// It uses the same stream contract as the Supabase backend, so the UI code
/// is the same in both modes. Changes are lost on page refresh.
class LocalReshaBackend implements ReshaBackend {
  LocalReshaBackend()
    : _productLines = SeedData.lines(),
      _products = SeedData.products(),
      _banners = SeedData.banners();

  List<ProductLineModel> _productLines;
  List<ProductModel> _products;
  List<BannerModel> _banners;
  SiteSettingsModel _settings = const SiteSettingsModel();

  static final Random _random = Random();

  final StreamController<List<ProductLineModel>> _linesController =
      StreamController<List<ProductLineModel>>.broadcast();
  final StreamController<List<ProductModel>> _productsController =
      StreamController<List<ProductModel>>.broadcast();
  final StreamController<List<BannerModel>> _bannersController =
      StreamController<List<BannerModel>>.broadcast();
  final StreamController<SiteSettingsModel> _settingsController =
      StreamController<SiteSettingsModel>.broadcast();

  String _newId(String prefix) {
    final String time = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final String noise = _random
        .nextInt(46656)
        .toRadixString(36)
        .padLeft(3, '0');
    return '$prefix-$time$noise';
  }

  @override
  String get modeLabel => 'Local demo data (in memory)';

  @override
  bool get isRemote => false;

  @override
  Stream<List<ProductLineModel>> watchProductLines() async* {
    yield List<ProductLineModel>.unmodifiable(_productLines);
    yield* _linesController.stream;
  }

  @override
  Stream<List<ProductModel>> watchProducts() async* {
    yield List<ProductModel>.unmodifiable(_products);
    yield* _productsController.stream;
  }

  @override
  Stream<List<BannerModel>> watchBanners() async* {
    yield List<BannerModel>.unmodifiable(_banners);
    yield* _bannersController.stream;
  }

  @override
  Stream<SiteSettingsModel> watchSettings() async* {
    yield _settings;
    yield* _settingsController.stream;
  }

  @override
  Future<void> updateSettings({
    required String siteName,
    required String slogan,
    required String logoUrl,
  }) async {
    _settings = _settings.copyWith(
      siteName: siteName,
      slogan: slogan,
      logoUrl: logoUrl,
    );
    if (!_settingsController.isClosed) {
      _settingsController.add(_settings);
    }
  }

  // ---- Banners -------------------------------------------------

  @override
  Future<void> updateBanner({
    required String id,
    required String title,
    required String subtitle,
    required String imageUrl,
    String? targetLineId,
    required bool isActive,
  }) async {
    _banners = _banners.map((BannerModel banner) {
      if (banner.id != id) return banner;
      return banner.copyWith(
        title: title,
        subtitle: subtitle,
        imageUrl: imageUrl,
        targetLineId: targetLineId,
        clearTargetLine: targetLineId == null,
        isActive: isActive,
      );
    }).toList();
    _emitBanners();
  }

  @override
  Future<void> createBanner({
    required String title,
    required String subtitle,
    required String imageUrl,
    String? targetLineId,
    required bool isActive,
  }) async {
    _banners = <BannerModel>[
      ..._banners,
      BannerModel(
        id: _newId('banner'),
        title: title,
        subtitle: subtitle,
        imageUrl: imageUrl,
        targetLineId: targetLineId,
        isActive: isActive,
      ),
    ];
    _emitBanners();
  }

  @override
  Future<void> deleteBanner(String id) async {
    _banners = _banners.where((BannerModel banner) => banner.id != id).toList();
    _emitBanners();
  }

  // ---- Products ------------------------------------------------

  @override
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
  }) async {
    _products = _products.map((ProductModel product) {
      if (product.id != id) return product;
      return product.copyWith(
        sku: sku,
        lineId: lineId,
        title: title,
        vendorName: vendorName,
        price: price,
        clearPrice: clearPrice,
        size: size,
        description: description,
        inStock: inStock,
        imageUrl: imageUrl,
      );
    }).toList();
    _emitProducts();
  }

  @override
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
  }) async {
    _products = <ProductModel>[
      ..._products,
      ProductModel(
        id: _newId('prd'),
        sku: sku,
        lineId: lineId,
        vendorName: vendorName,
        title: title,
        size: size,
        description: description,
        price: price,
        imageUrl: imageUrl,
        inStock: inStock,
      ),
    ];
    _emitProducts();
  }

  @override
  Future<void> deleteProduct(String id) async {
    _products = _products
        .where((ProductModel product) => product.id != id)
        .toList();
    _emitProducts();
  }

  // ---- Product lines (categories) ------------------------------

  @override
  Future<void> createProductLine({
    required String id,
    required String name,
    required String slug,
    required int sortOrder,
    required bool isActive,
  }) async {
    _productLines = <ProductLineModel>[
      ..._productLines,
      ProductLineModel(
        id: id,
        name: name,
        slug: slug,
        sortOrder: sortOrder,
        isActive: isActive,
      ),
    ];
    _emitLines();
  }

  @override
  Future<void> updateProductLine({
    required String id,
    required String name,
    required String slug,
    required int sortOrder,
    required bool isActive,
  }) async {
    _productLines = _productLines.map((ProductLineModel line) {
      if (line.id != id) return line;
      return line.copyWith(
        name: name,
        slug: slug,
        sortOrder: sortOrder,
        isActive: isActive,
      );
    }).toList();
    _emitLines();
  }

  @override
  Future<void> deleteProductLine(String id) async {
    _banners = _banners.map((BannerModel banner) {
      if (banner.targetLineId != id) return banner;
      return banner.copyWith(clearTargetLine: true);
    }).toList();
    _products = _products
        .where((ProductModel product) => product.lineId != id)
        .toList();
    _productLines = _productLines
        .where((ProductLineModel line) => line.id != id)
        .toList();
    _emitLines();
    _emitProducts();
    _emitBanners();
  }

  // ---- Vendor --------------------------------------------------

  @override
  Future<void> renameVendor({required String from, required String to}) async {
    _products = _products.map((ProductModel product) {
      if (product.vendorName != from) return product;
      return product.copyWith(vendorName: to);
    }).toList();
    _emitProducts();
  }

  void _emitLines() {
    if (!_linesController.isClosed) {
      _linesController.add(List<ProductLineModel>.unmodifiable(_productLines));
    }
  }

  void _emitBanners() {
    if (!_bannersController.isClosed) {
      _bannersController.add(List<BannerModel>.unmodifiable(_banners));
    }
  }

  void _emitProducts() {
    if (!_productsController.isClosed) {
      _productsController.add(List<ProductModel>.unmodifiable(_products));
    }
  }
}
