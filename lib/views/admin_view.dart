// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/admin_controller.dart';
import '../controllers/catalog_controller.dart';
import '../core/app_theme.dart';
import '../core/format.dart';
import '../core/line_style.dart';
import '../core/ui_helpers.dart';
import '../models/banner_model.dart';
import '../models/product_line_model.dart';
import '../models/product_model.dart';
import '../routes/app_pages.dart';
import '../widgets/navbar.dart';
import '../widgets/resha_image.dart';

String _bannerKey(BannerModel b) =>
    '${b.id}|${b.title}|${b.subtitle}|${b.imageUrl}|'
    '${b.targetLineId ?? ''}|${b.isActive}';

String _productKey(ProductModel p) =>
    '${p.id}|${p.title}|${p.vendorName}|${p.price ?? 'null'}|'
    '${p.inStock}|${p.imageUrl}';

String _rawNumber(double value) {
  if (value == value.roundToDouble()) return value.toStringAsFixed(0);
  return value.toStringAsFixed(2);
}

List<ProductModel> _sortedProducts(CatalogController catalog) {
  final List<ProductModel> all = List<ProductModel>.of(catalog.products);
  final Map<String, int> lineOrder = <String, int>{
    for (final ProductLineModel line in catalog.productLines)
      line.id: line.sortOrder,
  };
  all.sort((ProductModel a, ProductModel b) {
    final int byLine = (lineOrder[a.lineId] ?? 999).compareTo(
      lineOrder[b.lineId] ?? 999,
    );
    if (byLine != 0) return byLine;
    return a.title.compareTo(b.title);
  });
  return all;
}

/// Live admin panel (demo).
///
/// Edits go to the backend. The storefront updates at once through the live
/// streams, so nothing needs a page refresh.
class AdminView extends GetView<AdminController> {
  const AdminView({super.key});

