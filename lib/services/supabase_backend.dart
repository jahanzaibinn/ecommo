import 'dart:math';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/banner_model.dart';
import '../models/product_line_model.dart';
import '../models/product_model.dart';
import '../models/site_settings_model.dart';
import 'resha_backend.dart';

/// Live backend on Supabase (Postgres + Realtime).
///
/// `.stream(primaryKey: ['id'])` first loads the rows, then listens to the
/// Supabase Realtime channel for this table. Every INSERT, UPDATE or DELETE
/// sends a new list to the app.
class SupabaseReshaBackend implements ReshaBackend {
  SupabaseReshaBackend(this._client);

  final SupabaseClient _client;
  static final Random _random = Random();

  /// Picks a short unique text id. Example: `banner-m4k2p9x1a7q`.
  String _newId(String prefix) {
    final String time = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final String noise = _random
        .nextInt(46656)
        .toRadixString(36)
        .padLeft(3, '0');
    return '$prefix-$time$noise';
  }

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
  Stream<SiteSettingsModel> watchSettings() {
    return _client
        .from('site_settings')
        .stream(primaryKey: const <String>['id'])
        .map((List<Map<String, dynamic>> rows) {
          if (rows.isEmpty) return const SiteSettingsModel();
          for (final Map<String, dynamic> row in rows) {
            if (row['id'] == SiteSettingsModel.defaultId) {
              return SiteSettingsModel.fromJson(row);
            }
          }
          return SiteSettingsModel.fromJson(rows.first);
        });
  }

  @override
  Future<void> updateSettings({
    required String siteName,
    required String slogan,
    required String logoUrl,
  }) async {
    await _client.from('site_settings').upsert(<String, dynamic>{
      'id': SiteSettingsModel.defaultId,
      'site_name': siteName,
      'slogan': slogan,
      'logo_url': logoUrl,
    });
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
    await _client
        .from('banners')
        .update(<String, dynamic>{
          'title': title,
          'subtitle': subtitle,
          'image_url': imageUrl,
          'target_line_id': targetLineId,
          'is_active': isActive,
        })
        .eq('id', id);
  }

  @override
  Future<void> createBanner({
    required String title,
    required String subtitle,
    required String imageUrl,
    String? targetLineId,
    required bool isActive,
  }) async {
    await _client.from('banners').insert(<String, dynamic>{
      'id': _newId('banner'),
      'title': title,
      'subtitle': subtitle,
      'image_url': imageUrl,
      'target_line_id': targetLineId,
      'is_active': isActive,
    });
  }

  @override
  Future<void> deleteBanner(String id) async {
    await _client.from('banners').delete().eq('id', id);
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
    final Map<String, dynamic> payload = <String, dynamic>{};
    if (sku != null) payload['sku'] = sku;
    if (lineId != null) payload['line_id'] = lineId;
    if (title != null) payload['title'] = title;
    if (vendorName != null) payload['vendor_name'] = vendorName;
    if (size != null) payload['size'] = size;
    if (description != null) payload['description'] = description;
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
    await _client.from('products').insert(<String, dynamic>{
      'id': _newId('prd'),
      'sku': sku,
      'line_id': lineId,
      'vendor_name': vendorName,
      'title': title,
      'size': size,
      'description': description,
      'price': price,
      'image_url': imageUrl,
      'in_stock': inStock,
    });
  }

  @override
  Future<void> deleteProduct(String id) async {
    await _client.from('products').delete().eq('id', id);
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
    await _client.from('product_lines').insert(<String, dynamic>{
      'id': id,
      'name': name,
      'slug': slug,
      'sort_order': sortOrder,
      'is_active': isActive,
    });
  }

  @override
  Future<void> updateProductLine({
    required String id,
    required String name,
    required String slug,
    required int sortOrder,
    required bool isActive,
  }) async {
    await _client
        .from('product_lines')
        .update(<String, dynamic>{
          'name': name,
          'slug': slug,
          'sort_order': sortOrder,
          'is_active': isActive,
        })
        .eq('id', id);
  }

  @override
  Future<void> deleteProductLine(String id) async {
    // Banners keep working: their line link is cleared.
    await _client
        .from('banners')
        .update(<String, dynamic>{'target_line_id': null})
        .eq('target_line_id', id);
    // Products of this line are removed with it.
    await _client.from('products').delete().eq('line_id', id);
    await _client.from('product_lines').delete().eq('id', id);
  }

  // ---- Vendor --------------------------------------------------

  @override
  Future<void> renameVendor({required String from, required String to}) async {
    await _client
        .from('products')
        .update(<String, dynamic>{'vendor_name': to})
        .eq('vendor_name', from);
  }
}
