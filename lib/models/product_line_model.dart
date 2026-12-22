import 'json_helpers.dart';

/// A product line groups products. Example: Bamboo, Sugarcane Bagasse.
class ProductLineModel {
  const ProductLineModel({
    required this.id,
    required this.name,
    required this.slug,
    this.sortOrder = 0,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String slug;
  final int sortOrder;
  final bool isActive;

  /// Builds a model from a database row. Unknown fields get safe defaults.
  factory ProductLineModel.fromJson(Map<String, dynamic> json) {
    return ProductLineModel(
      id: readString(json['id']),
      name: readString(json['name'], fallback: 'Unnamed line'),
      slug: readString(json['slug'], fallback: 'line'),
      sortOrder: readInt(json['sort_order']),
      isActive: readBool(json['is_active'], fallback: true),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'slug': slug,
      'sort_order': sortOrder,
      'is_active': isActive,
    };
  }

  ProductLineModel copyWith({
    String? name,
    String? slug,
    int? sortOrder,
    bool? isActive,
  }) {
    return ProductLineModel(
      id: id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
    );
  }
}
