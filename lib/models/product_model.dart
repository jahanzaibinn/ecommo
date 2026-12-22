import 'json_helpers.dart';

/// A single Resha product.
///
/// [price] is null when the price is not set yet. The UI shows "Price TBD".
class ProductModel {
  const ProductModel({
    required this.id,
    required this.sku,
    required this.lineId,
    this.vendorName = 'Resha',
    required this.title,
    this.size = '',
    this.bestFor = '',
    this.price,
    this.imageUrl = '',
    this.inStock = true,
  });

  final String id;
  final String sku;
  final String lineId;
  final String vendorName;
  final String title;
  final String size;
  final String bestFor;
  final double? price;
  final String imageUrl;
  final bool inStock;

  /// Builds a model from a database row. Bad values fall back safely.
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: readString(json['id']),
      sku: readString(json['sku'], fallback: 'SKU-TBD'),
      lineId: readString(json['line_id']),
      vendorName: readString(json['vendor_name'], fallback: 'Resha'),
      title: readString(json['title'], fallback: 'Untitled product'),
      size: readString(json['size']),
      bestFor: readString(json['best_for']),
      price: readNullableDouble(json['price']),
      imageUrl: readString(json['image_url']),
      inStock: readBool(json['in_stock'], fallback: true),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'sku': sku,
      'line_id': lineId,
      'vendor_name': vendorName,
      'title': title,
      'size': size,
      'best_for': bestFor,
      'price': price,
      'image_url': imageUrl,
      'in_stock': inStock,
    };
  }

  /// Returns a copy. Set [clearPrice] to true to set the price to null.
  ProductModel copyWith({
    String? title,
    String? vendorName,
    double? price,
    bool clearPrice = false,
    String? imageUrl,
    bool? inStock,
  }) {
    return ProductModel(
      id: id,
      sku: sku,
      lineId: lineId,
      vendorName: vendorName ?? this.vendorName,
      title: title ?? this.title,
      size: size,
      bestFor: bestFor,
      price: clearPrice ? null : (price ?? this.price),
      imageUrl: imageUrl ?? this.imageUrl,
      inStock: inStock ?? this.inStock,
    );
  }
}
