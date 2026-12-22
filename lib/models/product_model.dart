import 'json_helpers.dart';

/// A single Resha product.
///
/// [price] is null when the price is not set yet. The UI shows "Price TBD".
/// [description] is the clean customer text shown on product cards.
/// [bestFor] is an optional detail shown only on the product detail page.
class ProductModel {
  const ProductModel({
    required this.id,
    required this.sku,
    required this.lineId,
    this.vendorName = 'Resha',
    required this.title,
    this.size = '',
    this.description = '',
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
  final String description;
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
      description: readString(json['description']),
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
      'description': description,
      'best_for': bestFor,
      'price': price,
      'image_url': imageUrl,
      'in_stock': inStock,
    };
  }

  /// Returns a copy. Set [clearPrice] to true to set the price to null.
  ProductModel copyWith({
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
  }) {
    return ProductModel(
      id: id,
      sku: sku ?? this.sku,
      lineId: lineId ?? this.lineId,
      vendorName: vendorName ?? this.vendorName,
      title: title ?? this.title,
      size: size ?? this.size,
      description: description ?? this.description,
      bestFor: bestFor,
      price: clearPrice ? null : (price ?? this.price),
      imageUrl: imageUrl ?? this.imageUrl,
      inStock: inStock ?? this.inStock,
    );
  }
}
