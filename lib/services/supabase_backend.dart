import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/banner_model.dart';
import '../models/product_line_model.dart';
import '../models/product_model.dart';
import 'resha_backend.dart';

/// Live backend on Supabase (Postgres + Realtime).
///
/// `.stream(primaryKey: ['id'])` first loads the rows, then listens to the
/// Supabase Realtime channel for this table. Every INSERT, UPDATE or DELETE
/// sends a new list to the app.
class SupabaseReshaBackend implements ReshaBackend {
  SupabaseReshaBackend(this._client);

  final SupabaseClient _client;

  @override
  String get modeLabel => 'Supabase live';

  @override
  bool get isRemote => true;

  @override
  Stream<List<ProductLineModel>> watchProductLines() {
    return _client
        .from('product_lines')
        .stream(primaryKey: const <String>['id'])
        .order('sort_order', ascending: true)
        .map(
          (List<Map<String, dynamic>> rows) =>
              rows.map(ProductLineModel.fromJson).toList(),
        );
  }

  @override
  Stream<List<ProductModel>> watchProducts() {
    return _client
        .from('products')
        .stream(primaryKey: const <String>['id'])
        .order('sku', ascending: true)
        .map(
          (List<Map<String, dynamic>> rows) =>
              rows.map(ProductModel.fromJson).toList(),
        );
  }

  @override
  Stream<List<BannerModel>> watchBanners() {
    return _client
        .from('banners')
        .stream(primaryKey: const <String>['id'])
        .order('id', ascending: true)
        .map(
          (List<Map<String, dynamic>> rows) =>
              rows.map(BannerModel.fromJson).toList(),
        );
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
    await _client.from('banners').update(<String, dynamic>{
      'title': title,
      'subtitle': subtitle,
      'image_url': imageUrl,
      'target_line_id': targetLineId,
      'is_active': isActive,
    }).eq('id', id);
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
    final Map<String, dynamic> payload = <String, dynamic>{};
    if (title != null) payload['title'] = title;
    if (vendorName != null) payload['vendor_name'] = vendorName;
    if (clearPrice) {
      payload['price'] = null;
    } else if (price != null) {
      payload['price'] = price;
    }
    if (inStock != null) payload['in_stock'] = inStock;
    if (imageUrl != null) payload['image_url'] = imageUrl;
    if (payload.isEmpty) return;
    await _client.from('products').update(payload).eq('id', id);
  }

  @override
  Future<void> renameVendor({required String from, required String to}) async {
    await _client
        .from('products')
        .update(<String, dynamic>{'vendor_name': to}).eq('vendor_name', from);
  }
}
