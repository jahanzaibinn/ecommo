// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/cart_controller.dart';
import '../controllers/catalog_controller.dart';
import '../core/app_theme.dart';
import '../core/format.dart';
import '../core/line_style.dart';
import '../core/ui_helpers.dart';
import '../models/product_line_model.dart';
import '../models/product_model.dart';
import '../routes/app_pages.dart';
import '../widgets/navbar.dart';
import '../widgets/resha_image.dart';

/// Product detail page (`/product/:id`). Shows live product data.
class ProductDetailView extends StatefulWidget {
  const ProductDetailView({super.key});

  @override
  State<ProductDetailView> createState() => _ProductDetailViewState();
}

class _ProductDetailViewState extends State<ProductDetailView> {
  final CatalogController _catalog = Get.find<CatalogController>();
  final CartController _cart = Get.find<CartController>();
  int _quantity = 1;
  String _lastProductId = '';

  @override
  Widget build(BuildContext context) {
    final String id = Get.parameters['id'] ?? '';
    if (id != _lastProductId) {
      _lastProductId = id;
      _quantity = 1;
    }
    final ThemeData theme = Theme.of(context);

    return SelectionArea(
      child: Scaffold(
        body: Column(
          children: <Widget>[
            const ReshaNavbar(showSearch: false, showBack: true),
            Expanded(
              child: Obx(() {
                final ProductModel? product = _catalog.productById(id);
                if (product == null) {
                  if (_catalog.isLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.bamboo),
                    );
                  }
                  return _NotFound(
                    onBack: () => Get.offAllNamed(AppRoutes.home),
                  );
                }

                final ProductLineModel? line = _catalog.lineById(
                  product.lineId,
                );
                final LineStyle style = lineStyleForSlug(line?.slug);

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1100),
                      child: LayoutBuilder(
                        builder:
                            (BuildContext context, BoxConstraints constraints) {
                              final bool wide = constraints.maxWidth >= 820;
                              final Widget imagePane = _ImagePane(
                                product: product,
                                style: style,
                              );
                              final Widget detailsPane = _buildDetails(
                                context: context,
                                theme: theme,
                                product: product,
                                line: line,
                                wide: wide,
                              );

                              if (wide) {
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Expanded(flex: 5, child: imagePane),
                                    const SizedBox(width: 28),
                                    Expanded(flex: 6, child: detailsPane),
                                  ],
                                );
                              }
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  imagePane,
                                  const SizedBox(height: 20),
                                  detailsPane,
                                ],
                              );
                            },
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetails({
    required BuildContext context,
    required ThemeData theme,
    required ProductModel product,
    required ProductLineModel? line,
    required bool wide,
  }) {
    final bool hasPrice = product.price != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            _Tag(
              label: '${line?.name ?? _catalog.siteName.value} line',
              background: AppColors.bagasseLight,
              foreground: AppColors.bambooDark,
            ),
            _Tag(
              label: product.inStock ? 'In stock' : 'Out of stock',
              background: product.inStock
                  ? const Color(0xFFE6F0EA)
                  : AppColors.dangerSoft,
              foreground: product.inStock
                  ? AppColors.sageDark
                  : AppColors.danger,
            ),
            _Tag(
              label: product.sku,
              background: Colors.white,
              foreground: AppColors.ink,
              outlined: true,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          product.title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontSize: wide ? 30 : 24,
          ),
        ),
        if (product.description.isNotEmpty) ...<Widget>[
          const SizedBox(height: 10),
          Text(
            product.description,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
          ),
        ],
        const SizedBox(height: 12),
        _InfoRow(
          icon: Icons.straighten_rounded,
          label: 'Size',
          value: product.size.isEmpty ? 'Not set' : product.size,
        ),
        if (product.bestFor.isNotEmpty) ...<Widget>[
          const SizedBox(height: 6),
          _InfoRow(
            icon: Icons.favorite_border_rounded,
            label: 'Best for',
            value: product.bestFor,
          ),
        ],
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.bagasseLight,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.storefront_rounded,
                size: 15,
                color: AppColors.bambooDark,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Vendor: ${product.vendorName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.bambooDark,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          Money.format(product.price),
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w900,
            fontSize: wide ? 30 : 26,
            color: hasPrice ? AppColors.ink : AppColors.muted,
          ),
        ),
        if (!hasPrice)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Price will be confirmed by ${_catalog.siteName.value} after you order.',
              style: theme.textTheme.bodySmall,
            ),
          ),
        const SizedBox(height: 18),
        Row(
          children: <Widget>[
            Text('Quantity', style: theme.textTheme.titleSmall),
            const SizedBox(width: 14),
            _RoundButton(
              icon: Icons.remove_rounded,
              tooltip: 'Decrease quantity',
              onTap: () =>
                  setState(() => _quantity = _quantity > 1 ? _quantity - 1 : 1),
            ),
            SizedBox(
              width: 40,
              child: Text(
                '$_quantity',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: AppColors.ink,
                ),
              ),
            ),
            _RoundButton(
              icon: Icons.add_rounded,
              tooltip: 'Increase quantity',
              onTap: () => setState(
                () => _quantity = _quantity < 99 ? _quantity + 1 : 99,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            FilledButton.icon(
              onPressed: product.inStock
                  ? () {
                      _cart.add(product.id, quantity: _quantity);
                      showStatusMessage(
                        context,
                        'Added $_quantity × "${product.title}" to cart',
                      );
                    }
                  : null,
              icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
              label: Text(product.inStock ? 'Add to Cart' : 'Out of stock'),
            ),
            OutlinedButton.icon(
              onPressed: () => Get.toNamed(AppRoutes.cart),
              icon: const Icon(Icons.shopping_bag_outlined, size: 18),
              label: Text('View cart (${_cart.totalCount})'),
            ),
          ],
        ),
      ],
    );
  }
}

class _ImagePane extends StatelessWidget {
  const _ImagePane({required this.product, required this.style});

  final ProductModel product;
  final LineStyle style;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outline),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.06),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: AspectRatio(
        aspectRatio: 1,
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
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  product.sku,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({
    required this.label,
    required this.background,
    required this.foreground,
    this.outlined = false,
  });

  final String label;
  final Color background;
  final Color foreground;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: outlined ? Border.all(color: AppColors.outline) : null,
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
          color: foreground,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 17, color: AppColors.muted),
        const SizedBox(width: 8),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: <InlineSpan>[
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                TextSpan(
                  text: value,
                  style: const TextStyle(color: AppColors.muted),
                ),
              ],
            ),
            style: const TextStyle(fontSize: 13.5, height: 1.35),
          ),
        ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: const CircleBorder(side: BorderSide(color: AppColors.outline)),
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(icon, size: 18, color: AppColors.ink),
          ),
        ),
      ),
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: AppColors.bagasseLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.search_off_rounded,
                  size: 28,
                  color: AppColors.bambooDark,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Product not found',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontSize: 19),
              ),
              const SizedBox(height: 6),
              const Text(
                'This product may have been removed from the catalog.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: onBack,
                icon: const Icon(Icons.storefront_outlined, size: 17),
                label: const Text('Back to store'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
