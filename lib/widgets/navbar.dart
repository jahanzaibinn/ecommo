// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/cart_controller.dart';
import '../controllers/catalog_controller.dart';
import '../core/app_theme.dart';
import '../routes/app_pages.dart';

/// Top bar with the Resha brand, live search, cart badge and admin link.
///
/// Wide screens use one row. Narrow screens put the search bar on a second
/// row, so nothing can overflow.
class ReshaNavbar extends StatelessWidget {
  const ReshaNavbar({
    super.key,
    this.showSearch = true,
    this.showBack = false,
    this.onCartTap,
    this.onAdminTap,
  });

  final bool showSearch;
  final bool showBack;
  final VoidCallback? onCartTap;
  final VoidCallback? onAdminTap;

  @override
  Widget build(BuildContext context) {
    final CatalogController catalog = Get.find<CatalogController>();
    final CartController cart = Get.find<CartController>();

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: AppColors.outline)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool wide = constraints.maxWidth >= 860;
              final Widget brand = _Brand(showBack: showBack);
              final Widget actions = Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  _CartButton(
                    cart: cart,
                    onTap: onCartTap ?? _defaultCartTap,
                  ),
                  const SizedBox(width: 6),
                  _AdminButton(onTap: onAdminTap ?? _defaultAdminTap),
                ],
              );

              if (wide) {
                return Row(
                  children: <Widget>[
                    brand,
                    const SizedBox(width: 20),
                    if (showSearch)
                      Expanded(child: _NavbarSearch(catalog: catalog))
                    else
                      const Spacer(),
                    const SizedBox(width: 16),
                    actions,
                  ],
                );
              }

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(child: brand),
                      actions,
                    ],
                  ),
                  if (showSearch)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: _NavbarSearch(catalog: catalog),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  static void _defaultCartTap() {
    if (Get.currentRoute != AppRoutes.cart) {
      Get.toNamed(AppRoutes.cart);
    }
  }

  static void _defaultAdminTap() {
    if (Get.currentRoute != AppRoutes.admin) {
      Get.toNamed(AppRoutes.admin);
    }
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.showBack});

  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (showBack)
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: IconButton(
              tooltip: 'Back',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () {
                final NavigatorState navigator = Navigator.of(context);
                if (navigator.canPop()) {
                  navigator.pop();
                } else {
                  Get.offAllNamed(AppRoutes.home);
                }
              },
            ),
          ),
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[AppColors.bamboo, AppColors.bambooDark],
            ),
          ),
          child: const Text(
            'R',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 20,
              height: 1,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'Resha',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 21,
                  letterSpacing: -0.6,
                  height: 1.1,
                  color: AppColors.ink,
                ),
              ),
              const Text(
                "Made from what's left behind",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NavbarSearch extends StatefulWidget {
  const _NavbarSearch({required this.catalog});

  final CatalogController catalog;

  @override
  State<_NavbarSearch> createState() => _NavbarSearchState();
}

class _NavbarSearchState extends State<_NavbarSearch> {
  late final TextEditingController _controller;
  Worker? _worker;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.catalog.searchQuery.value);
    // Keep the field in sync when the query is cleared from outside
    // (for example by a banner button or the "Clear filters" button).
    _worker = ever<String>(widget.catalog.searchQuery, (String value) {
      if (value != _controller.text) {
        _controller.value = TextEditingValue(
          text: value,
          selection: TextSelection.collapsed(offset: value.length),
        );
      }
    });
  }

  @override
  void dispose() {
    _worker?.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _controller,
      builder: (BuildContext context, TextEditingValue value, Widget? child) {
        return TextField(
          controller: _controller,
          textInputAction: TextInputAction.search,
          onChanged: widget.catalog.setSearchQuery,
          decoration: InputDecoration(
            hintText: 'Search by title, SKU or "best for"…',
            prefixIcon: const Icon(Icons.search_rounded, color: AppColors.muted),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: () {
                      _controller.clear();
                      widget.catalog.setSearchQuery('');
                    },
                  ),
            isDense: true,
          ),
        );
      },
    );
  }
}

class _CartButton extends StatelessWidget {
  const _CartButton({required this.cart, required this.onTap});

  final CartController cart;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final int count = cart.totalCount;
      return Tooltip(
        message: 'Cart ($count)',
        child: Material(
          color: Colors.white,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
            side: const BorderSide(color: AppColors.outline),
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Badge(
                    label: Text(count > 99 ? '99+' : '$count'),
                    isLabelVisible: count > 0,
                    backgroundColor: AppColors.bamboo,
                    textColor: Colors.white,
                    child: const Icon(
                      Icons.shopping_bag_outlined,
                      size: 20,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Cart',
                    maxLines: 1,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}

class _AdminButton extends StatelessWidget {
  const _AdminButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool active = Get.currentRoute == AppRoutes.admin;
    final Color foreground = active ? Colors.white : AppColors.ink;
    return Tooltip(
      message: 'Admin panel',
      child: Material(
        color: active ? AppColors.ink : Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
          side: BorderSide(
            color: active ? AppColors.ink : AppColors.outline,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(Icons.tune_rounded, size: 18, color: foreground),
                const SizedBox(width: 6),
                Text(
                  'Admin',
                  maxLines: 1,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: foreground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
