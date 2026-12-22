// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/cart_controller.dart';
import '../controllers/catalog_controller.dart';
import '../core/app_theme.dart';
import '../core/format.dart';
import '../core/line_style.dart';
import '../core/ui_helpers.dart';
import '../models/product_model.dart';
import '../routes/app_pages.dart';
import 'resha_image.dart';

/// Cart contents: lines, live subtotal and the mock "Place Order" button.
///
/// Used in two places:
/// - the cart drawer ([compact] true, list scrolls inside the drawer)
/// - the /cart page ([compact] false, page scrolls as one view)
class CartPanel extends StatelessWidget {
  const CartPanel({super.key, this.compact = false, required this.onBrowse});

  final bool compact;

  /// Called by the "Browse products" button on the empty cart.
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final CartController cart = Get.find<CartController>();
    final ThemeData theme = Theme.of(context);

    return Obx(() {
      final String brand = Get.find<CatalogController>().siteName.value;
      final List<CartLine> lines = cart.lines;
      if (lines.isEmpty) {
        return Center(
          child: SingleChildScrollView(
            child: _EmptyCart(compact: compact, onBrowse: onBrowse),
          ),
        );
      }

      final Widget list = ListView.separated(
        shrinkWrap: !compact,
        physics: compact
            ? const ClampingScrollPhysics()
            : const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: lines.length,
        separatorBuilder: (BuildContext context, int index) =>
            const Divider(height: 20),
        itemBuilder: (BuildContext context, int index) {
          return _CartLineRow(line: lines[index], cart: cart);
        },
      );

      final int lineCount = lines.length;
      final bool allTbd = cart.allTbd;
      final bool hasTbd = cart.hasTbdItems;

      return Column(
        mainAxisSize: compact ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (compact) Expanded(child: list) else list,
          const Divider(height: 24),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Subtotal (${lineCount == 1 ? '1 line' : '$lineCount lines'})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                allTbd ? Money.tbd : Money.format(cart.subtotal),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: allTbd ? AppColors.muted : AppColors.ink,
                ),
              ),
            ],
          ),
          if (hasTbd)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                allTbd
                    ? 'All items show "Price TBD". $brand will confirm the price after you order.'
                    : '${cart.tbdUnitCount} item(s) show "Price TBD" and are not in the subtotal. $brand will confirm those prices after you order.',
                style: theme.textTheme.bodySmall,
              ),
            ),
          const SizedBox(height: 14),
          SizedBox(
            height: 46,
            child: FilledButton.icon(
              onPressed: () => _showOrderDialog(context, cart, lines),
              icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
              label: const Text(
                'Place Order (mock)',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          if (compact) ...<Widget>[
            const SizedBox(height: 10),
            SizedBox(
              height: 42,
              child: OutlinedButton.icon(
                onPressed: () {
                  Get.back();
                  Get.toNamed(AppRoutes.cart);
                },
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: const Text(
                  'View full cart',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ],
      );
    });
  }
}

/// Shows a mock order confirmation. No payment is taken and no order is sent.
Future<void> _showOrderDialog(
  BuildContext context,
  CartController cart,
  List<CartLine> lines,
) async {
  final int itemCount = lines.fold(
    0,
    (int sum, CartLine line) => sum + line.quantity,
  );
  final double subtotal = cart.subtotal;
  final bool allTbd = cart.allTbd;
  final bool hasTbd = cart.hasTbdItems;
  final int tbdUnits = cart.tbdUnitCount;
  final int suffix = DateTime.now().millisecondsSinceEpoch % 1000000;
  final String orderId = 'RSH-${suffix.toString().padLeft(6, '0')}';
  final String brand = Get.find<CatalogController>().siteName.value;

  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        scrollable: true,
        title: const Text('Place this order?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Order ID: $orderId'),
            const SizedBox(height: 8),
            Text('Items: $itemCount'),
            const SizedBox(height: 4),
            Text('Subtotal: ${allTbd ? Money.tbd : Money.format(subtotal)}'),
            if (hasTbd && !allTbd) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                'Plus $tbdUnits unit(s) with Price TBD. $brand will confirm those prices.',
              ),
            ],
            const SizedBox(height: 12),
            const Text(
              'This is a prototype. No payment is taken and no order is sent.',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Confirm order'),
          ),
        ],
      );
    },
  );

  if (confirmed == true) {
    cart.clear();
    if (!context.mounted) return;
    showStatusMessage(context, 'Order $orderId confirmed (demo). Thank you!');
  }
}

class _CartLineRow extends StatelessWidget {
  const _CartLineRow({required this.line, required this.cart});

  final CartLine line;
  final CartController cart;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ProductModel product = line.product;
    final LineStyle style = lineStyleForId(product.lineId);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 56,
            height: 56,
            child: ReshaImage(
              url: product.imageUrl,
              icon: style.icon,
              tint: style.tint,
              accent: style.accent,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                product.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 2),
              Text(
                product.size.isEmpty
                    ? product.sku
                    : '${product.sku} · ${product.size}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 2),
              Text(
                product.inStock
                    ? Money.format(product.price)
                    : 'Out of stock (${Money.format(product.price)})',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: product.price == null
                      ? AppColors.muted
                      : (product.inStock ? AppColors.ink : AppColors.danger),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  _QtyButton(
                    icon: Icons.remove_rounded,
                    tooltip: 'Decrease quantity',
                    onTap: () => cart.decrement(product.id),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      '${line.quantity}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  _QtyButton(
                    icon: Icons.add_rounded,
                    tooltip: 'Increase quantity',
                    onTap: () => cart.increment(product.id),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: 'Remove item',
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 32,
                      height: 32,
                    ),
                    iconSize: 18,
                    color: AppColors.muted,
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () => cart.remove(product.id),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({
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
            width: 30,
            height: 30,
            child: Icon(icon, size: 16, color: AppColors.ink),
          ),
        ),
      ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart({required this.compact, required this.onBrowse});

  final bool compact;
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 68,
            height: 68,
            decoration: const BoxDecoration(
              color: AppColors.bagasseLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              size: 30,
              color: AppColors.bambooDark,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Your cart is empty',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Add cups, plates, pouches or bags made from what is left behind.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: onBrowse,
            icon: const Icon(Icons.storefront_outlined, size: 18),
            label: Text(compact ? 'Keep shopping' : 'Browse products'),
          ),
        ],
      ),
    );
  }
}
