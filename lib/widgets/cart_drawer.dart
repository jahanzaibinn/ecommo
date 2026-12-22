// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/cart_controller.dart';
import 'cart_panel.dart';

/// Right-side cart drawer. Opens from the navbar cart button on the home page.
class CartDrawer extends StatelessWidget {
  const CartDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final CartController cart = Get.find<CartController>();
    final ThemeData theme = Theme.of(context);
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final double drawerWidth = screenWidth * 0.92 > 420
        ? 420
        : screenWidth * 0.92;

    return Drawer(
      width: drawerWidth,
      child: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Obx(
                      () => Text(
                        'Your cart (${cart.totalCount})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLarge?.copyWith(fontSize: 19),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close cart',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: CartPanel(
                  compact: true,
                  onBrowse: () {
                    if (Get.currentRoute != '/') {
                      Get.offAllNamed('/');
                    } else {
                      Get.back();
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
