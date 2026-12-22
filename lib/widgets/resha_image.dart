// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Shows an image from a network URL or a bundled asset.
///
/// Any failure (empty URL, bad URL, slow network, missing asset) shows a
/// clean fallback panel. It never throws and never shows a broken icon.
class ReshaImage extends StatelessWidget {
  const ReshaImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.icon = Icons.eco_rounded,
    this.tint = AppColors.bagasse,
    this.accent = AppColors.bambooDark,
    this.label = '',
  });

  /// `https://...` or `http://...` loads from the network. Any other text is
  /// treated as a bundled asset path, for example `assets/images/x.jpg`.
  final String url;
  final BoxFit fit;
  final IconData icon;
  final Color tint;
  final Color accent;
  final String label;

  @override
  Widget build(BuildContext context) {
    final String source = url.trim();
    if (source.isEmpty) return _fallback();

    final String lower = source.toLowerCase();
    if (lower.startsWith('http://') || lower.startsWith('https://')) {
      return Image.network(
        source,
        fit: fit,
        errorBuilder:
            (BuildContext context, Object error, StackTrace? stackTrace) =>
                _fallback(),
        loadingBuilder: (
          BuildContext context,
          Widget child,
          ImageChunkEvent? progress,
        ) {
          if (progress == null) return child;
          return _loading();
        },
      );
    }

    return Image.asset(
      source,
      fit: fit,
      errorBuilder:
          (BuildContext context, Object error, StackTrace? stackTrace) =>
              _fallback(),
    );
  }

  Widget _fallback() {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double maxW = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 220;
        final double maxH = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : 220;
        final double side = maxW < maxH ? maxW : maxH;

        // Small thumbnails (cart rows, admin cards): icon in a circle only.
        if (side < 90) {
          final double circle = side * 0.72;
          return Center(
            child: Container(
              width: circle,
              height: circle,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.72),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: side * 0.4, color: accent),
            ),
          );
        }

        final bool showLabel = label.trim().isNotEmpty && maxW >= 140;
        final double circle = showLabel ? 52 : 44;
        final double iconSize = showLabel ? 26 : 22;

        // FittedBox scales the panel down when the area is short, so this
        // fallback can never overflow.
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxW - 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: circle,
                      height: circle,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.72),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: iconSize, color: accent),
                    ),
                    if (showLabel) ...<Widget>[
                      const SizedBox(height: 8),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: accent,
                          fontWeight: FontWeight.w700,
                          fontSize: maxW < 180 ? 11 : 12.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _loading() {
    return ColoredBox(
      color: AppColors.bagasseLight,
      child: Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.bamboo.withValues(alpha: 0.7),
          ),
        ),
      ),
    );
  }
}
