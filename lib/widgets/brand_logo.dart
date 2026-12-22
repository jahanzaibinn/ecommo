// ignore_for_file: deprecated_member_use
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Brand logo with a fixed slot size.
///
/// Any image, no matter how big, is scaled to fit inside [height] x
/// [maxWidth] with its shape kept. A missing or broken image shows the
/// default gradient badge with the first letter of [name].
class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    required this.logoUrl,
    required this.name,
    this.height = 40,
    this.maxWidth = 150,
  });

  final String logoUrl;
  final String name;
  final double height;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final Widget? image = _buildImage();
    if (image == null) return _badge();
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: height),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height * 0.25),
        child: image,
      ),
    );
  }

  Widget? _buildImage() {
    final String url = logoUrl.trim();
    if (url.isEmpty) return null;
    if (url.startsWith('data:image')) {
      final Uint8List? bytes = _decodeDataUrl(url);
      if (bytes == null) return null;
      return Image.memory(
        bytes,
        height: height,
        fit: BoxFit.contain,
        errorBuilder: (BuildContext context, Object error, StackTrace? stack) =>
            _badge(),
      );
    }
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return Image.network(
        url,
        height: height,
        fit: BoxFit.contain,
        errorBuilder: (BuildContext context, Object error, StackTrace? stack) =>
            _badge(),
      );
    }
    if (url.startsWith('assets/')) {
      return Image.asset(
        url,
        height: height,
        fit: BoxFit.contain,
        errorBuilder: (BuildContext context, Object error, StackTrace? stack) =>
            _badge(),
      );
    }
    return null;
  }

  static Uint8List? _decodeDataUrl(String url) {
    final int comma = url.indexOf(',');
    if (comma < 0) return null;
    final String header = url.substring(0, comma);
    if (!header.contains(';base64')) return null;
    try {
      return base64Decode(url.substring(comma + 1));
    } catch (_) {
      return null;
    }
  }

  Widget _badge() {
    final String trimmed = name.trim();
    final String letter = trimmed.isEmpty ? 'R' : trimmed[0].toUpperCase();
    return Container(
      width: height,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(height * 0.3),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.bamboo, AppColors.bambooDark],
        ),
      ),
      child: Text(
        letter,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: height * 0.5,
          height: 1,
        ),
      ),
    );
  }
}
