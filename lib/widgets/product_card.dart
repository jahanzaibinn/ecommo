// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HardwareKeyboard;
import 'package:get/get.dart';

import '../controllers/cart_controller.dart';
import '../core/app_theme.dart';
import '../core/format.dart';
import '../core/line_style.dart';
import '../core/open_new_tab.dart';
import '../core/ui_helpers.dart';
import '../models/product_model.dart';
import '../routes/app_pages.dart';
import 'resha_image.dart';

/// Product card for the home grid.
///
/// The card height is fixed by the grid, so the text area uses short,
/// ellipsised lines and the image takes the remaining space. Raw SKU codes
/// and "Best for" stay off the card; they live on the detail page.
class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, required this.lineSlug});

  final ProductModel product;
  final String? lineSlug;

  /// Opens the product page. Ctrl+click (Cmd+click on Mac) on the web opens
  /// the same page in a new browser tab.
  void _openProduct() {
    final String route = AppRoutes.product(product.id);
    final bool newTab =
        HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isMetaPressed;
    if (newTab) {
      final Uri base = Uri.base;
      final String page = '${base.scheme}://${base.authority}${base.path}';
      if (openInNewTab('$page#$route')) return;
    }
    Get.toNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final LineStyle style = lineStyleForSlug(lineSlug);
    final CartController cart = Get.find<CartController>();
    final bool hasPrice = product.price != null;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _openProduct,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    ReshaImage(
                      url: product.imageUrl,
                      icon: style.icon,
                      tint: style.tint,
                      accent: style.accent,
                      label: product.title,
                    ),
                    if (!product.inStock)
                      const Positioned(
                        top: 8,
                        right: 8,
                        child: _Pill(
                          text: 'Out of stock',
                          background: AppColors.dangerSoft,
                          foreground: AppColors.danger,
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    if (product.description.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 3),
                      Text(
                        product.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                    const SizedBox(height: 3),
                    Text(
                      product.size.isEmpty
                          ? 'Size: —'
                          : 'Size: ${product.size}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.bagasseLight,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Icon(
                                Icons.storefront_rounded,
                                size: 13,
                                color: AppColors.bambooDark,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  product.vendorName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.bambooDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      Money.format(product.price),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: hasPrice ? AppColors.ink : AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 38,
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: product.inStock
                              ? () {
                                  cart.add(product.id);
                                  showStatusMessage(
                                    context,
                                    'Added "${product.title}" to cart',
                                  );
                                }
                              : null,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          icon: const Icon(
                            Icons.add_shopping_cart_rounded,
                            size: 16,
                          ),
                          label: Text(
                            product.inStock ? 'Add to Cart' : 'Unavailable',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.text,
    required this.background,
    required this.foreground,
  });

  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 130),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.3,
          color: foreground,
        ),
      ),
    );
  }
}