  @override
  Widget build(BuildContext context) {
    final CatalogController catalog = Get.find<CatalogController>();
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      body: Column(
        children: <Widget>[
          const ReshaNavbar(showSearch: false, showBack: true),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 22, 16, 48),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        'Live admin panel (demo)',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontSize: 26,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Edit a banner, a product or a vendor name. Every open '
                        'storefront updates at once, with no page refresh.',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 14),
                      _ModePanel(
                        modeLabel: catalog.modeLabel,
                        isRemote: catalog.isRemote,
                        onOpenStore: () => Get.offAllNamed(AppRoutes.home),
                      ),
                      const SizedBox(height: 16),
                      _SectionCard(
                        title: 'Banners',
                        subtitle:
                            'Hero carousel: title, subtitle, image URL, '
                            'target line and visibility.',
                        child: Obx(() {
                          final List<BannerModel> list = catalog.banners;
                          if (list.isEmpty) {
                            return const _MutedText(
                              'No banners found. Run supabase/schema.sql to '
                              'seed the Resha demo data.',
                            );
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              for (int i = 0; i < list.length; i++) ...<Widget>[
                                if (i > 0) const SizedBox(height: 14),
                                _BannerEditorCard(
                                  key: ValueKey<String>(
                                    _bannerKey(list[i]),
                                  ),
                                  banner: list[i],
                                  lines: catalog.productLines,
                                  admin: controller,
                                ),
                              ],
                            ],
                          );
                        }),
                      ),
                      const SizedBox(height: 16),
                      _SectionCard(
                        title: 'Rename vendor',
                        subtitle:
                            'Changes vendor_name on every product that uses '
                            'the old name.',
                        child: _VendorRenameCard(admin: controller),
                      ),
                      const SizedBox(height: 16),
                      _SectionCard(
                        title: 'Products',
                        subtitle:
                            'Price, title, vendor name and stock. Leave the '
                            'price empty to show "Price TBD".',
                        child: Obx(() {
                          final List<ProductModel> all = _sortedProducts(
                            catalog,
                          );
                          if (all.isEmpty) {
                            return const _MutedText(
                              'No products found. Run supabase/schema.sql to '
                              'seed the Resha demo data.',
                            );
                          }
                          final List<Widget> children = <Widget>[];
                          String? currentLine;
                          for (final ProductModel product in all) {
                            if (product.lineId != currentLine) {
                              currentLine = product.lineId;
                              children.add(
                                Padding(
                                  padding: EdgeInsets.only(
                                    top: children.isEmpty ? 0 : 16,
                                    bottom: 8,
                                  ),
                                  child: Text(
                                    catalog.lineName(product.lineId),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          color: AppColors.bambooDark,
                                        ),
                                  ),
                                ),
                              );
                            }
                            children.add(
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _ProductEditorCard(
                                  key: ValueKey<String>(
                                    _productKey(product),
                                  ),
                                  product: product,
                                  lineSlug: catalog
                                      .lineById(product.lineId)
                                      ?.slug,
                                  admin: controller,
                                ),
                              ),
                            );
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: children,
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModePanel extends StatelessWidget {
  const _ModePanel({
    required this.modeLabel,
    required this.isRemote,
    required this.onOpenStore,
  });

  final String modeLabel;
  final bool isRemote;
  final VoidCallback onOpenStore;

  @override
  Widget build(BuildContext context) {
    final Color foreground = isRemote
        ? AppColors.sageDark
        : AppColors.bambooDark;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isRemote ? const Color(0xFFE6F0EA) : AppColors.bagasseLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isRemote ? const Color(0xFFC7DED3) : AppColors.bagasse,
        ),
      ),
      child: Wrap(
        spacing: 14,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                isRemote
                    ? Icons.cloud_done_rounded
                    : Icons.offline_bolt_rounded,
                size: 20,
                color: foreground,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Text(
                    isRemote
                        ? 'Connected: $modeLabel. Changes are shared across '
                              'every open tab and device.'
                        : '$modeLabel. Data resets when you refresh the page. '
                              'Add Supabase keys to go live.',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: foreground,
                      height: 1.35,
                    ),
                  ),
                ),
              ),
            ],
          ),
          OutlinedButton.icon(
            onPressed: onOpenStore,
            icon: const Icon(Icons.storefront_outlined, size: 16),
            label: const Text('Open storefront'),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(title, style: theme.textTheme.titleLarge?.copyWith(fontSize: 19)),
          const SizedBox(height: 3),
          Text(subtitle, style: theme.textTheme.bodySmall),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _MutedText extends StatelessWidget {
  const _MutedText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 13, color: AppColors.muted),
    );
  }
}

class _BannerEditorCard extends StatefulWidget {
  const _BannerEditorCard({
    super.key,
    required this.banner,
    required this.lines,
    required this.admin,
  });

  final BannerModel banner;
  final List<ProductLineModel> lines;
  final AdminController admin;

  @override
  State<_BannerEditorCard> createState() => _BannerEditorCardState();
}

