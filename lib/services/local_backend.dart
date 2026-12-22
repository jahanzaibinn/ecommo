import 'dart:async';

import '../models/banner_model.dart';
import '../models/product_line_model.dart';
import '../models/product_model.dart';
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

  final List<ProductLineModel> _productLines;
  List<ProductModel> _products;
  List<BannerModel> _banners;

  final StreamController<List<ProductLineModel>> _linesController =
      StreamController<List<ProductLineModel>>.broadcast();
  final StreamController<List<ProductModel>> _productsController =
      StreamController<List<ProductModel>>.broadcast();
  final StreamController<List<BannerModel>> _bannersController =
      StreamController<List<BannerModel>>.broadcast();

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
  Future<void> updateProduct({
    required String id,
    String? title,
    String? vendorName,
    double? price,
    bool clearPrice = false,
    bool? inStock,
    String? imageUrl,
  }) async {
    _products = _products.map((ProductModel product) {
      if (product.id != id) return product;
      return product.copyWith(
        title: title,
        vendorName: vendorName,
        price: price,
        clearPrice: clearPrice,
        inStock: inStock,
        imageUrl: imageUrl,
      );
    }).toList();
    _emitProducts();
  }

  @override
  Future<void> renameVendor({required String from, required String to}) async {
    _products = _products.map((ProductModel product) {
      if (product.vendorName != from) return product;
      return product.copyWith(vendorName: to);
    }).toList();
    _emitProducts();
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
