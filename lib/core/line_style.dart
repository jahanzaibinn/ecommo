// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import 'app_theme.dart';

/// Colours and icon for one product line. Used by image fallbacks and tags.
class LineStyle {
  const LineStyle({
    required this.icon,
    required this.tint,
    required this.accent,
  });

  final IconData icon;
  final Color tint;
  final Color accent;
}

/// Picks a style from the product line slug. Unknown slugs get a neutral eco
/// style, so new lines added in the database still look fine.
LineStyle lineStyleForSlug(String? slug) {
  switch ((slug ?? '').toLowerCase()) {
    case 'bamboo':
      return const LineStyle(
        icon: Icons.local_cafe_rounded,
        tint: AppColors.bagasse,
        accent: AppColors.bambooDark,
      );
    case 'sugarcane-bagasse':
      return const LineStyle(
        icon: Icons.restaurant_rounded,
        tint: Color(0xFFEFE6D2),
        accent: Color(0xFF9A7B45),
      );
    case 'textile-leftovers':
      return const LineStyle(
        icon: Icons.shopping_bag_rounded,
        tint: Color(0xFFDCE6E1),
        accent: AppColors.sageDark,
      );
    default:
      return const LineStyle(
        icon: Icons.eco_rounded,
        tint: AppColors.bagasseLight,
        accent: AppColors.bambooDark,
      );
  }
}

/// Picks a style from a product line id. Seed ids look like `line-bamboo`.
LineStyle lineStyleForId(String? lineId) {
  final String key = (lineId ?? '').toLowerCase();
  if (key.contains('bamboo')) return lineStyleForSlug('bamboo');
  if (key.contains('bagasse')) return lineStyleForSlug('sugarcane-bagasse');
  if (key.contains('textile')) return lineStyleForSlug('textile-leftovers');
  return lineStyleForSlug(null);
}
