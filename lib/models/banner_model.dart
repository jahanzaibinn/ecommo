import 'json_helpers.dart';

/// A hero banner on the storefront home page.
///
/// [targetLineId] is optional. When set, the banner button filters the grid
/// to that product line.
class BannerModel {
  const BannerModel({
    required this.id,
    required this.title,
    this.subtitle = '',
    this.imageUrl = '',
    this.targetLineId,
    this.isActive = true,
  });

  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final String? targetLineId;
  final bool isActive;

  /// Builds a model from a database row. Bad values fall back safely.
  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: readString(json['id']),
      title: readString(json['title'], fallback: 'Resha'),
      subtitle: readString(json['subtitle']),
      imageUrl: readString(json['image_url']),
      targetLineId: readNullableString(json['target_line_id']),
      isActive: readBool(json['is_active'], fallback: true),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'image_url': imageUrl,
      'target_line_id': targetLineId,
      'is_active': isActive,
    };
  }

  /// Returns a copy. Set [clearTargetLine] to true to remove the line link.
  BannerModel copyWith({
    String? title,
    String? subtitle,
    String? imageUrl,
    String? targetLineId,
    bool clearTargetLine = false,
    bool? isActive,
  }) {
    return BannerModel(
      id: id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      imageUrl: imageUrl ?? this.imageUrl,
      targetLineId:
          clearTargetLine ? null : (targetLineId ?? this.targetLineId),
      isActive: isActive ?? this.isActive,
    );
  }
}