class _BannerEditorCardState extends State<_BannerEditorCard> {
  late final TextEditingController _title;
  late final TextEditingController _subtitle;
  late final TextEditingController _imageUrl;
  String? _targetLineId;
  bool _isActive = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final BannerModel banner = widget.banner;
    _title = TextEditingController(text: banner.title);
    _subtitle = TextEditingController(text: banner.subtitle);
    _imageUrl = TextEditingController(text: banner.imageUrl);
    final bool lineExists = widget.lines.any(
      (ProductLineModel line) => line.id == banner.targetLineId,
    );
    _targetLineId = lineExists ? banner.targetLineId : null;
    _isActive = banner.isActive;
  }

  @override
  void dispose() {
    _title.dispose();
    _subtitle.dispose();
    _imageUrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final bool ok = await widget.admin.saveBanner(
      id: widget.banner.id,
      title: _title.text,
      subtitle: _subtitle.text,
      imageUrl: _imageUrl.text,
      targetLineId: _targetLineId,
      isActive: _isActive,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      showStatusMessage(context, 'Banner saved. Storefront updated live.');
    } else {
      final String error = widget.admin.lastError.value;
      showStatusMessage(
        context,
        error.isEmpty ? 'Could not save the banner.' : error,
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final LineStyle style = lineStyleForId(widget.banner.targetLineId);

    final Widget preview = ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: ReshaImage(
          url: widget.banner.imageUrl,
          icon: style.icon,
          tint: style.tint,
          accent: style.accent,
          label: widget.banner.title,
        ),
      ),
    );

    final Widget lineDropdown = DropdownButtonFormField<String?>(
      initialValue: _targetLineId,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Button filters to line'),
      items: <DropdownMenuItem<String?>>[
        const DropdownMenuItem<String?>(
          value: null,
          child: Text(
            'No line (shows all products)',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        ...widget.lines.map(
          (ProductLineModel line) => DropdownMenuItem<String?>(
            value: line.id,
            child: Text(
              line.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
      onChanged: (String? value) => setState(() => _targetLineId = value),
    );

    final Widget activeToggle = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Switch(
          value: _isActive,
          onChanged: (bool value) => setState(() => _isActive = value),
        ),
        const SizedBox(width: 4),
        const Flexible(
          child: Text(
            'Active',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13.5,
              color: AppColors.ink,
            ),
          ),
        ),
      ],
    );

    final Widget saveButton = FilledButton.icon(
      onPressed: _saving ? null : _save,
      icon: _saving
          ? const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            )
          : const Icon(Icons.save_rounded, size: 16),
      label: Text(_saving ? 'Saving…' : 'Save'),
    );

    final Widget form = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TextField(
          controller: _title,
          decoration: const InputDecoration(labelText: 'Banner title'),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _subtitle,
          decoration: const InputDecoration(labelText: 'Subtitle'),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _imageUrl,
          decoration: const InputDecoration(
            labelText: 'Image URL or asset path',
            hintText: 'https://... or assets/images/...',
          ),
        ),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool wide = constraints.maxWidth >= 720;
          if (wide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(width: 220, child: preview),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      form,
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          Expanded(child: lineDropdown),
                          const SizedBox(width: 12),
                          Flexible(child: activeToggle),
                          const SizedBox(width: 12),
                          saveButton,
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              preview,
              const SizedBox(height: 12),
              form,
              const SizedBox(height: 10),
              lineDropdown,
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(child: activeToggle),
                  const SizedBox(width: 10),
                  saveButton,
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _VendorRenameCard extends StatefulWidget {
  const _VendorRenameCard({required this.admin});

  final AdminController admin;

  @override
  State<_VendorRenameCard> createState() => _VendorRenameCardState();
}

class _VendorRenameCardState extends State<_VendorRenameCard> {
  final TextEditingController _from = TextEditingController(text: 'Resha');
  final TextEditingController _to = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  Future<void> _rename() async {
    if (_saving) return;
    setState(() => _saving = true);
    final bool ok = await widget.admin.renameVendor(
      from: _from.text,
      to: _to.text,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      showStatusMessage(context, 'Vendor renamed. All product cards updated live.');
      _to.clear();
    } else {
      final String error = widget.admin.lastError.value;
      showStatusMessage(
        context,
        error.isEmpty ? 'Could not rename the vendor.' : error,
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final Widget fromField = TextField(
      controller: _from,
      decoration: const InputDecoration(
        labelText: 'Current vendor name',
        hintText: 'Resha',
      ),
    );
    final Widget toField = TextField(
      controller: _to,
      decoration: const InputDecoration(
        labelText: 'New vendor name',
        hintText: 'For example: Resha Eco',
      ),
    );
    final Widget button = FilledButton.icon(
      onPressed: _saving ? null : _rename,
      icon: _saving
          ? const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            )
          : const Icon(Icons.drive_file_rename_outline_rounded, size: 17),
      label: Text(_saving ? 'Renaming…' : 'Rename vendor'),
    );

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxWidth >= 680) {
          return Row(
            children: <Widget>[
              Expanded(child: fromField),
              const SizedBox(width: 10),
              Expanded(child: toField),
              const SizedBox(width: 10),
              button,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            fromField,
            const SizedBox(height: 10),
            toField,
            const SizedBox(height: 10),
            button,
          ],
        );
      },
    );
  }
}

class _ProductEditorCard extends StatefulWidget {
  const _ProductEditorCard({
    super.key,
    required this.product,
    required this.lineSlug,
    required this.admin,
  });

  final ProductModel product;
  final String? lineSlug;
  final AdminController admin;

  @override
  State<_ProductEditorCard> createState() => _ProductEditorCardState();
}

class _ProductEditorCardState extends State<_ProductEditorCard> {
  late final TextEditingController _title;
  late final TextEditingController _vendor;
  late final TextEditingController _price;
  bool _inStock = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final ProductModel product = widget.product;
    _title = TextEditingController(text: product.title);
    _vendor = TextEditingController(text: product.vendorName);
    _price = TextEditingController(
      text: product.price == null ? '' : _rawNumber(product.price!),
    );
    _inStock = product.inStock;
  }

  @override
  void dispose() {
    _title.dispose();
    _vendor.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final String priceText = _price.text.trim();
    double? price;
    bool clearPrice = false;
    if (priceText.isEmpty) {
      clearPrice = true;
    } else {
      price = Money.tryParse(priceText);
      if (price == null) {
        showStatusMessage(
          context,
          'Price must be a number, for example 950. Leave it empty for "Price TBD".',
          isError: true,
        );
        return;
      }
    }

    setState(() => _saving = true);
    final bool ok = await widget.admin.saveProduct(
      id: widget.product.id,
      title: _title.text,
      vendorName: _vendor.text,
      price: price,
      clearPrice: clearPrice,
      inStock: _inStock,
      imageUrl: widget.product.imageUrl,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      showStatusMessage(
        context,
        '${widget.product.sku} saved. Storefront updated live.',
      );
    } else {
      final String error = widget.admin.lastError.value;
      showStatusMessage(
        context,
        error.isEmpty ? 'Could not save the product.' : error,
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProductModel product = widget.product;
    final ThemeData theme = Theme.of(context);
    final LineStyle style = lineStyleForSlug(widget.lineSlug);

    final Widget titleField = TextField(
      controller: _title,
      decoration: const InputDecoration(labelText: 'Title'),
    );
    final Widget vendorField = TextField(
      controller: _vendor,
      decoration: const InputDecoration(labelText: 'Vendor name'),
    );
    final Widget priceField = TextField(
      controller: _price,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: const InputDecoration(
        labelText: 'Price (Rs.)',
        hintText: 'Empty = TBD',
      ),
    );
    final Widget stockRow = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Switch(
          value: _inStock,
          onChanged: (bool value) => setState(() => _inStock = value),
        ),
        const SizedBox(width: 4),
        const Text(
          'In stock',
          maxLines: 1,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13.5,
            color: AppColors.ink,
          ),
        ),
      ],
    );
    final Widget saveButton = FilledButton.icon(
      onPressed: _saving ? null : _save,
      icon: _saving
          ? const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            )
          : const Icon(Icons.save_rounded, size: 16),
      label: Text(_saving ? 'Saving…' : 'Save'),
    );

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 50,
                  height: 50,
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${product.sku} · saved price: ${Money.format(product.price)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              if (constraints.maxWidth >= 680) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(flex: 4, child: titleField),
                        const SizedBox(width: 10),
                        Expanded(flex: 3, child: vendorField),
                        const SizedBox(width: 10),
                        Expanded(flex: 2, child: priceField),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        Expanded(child: stockRow),
                        const SizedBox(width: 12),
                        saveButton,
                      ],
                    ),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  titleField,
                  const SizedBox(height: 8),
                  vendorField,
                  const SizedBox(height: 8),
                  priceField,
                  const SizedBox(height: 4),
                  Align(alignment: Alignment.centerLeft, child: stockRow),
                  const SizedBox(height: 8),
                  SizedBox(width: double.infinity, child: saveButton),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
