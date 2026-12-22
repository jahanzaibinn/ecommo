// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/cart_controller.dart';
import '../core/app_theme.dart';
import '../routes/app_pages.dart';
import '../widgets/cart_panel.dart';
import '../widgets/navbar.dart';

/// Cart page (`/cart`). Uses the same [CartPanel] as the cart drawer.
class CartView extends StatelessWidget {
  const CartView({super.key});

  @override
  Widget build(BuildContext context) {
    final CartController cart = Get.find<CartController>();
    final ThemeData theme = Theme.of(context);

    return SelectionArea(
      child: Scaffold(
        body: Column(
          children: <Widget>[
            const ReshaNavbar(showSearch: false, showBack: true),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 22, 16, 40),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Obx(
                          () => Text(
                            'Your cart (${cart.totalCount})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontSize: 24,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Prices and totals update live when the catalog changes.',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.outline),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: AppColors.ink.withValues(alpha: 0.05),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: CartPanel(
                            compact: false,
                            onBrowse: () => Get.offAllNamed(AppRoutes.home),
                          ),
                        ),
                      ],
                    ),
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
