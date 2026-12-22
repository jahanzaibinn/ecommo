// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show SliverConstraints;
import 'package:get/get.dart';

import '../controllers/catalog_controller.dart';
import '../core/app_theme.dart';
import '../models/banner_model.dart';
import '../models/product_line_model.dart';
import '../models/product_model.dart';
import '../widgets/banner_carousel.dart';
import '../widgets/cart_drawer.dart';
import '../widgets/navbar.dart';
import '../widgets/product_card.dart';

/// Storefront home page: live hero carousel, line chips and product grid.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      endDrawer: const CartDrawer(),
      body: SelectionArea(
        child: Column(
          children: <Widget>[
            Builder(
              builder: (BuildContext navContext) => ReshaNavbar(
                onCartTap: () => Scaffold.of(navContext).openEndDrawer(),
              ),
            ),
            const Expanded(child: _HomeBody()),
          ],
        ),
      ),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody();

  @override
  Widget build(BuildContext context) {
    final CatalogController controller = Get.find<CatalogController>();
    final ThemeData theme = Theme.of(context);

    return Obx(() {
      final List<BannerModel> bannerList = controller.activeBanners;
      final List<ProductLineModel> lines = controller.productLines;
      final List<ProductModel> visible = controller.visibleProducts;
      final bool loading = controller.isLoading.value;
      final String error = controller.errorMessage.value;
      final String? selectedLine = controller.selectedLineId.value;
      final bool searching = controller.searchQuery.value.trim().isNotEmpty;

      final String heading = searching
          ? 'Search results'
          : (selectedLine == null
                ? 'All products'
                : '${controller.lineName(selectedLine)} line');
      final int itemCount = visible.length;

      return CustomScrollView(
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: _Centered(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: BannerCarousel(
                banners: bannerList,
                lineNameOf: controller.lineName,
                slogan: controller.slogan.value,
                onShopLine: controller.selectLine,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: _LineChips(controller: controller, lines: lines),
          ),
          SliverToBoxAdapter(
            child: _Centered(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      heading,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontSize: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$itemCount ${itemCount == 1 ? 'item' : 'items'}',
                    style: theme.textTheme.bodySmall,
                  ),
                  if (controller.hasActiveFilters) ...<Widget>[
                    const SizedBox(width: 4),
                    TextButton(
                      onPressed: controller.clearFilters,
                      child: const Text('Clear'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (error.isNotEmpty)
            SliverToBoxAdapter(
              child: _Centered(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: _ErrorPanel(message: error, onRetry: controller.reload),
              ),
            ),
          if (loading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: _LoadingState(),
            )
          else if (visible.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _EmptyState(
                hasFilters: controller.hasActiveFilters,
                hasError: error.isNotEmpty,
                onClear: controller.clearFilters,
                onRetry: controller.reload,
                siteName: controller.siteName.value,
              ),
            )
          else
            SliverLayoutBuilder(
              builder: (BuildContext context, SliverConstraints constraints) {
                final double width = constraints.crossAxisExtent;
                // 1 column on phones, 2-3 on tablets, 4-5 on desktops.
                final double maxExtent = width < 500
                    ? 600
                    : (width < 800 ? 330 : 290);
                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: maxExtent,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      mainAxisExtent: 416,
                    ),
                    delegate: SliverChildBuilderDelegate((
                      BuildContext context,
                      int index,
                    ) {
                      final ProductModel product = visible[index];
                      return ProductCard(
                        key: ValueKey<String>(product.id),
                        product: product,
                        lineSlug: controller.lineById(product.lineId)?.slug,
                      );
                    }, childCount: visible.length),
                  ),
                );
              },
            ),
          SliverToBoxAdapter(
            child: _Footer(
              modeLabel: controller.modeLabel,
              siteName: controller.siteName.value,
              slogan: controller.slogan.value,
            ),
          ),
        ],
      );
    });
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.child, this.padding = EdgeInsets.zero});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1360),
          child: child,
        ),
      ),
    );
  }
}

class _LineChips extends StatelessWidget {
  const _LineChips({required this.controller, required this.lines});

  final CatalogController controller;
  final List<ProductLineModel> lines;

  @override
  Widget build(BuildContext context) {
    final String? selected = controller.selectedLineId.value;
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: <Widget>[
            _FilterPill(
              label: 'All · ${controller.countForLine(null)}',
              selected: selected == null,
              onTap: () => controller.selectLine(null),
            ),
            for (final ProductLineModel line in lines)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: _FilterPill(
                  label: '${line.name} · ${controller.countForLine(line.id)}',
                  selected: selected == line.id,
                  onTap: () => controller.selectLine(line.id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? AppColors.bamboo : Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? AppColors.bamboo : AppColors.outline,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selected ? Colors.white : AppColors.ink,
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
      decoration: BoxDecoration(
        color: AppColors.dangerSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.error_outline_rounded,
            size: 20,
            color: AppColors.danger,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.ink,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(width: 6),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            CircularProgressIndicator(color: AppColors.bamboo),
            SizedBox(height: 14),
            Text(
              'Loading live catalog…',
              style: TextStyle(color: AppColors.muted, fontSize: 13.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.hasFilters,
    required this.hasError,
    required this.onClear,
    required this.onRetry,
    required this.siteName,
  });

  final bool hasFilters;
  final bool hasError;
  final VoidCallback onClear;
  final VoidCallback onRetry;
  final String siteName;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String title = hasFilters
        ? 'No products match'
        : (hasError ? 'Could not load products' : 'No products yet');
    final String body = hasFilters
        ? 'Try a different search word, or clear the filter to see all products.'
        : (hasError
              ? 'Check your Supabase URL, anon key and table rules, then retry.'
              : 'Run the seed script in supabase/schema.sql to add the '
                    '$siteName catalog.');

    return Center(
      child: Padding(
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
                child: Icon(
                  hasFilters
                      ? Icons.search_off_rounded
                      : Icons.inventory_2_outlined,
                  size: 28,
                  color: AppColors.bambooDark,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(fontSize: 19),
              ),
              const SizedBox(height: 6),
              Text(
                body,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              if (hasFilters)
                OutlinedButton.icon(
                  onPressed: onClear,
                  icon: const Icon(Icons.filter_alt_off_outlined, size: 17),
                  label: const Text('Clear filters'),
                )
              else if (hasError)
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 17),
                  label: const Text('Retry'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.modeLabel,
    required this.siteName,
    required this.slogan,
  });

  final String modeLabel;
  final String siteName;
  final String slogan;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 26),
      child: Center(
        child: Text(
          '$siteName · $slogan · Demo prices in PKR · Data source: $modeLabel',
          textAlign: TextAlign.center,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
        ),
      ),
    );
  }
}
