// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/admin_controller.dart';
import '../controllers/catalog_controller.dart';
import '../core/app_theme.dart';
import '../core/format.dart';
import '../core/line_style.dart';
import '../core/logo_upload.dart';
import '../core/ui_helpers.dart';
import '../models/banner_model.dart';
import '../models/product_line_model.dart';
import '../models/product_model.dart';
import '../routes/app_pages.dart';
import '../widgets/brand_logo.dart';
import '../widgets/navbar.dart';
import '../widgets/resha_image.dart';

/// Sentinel value for the "None" item in banner line dropdowns.
/// A real null value would make the dropdown look empty after a choice.
const String _kNoLine = '__none__';

String _bannerKey(BannerModel b) =>
    '${b.id}|${b.title}|${b.subtitle}|${b.imageUrl}|'
    '${b.targetLineId ?? ''}|${b.isActive}';

String _productKey(ProductModel p) =>
    '${p.id}|${p.sku}|${p.lineId}|${p.title}|${p.vendorName}|'
    '${p.price ?? 'null'}|${p.size}|${p.description}|${p.inStock}|${p.imageUrl}';

String _lineKey(ProductLineModel l) =>
    '${l.id}|${l.name}|${l.slug}|${l.sortOrder}|${l.isActive}';

String _rawNumber(double value) {
  if (value == value.roundToDouble()) return value.toStringAsFixed(0);
  return value.toStringAsFixed(2);
}

List<ProductModel> _sortedProducts(CatalogController catalog) {
  final List<ProductModel> all = List<ProductModel>.of(catalog.products);
  final Map<String, int> lineOrder = <String, int>{
    for (final ProductLineModel line in catalog.allProductLines)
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

List<ProductLineModel> _sortedLines(CatalogController catalog) {
  final List<ProductLineModel> lines = List<ProductLineModel>.of(
    catalog.allProductLines,
  );
  lines.sort((ProductLineModel a, ProductLineModel b) {
    final int byOrder = a.sortOrder.compareTo(b.sortOrder);
    if (byOrder != 0) return byOrder;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  return lines;
}

Widget _miniSpinner({Color color = Colors.white}) {
  return SizedBox(
    width: 14,
    height: 14,
    child: CircularProgressIndicator(strokeWidth: 2, color: color),
  );
}

/// Asks the user to confirm a delete. Returns true only on confirm.
Future<bool> _confirmDelete(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
}) async {
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        scrollable: true,
        title: Text(title),
        content: Text(message),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return confirmed == true;
}

Future<void> _openAddLineDialog(
  BuildContext context,
  CatalogController catalog,
  AdminController admin,
) async {
  final Set<String> takenSlugs = catalog.allProductLines
      .map((ProductLineModel line) => line.slug)
      .toSet();
  final Set<String> takenIds = catalog.allProductLines
      .map((ProductLineModel line) => line.id)
      .toSet();
  int nextSort = 1;
  for (final ProductLineModel line in catalog.allProductLines) {
    if (line.sortOrder >= nextSort) nextSort = line.sortOrder + 1;
  }
  final bool? added = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) => _AddLineDialog(
      admin: admin,
      takenSlugs: takenSlugs,
      takenIds: takenIds,
      nextSortOrder: nextSort,
    ),
  );
  if (added == true && context.mounted) {
    showStatusMessage(context, 'Category added. Storefront updated live.');
  }
}

Future<void> _openAddBannerDialog(
  BuildContext context,
  CatalogController catalog,
  AdminController admin,
) async {
  final bool? added = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) =>
        _AddBannerDialog(admin: admin, catalog: catalog),
  );
  if (added == true && context.mounted) {
    showStatusMessage(context, 'Banner added. Storefront updated live.');
  }
}

Future<void> _openAddProductDialog(
  BuildContext context,
  CatalogController catalog,
  AdminController admin,
) async {
  final bool? added = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) =>
        _AddProductDialog(admin: admin, catalog: catalog),
  );
  if (added == true && context.mounted) {
    showStatusMessage(context, 'Product added. Storefront updated live.');
  }
}

/// Live admin panel (demo).
///
/// Adds, edits and deletes go to the backend. The storefront updates at once
/// through the live streams, so nothing needs a page refresh.
class AdminView extends GetView<AdminController> {
  const AdminView({super.key});

  @override
  Widget build(BuildContext context) {
    final CatalogController catalog = Get.find<CatalogController>();
    final ThemeData theme = Theme.of(context);

    return SelectionArea(
      child: Scaffold(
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
                          'Add, edit or delete categories, banners and products. '
                          'Every open storefront updates at once, with no page '
                          'refresh.',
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
                          title: 'Site name, slogan & logo',
                          subtitle:
                              'Brand name and slogan in the navbar, browser '
                              'tab and footer. Upload a logo from your computer '
                              'or paste an image link. Big logos shrink to fit.',
                          child: _BrandingCard(
                            admin: controller,
                            catalog: catalog,
                          ),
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
                          title: 'Banners',
                          subtitle:
                              'Hero carousel: title, subtitle, image URL, '
                              'target line and visibility.',
                          action: FilledButton.icon(
                            onPressed: () => _openAddBannerDialog(
                              context,
                              catalog,
                              controller,
                            ),
                            icon: const Icon(Icons.add_rounded, size: 17),
                            label: const Text('New banner'),
                          ),
                          child: Obx(() {
                            final List<BannerModel> list = catalog.banners;
                            if (list.isEmpty) {
                              return const _MutedText(
                                'No banners yet. Tap "New banner" to add one.',
                              );
                            }
                            final List<ProductLineModel> lines = catalog
                                .allProductLines
                                .toList();
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                for (
                                  int i = 0;
                                  i < list.length;
                                  i++
                                ) ...<Widget>[
                                  if (i > 0) const SizedBox(height: 14),
                                  _BannerEditorCard(
                                    key: ValueKey<String>(_bannerKey(list[i])),
                                    banner: list[i],
                                    lines: lines,
                                    admin: controller,
                                  ),
                                ],
                              ],
                            );
                          }),
                        ),
                        const SizedBox(height: 16),
                        _SectionCard(
                          title: 'Categories (Product Lines)',
                          subtitle:
                              'Add, rename or delete a product line. Renames '
                              'show up live in the storefront chips and banner '
                              'dropdowns.',
                          action: FilledButton.icon(
                            onPressed: () => _openAddLineDialog(
                              context,
                              catalog,
                              controller,
                            ),
                            icon: const Icon(Icons.add_rounded, size: 17),
                            label: const Text('New category'),
                          ),
                          child: Obx(() {
                            final List<ProductLineModel> lines = _sortedLines(
                              catalog,
                            );
                            if (lines.isEmpty) {
                              return const _MutedText(
                                'No categories yet. Tap "New category" to add '
                                'the first one.',
                              );
                            }
                            final List<Widget> children = <Widget>[];
                            for (int i = 0; i < lines.length; i++) {
                              final ProductLineModel line = lines[i];
                              final int productCount = catalog.products
                                  .where(
                                    (ProductModel product) =>
                                        product.lineId == line.id,
                                  )
                                  .length;
                              final Set<String> otherSlugs = lines
                                  .where(
                                    (ProductLineModel other) =>
                                        other.id != line.id,
                                  )
                                  .map((ProductLineModel other) => other.slug)
                                  .toSet();
                              if (i > 0) {
                                children.add(const SizedBox(height: 12));
                              }
                              children.add(
                                _LineEditorCard(
                                  key: ValueKey<String>(_lineKey(line)),
                                  line: line,
                                  productCount: productCount,
                                  otherSlugs: otherSlugs,
                                  admin: controller,
                                ),
                              );
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: children,
                            );
                          }),
                        ),
                        const SizedBox(height: 16),
                        _SectionCard(
                          title: 'Products',
                          subtitle:
                              'Add, edit or delete products. Leave the price '
                              'empty to show "Price TBD". Leave the SKU empty to '
                              'auto-generate one.',
                          action: FilledButton.icon(
                            onPressed: () => _openAddProductDialog(
                              context,
                              catalog,
                              controller,
                            ),
                            icon: const Icon(Icons.add_rounded, size: 17),
                            label: const Text('New product'),
                          ),
                          child: Obx(() {
                            final List<ProductModel> all = _sortedProducts(
                              catalog,
                            );
                            if (all.isEmpty) {
                              return const _MutedText(
                                'No products yet. Tap "New product" to add one.',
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
                                    key: ValueKey<String>(_productKey(product)),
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
    this.action,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Widget heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(title, style: theme.textTheme.titleLarge?.copyWith(fontSize: 19)),
        const SizedBox(height: 3),
        Text(subtitle, style: theme.textTheme.bodySmall),
      ],
    );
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
          if (action == null)
            heading
          else
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                if (constraints.maxWidth >= 480) {
                  return Row(
                    children: <Widget>[
                      Expanded(child: heading),
                      const SizedBox(width: 12),
                      action!,
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    heading,
                    const SizedBox(height: 10),
                    Align(alignment: Alignment.centerLeft, child: action!),
                  ],
                );
              },
            ),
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

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Switch(value: value, onChanged: onChanged),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13.5,
              color: AppColors.ink,
            ),
          ),
        ),
      ],
    );
  }
}

/// Dropdown that reads product lines live and adds a "None" choice.
/// Used by banner forms. Null means "show all products".
class _BannerLineDropdown extends StatelessWidget {
  const _BannerLineDropdown({
    required this.value,
    required this.lines,
    required this.onChanged,
  });

  final String? value;
  final List<ProductLineModel> lines;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final bool valid =
        value != null && lines.any((ProductLineModel line) => line.id == value);
    return DropdownButtonFormField<String>(
      key: ValueKey<String>(
        'banner-line-${lines.map((ProductLineModel l) => '${l.id}:${l.name}:${l.isActive}').join('|')}',
      ),
      initialValue: valid ? value! : _kNoLine,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Button filters to line'),
      items: <DropdownMenuItem<String>>[
        const DropdownMenuItem<String>(
          value: _kNoLine,
          child: Text(
            'None (shows all products)',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        ...lines.map(
          (ProductLineModel line) => DropdownMenuItem<String>(
            value: line.id,
            child: Text(
              line.isActive ? line.name : '${line.name} (inactive)',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
      onChanged: (String? picked) =>
          onChanged(picked == _kNoLine ? null : picked),
    );
  }
}

/// Dropdown that reads product lines live. Used by product forms.
class _ProductLineDropdown extends StatelessWidget {
  const _ProductLineDropdown({
    required this.value,
    required this.lines,
    required this.onChanged,
  });

  final String? value;
  final List<ProductLineModel> lines;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    if (lines.isEmpty) {
      return const TextField(
        enabled: false,
        decoration: InputDecoration(
          labelText: 'Category / product line',
          hintText: 'Add a category first',
        ),
      );
    }
    final bool valid =
        value != null && lines.any((ProductLineModel line) => line.id == value);
    return DropdownButtonFormField<String>(
      key: ValueKey<String>(
        'product-line-${lines.map((ProductLineModel l) => '${l.id}:${l.name}:${l.isActive}').join('|')}',
      ),
      initialValue: valid ? value! : lines.first.id,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Category / product line'),
      items: lines
          .map(
            (ProductLineModel line) => DropdownMenuItem<String>(
              value: line.id,
              child: Text(
                line.isActive ? line.name : '${line.name} (inactive)',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
          .toList(),
      onChanged: onChanged,
    );
  }
}

/// Dialog that adds a new category (product line).
class _AddLineDialog extends StatefulWidget {
  const _AddLineDialog({
    required this.admin,
    required this.takenSlugs,
    required this.takenIds,
    required this.nextSortOrder,
  });

  final AdminController admin;
  final Set<String> takenSlugs;
  final Set<String> takenIds;
  final int nextSortOrder;

  @override
  State<_AddLineDialog> createState() => _AddLineDialogState();
}

class _AddLineDialogState extends State<_AddLineDialog> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _slug = TextEditingController();
  late final TextEditingController _sortOrder;
  bool _slugEdited = false;
  bool _isActive = true;
  bool _saving = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _sortOrder = TextEditingController(text: '${widget.nextSortOrder}');
  }

  @override
  void dispose() {
    _name.dispose();
    _slug.dispose();
    _sortOrder.dispose();
    super.dispose();
  }

  void _fail(String message) {
    setState(() => _error = message);
    showStatusMessage(context, message, isError: true);
  }

  Future<void> _save() async {
    if (_saving) return;
    final String name = _name.text.trim();
    if (name.isEmpty) {
      _fail('Enter a category name.');
      return;
    }
    final int? order = int.tryParse(_sortOrder.text.trim());
    if (order == null) {
      _fail('Sort order must be a whole number, for example 4.');
      return;
    }
    if (order < 0) {
      _fail('Sort order cannot be negative.');
      return;
    }
    final String rawSlug = _slug.text.trim().isEmpty
        ? AdminController.slugify(name)
        : AdminController.slugify(_slug.text);
    final String slug = AdminController.uniqueSlug(rawSlug, widget.takenSlugs);
    final String id = AdminController.lineIdFor(slug, widget.takenIds);
    setState(() {
      _saving = true;
      _error = '';
    });
    final bool ok = await widget.admin.createLine(
      id: id,
      name: name,
      slug: slug,
      sortOrder: order,
      isActive: _isActive,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
      return;
    }
    final String error = widget.admin.lastError.value.isEmpty
        ? 'Could not add the category.'
        : widget.admin.lastError.value;
    setState(() {
      _saving = false;
      _error = error;
    });
    showStatusMessage(context, error, isError: true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New category'),
      scrollable: true,
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'For example: Coconut Shell',
              ),
              onChanged: (String value) {
                if (_slugEdited) return;
                final String next = value.trim().isEmpty
                    ? ''
                    : AdminController.slugify(value);
                setState(() => _slug.text = next);
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _slug,
              decoration: const InputDecoration(
                labelText: 'Slug (auto-generated)',
                hintText: 'coconut-shell',
              ),
              onChanged: (String value) {
                _slugEdited = value.trim().isNotEmpty;
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _sortOrder,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Sort order',
                hintText: 'Lower numbers show first',
              ),
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: _ToggleRow(
                label: 'Active (show in storefront)',
                value: _isActive,
                onChanged: (bool value) => setState(() => _isActive = value),
              ),
            ),
            if (_error.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                _error,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          onPressed: _saving ? null : _save,
          icon: _saving
              ? _miniSpinner()
              : const Icon(Icons.add_rounded, size: 17),
          label: Text(_saving ? 'Adding…' : 'Add category'),
        ),
      ],
    );
  }
}

/// Dialog that adds a new banner.
class _AddBannerDialog extends StatefulWidget {
  const _AddBannerDialog({required this.admin, required this.catalog});

  final AdminController admin;
  final CatalogController catalog;

  @override
  State<_AddBannerDialog> createState() => _AddBannerDialogState();
}

class _AddBannerDialogState extends State<_AddBannerDialog> {
  final TextEditingController _title = TextEditingController();
  final TextEditingController _subtitle = TextEditingController();
  final TextEditingController _imageUrl = TextEditingController();
  String? _targetLineId;
  bool _isActive = true;
  bool _saving = false;
  String _error = '';

  @override
  void dispose() {
    _title.dispose();
    _subtitle.dispose();
    _imageUrl.dispose();
    super.dispose();
  }

  void _fail(String message) {
    setState(() => _error = message);
    showStatusMessage(context, message, isError: true);
  }

  Future<void> _save() async {
    if (_saving) return;
    final String title = _title.text.trim();
    if (title.isEmpty) {
      _fail('Enter a banner title.');
      return;
    }
    setState(() {
      _saving = true;
      _error = '';
    });
    final bool ok = await widget.admin.createBanner(
      title: title,
      subtitle: _subtitle.text,
      imageUrl: _imageUrl.text,
      targetLineId: _targetLineId,
      isActive: _isActive,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
      return;
    }
    final String error = widget.admin.lastError.value.isEmpty
        ? 'Could not add the banner.'
        : widget.admin.lastError.value;
    setState(() {
      _saving = false;
      _error = error;
    });
    showStatusMessage(context, error, isError: true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New banner'),
      scrollable: true,
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Banner title',
                hintText: 'For example: New arrivals',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _subtitle,
              textCapitalization: TextCapitalization.sentences,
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
            const SizedBox(height: 10),
            Obx(() {
              return _BannerLineDropdown(
                value: _targetLineId,
                lines: widget.catalog.allProductLines.toList(),
                onChanged: (String? value) =>
                    setState(() => _targetLineId = value),
              );
            }),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: _ToggleRow(
                label: 'Active',
                value: _isActive,
                onChanged: (bool value) => setState(() => _isActive = value),
              ),
            ),
            if (_error.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                _error,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          onPressed: _saving ? null : _save,
          icon: _saving
              ? _miniSpinner()
              : const Icon(Icons.add_rounded, size: 17),
          label: Text(_saving ? 'Adding…' : 'Add banner'),
        ),
      ],
    );
  }
}

/// Dialog that adds a new product.
class _AddProductDialog extends StatefulWidget {
  const _AddProductDialog({required this.admin, required this.catalog});

  final AdminController admin;
  final CatalogController catalog;

  @override
  State<_AddProductDialog> createState() => _AddProductDialogState();
}

class _AddProductDialogState extends State<_AddProductDialog> {
  final TextEditingController _title = TextEditingController();
  late final TextEditingController _vendor;
  final TextEditingController _price = TextEditingController();
  final TextEditingController _size = TextEditingController();
  final TextEditingController _description = TextEditingController();
  final TextEditingController _imageUrl = TextEditingController();
  final TextEditingController _sku = TextEditingController();
  String? _lineId;
  bool _inStock = true;
  bool _saving = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _vendor = TextEditingController(text: widget.catalog.siteName.value);
  }

  @override
  void dispose() {
    _title.dispose();
    _vendor.dispose();
    _price.dispose();
    _size.dispose();
    _description.dispose();
    _imageUrl.dispose();
    _sku.dispose();
    super.dispose();
  }

  void _fail(String message) {
    setState(() => _error = message);
    showStatusMessage(context, message, isError: true);
  }

  Future<void> _save() async {
    if (_saving) return;
    final String title = _title.text.trim();
    if (title.isEmpty) {
      _fail('Enter a product title.');
      return;
    }
    final List<ProductLineModel> lines = widget.catalog.allProductLines
        .toList();
    final String lineId = _lineId ?? (lines.isEmpty ? '' : lines.first.id);
    if (lineId.isEmpty) {
      _fail('Add a category first, then add the product to it.');
      return;
    }
    final String priceText = _price.text.trim();
    double? price;
    if (priceText.isNotEmpty) {
      price = Money.tryParse(priceText);
      if (price == null) {
        _fail(
          'Price must be a number, for example 950. '
          'Leave it empty for "Price TBD".',
        );
        return;
      }
    }
    setState(() {
      _saving = true;
      _error = '';
    });
    final bool ok = await widget.admin.createProduct(
      title: title,
      lineId: lineId,
      vendorName: _vendor.text,
      price: price,
      size: _size.text,
      description: _description.text,
      imageUrl: _imageUrl.text,
      sku: _sku.text,
      inStock: _inStock,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
      return;
    }
    final String error = widget.admin.lastError.value.isEmpty
        ? 'Could not add the product.'
        : widget.admin.lastError.value;
    setState(() {
      _saving = false;
      _error = error;
    });
    showStatusMessage(context, error, isError: true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New product'),
      scrollable: true,
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'For example: Bamboo Straw Set',
              ),
            ),
            const SizedBox(height: 10),
            Obx(() {
              return _ProductLineDropdown(
                value: _lineId,
                lines: widget.catalog.allProductLines.toList(),
                onChanged: (String? value) => setState(() => _lineId = value),
              );
            }),
            const SizedBox(height: 10),
            TextField(
              controller: _vendor,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Vendor name',
                hintText: 'Resha',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _price,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Price (Rs., optional)',
                hintText: 'Empty = Price TBD',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _size,
              decoration: const InputDecoration(
                labelText: 'Size (optional)',
                hintText: 'For example: 350 ml',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _description,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                hintText: 'Short text for the product card',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _imageUrl,
              decoration: const InputDecoration(
                labelText: 'Image URL or asset path',
                hintText: 'https://... or assets/images/...',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _sku,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'SKU (optional)',
                hintText: 'Leave empty to auto-generate',
              ),
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: _ToggleRow(
                label: 'In stock',
                value: _inStock,
                onChanged: (bool value) => setState(() => _inStock = value),
              ),
            ),
            if (_error.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                _error,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          onPressed: _saving ? null : _save,
          icon: _saving
              ? _miniSpinner()
              : const Icon(Icons.add_rounded, size: 17),
          label: Text(_saving ? 'Adding…' : 'Add product'),
        ),
      ],
    );
  }
}

class _LineEditorCard extends StatefulWidget {
  const _LineEditorCard({
    super.key,
    required this.line,
    required this.productCount,
    required this.otherSlugs,
    required this.admin,
  });

  final ProductLineModel line;
  final int productCount;
  final Set<String> otherSlugs;
  final AdminController admin;

  @override
  State<_LineEditorCard> createState() => _LineEditorCardState();
}

class _LineEditorCardState extends State<_LineEditorCard> {
  late final TextEditingController _name;
  late final TextEditingController _slug;
  late final TextEditingController _sortOrder;
  bool _isActive = true;
  bool _slugEdited = false;
  bool _saving = false;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    final ProductLineModel line = widget.line;
    _name = TextEditingController(text: line.name);
    _slug = TextEditingController(text: line.slug);
    _sortOrder = TextEditingController(text: '${line.sortOrder}');
    _isActive = line.isActive;
  }

  @override
  void dispose() {
    _name.dispose();
    _slug.dispose();
    _sortOrder.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || _deleting) return;
    final String name = _name.text.trim();
    if (name.isEmpty) {
      showStatusMessage(context, 'Enter a category name.', isError: true);
      return;
    }
    final int? order = int.tryParse(_sortOrder.text.trim());
    if (order == null) {
      showStatusMessage(
        context,
        'Sort order must be a whole number, for example 4.',
        isError: true,
      );
      return;
    }
    if (order < 0) {
      showStatusMessage(
        context,
        'Sort order cannot be negative.',
        isError: true,
      );
      return;
    }
    final String rawSlug = _slug.text.trim().isEmpty
        ? AdminController.slugify(name)
        : AdminController.slugify(_slug.text);
    final String slug = AdminController.uniqueSlug(rawSlug, widget.otherSlugs);
    setState(() => _saving = true);
    final bool ok = await widget.admin.updateLine(
      id: widget.line.id,
      name: name,
      slug: slug,
      sortOrder: order,
      isActive: _isActive,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      _slugEdited = false;
      _slug.text = slug;
      showStatusMessage(context, 'Category saved. Storefront updated live.');
    } else {
      final String error = widget.admin.lastError.value;
      showStatusMessage(
        context,
        error.isEmpty ? 'Could not save the category.' : error,
        isError: true,
      );
    }
  }

  Future<void> _delete() async {
    if (_saving || _deleting) return;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final int count = widget.productCount;
    final String message = count > 0
        ? 'This category still has $count '
              '${count == 1 ? 'product' : 'products'} assigned to it. '
              'Deleting the category also removes '
              '${count == 1 ? 'that product' : 'those products'} from the '
              'catalog. This cannot be undone.'
        : '"${widget.line.name}" will be removed. This cannot be undone.';
    final bool ok = await _confirmDelete(
      context,
      title: 'Delete category?',
      message: message,
      confirmLabel: 'Delete category',
    );
    if (!ok || !mounted) return;
    setState(() => _deleting = true);
    final bool done = await widget.admin.deleteLine(widget.line.id);
    if (mounted) {
      setState(() => _deleting = false);
    }
    if (done) {
      showMessengerMessage(
        messenger,
        'Category deleted. Storefront updated live.',
      );
    } else {
      final String error = widget.admin.lastError.value;
      showMessengerMessage(
        messenger,
        error.isEmpty ? 'Could not delete the category.' : error,
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProductLineModel line = widget.line;
    final ThemeData theme = Theme.of(context);
    final LineStyle style = lineStyleForSlug(line.slug);
    final int count = widget.productCount;

    final Widget nameField = TextField(
      controller: _name,
      textCapitalization: TextCapitalization.words,
      decoration: const InputDecoration(labelText: 'Name'),
      onChanged: (String value) {
        if (_slugEdited) return;
        final String next = value.trim().isEmpty
            ? ''
            : AdminController.slugify(value);
        setState(() => _slug.text = next);
      },
    );
    final Widget slugField = TextField(
      controller: _slug,
      decoration: const InputDecoration(labelText: 'Slug'),
      onChanged: (String value) {
        _slugEdited = value.trim().isNotEmpty;
      },
    );
    final Widget sortField = TextField(
      controller: _sortOrder,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(labelText: 'Sort order'),
    );
    final Widget activeToggle = _ToggleRow(
      label: 'Active',
      value: _isActive,
      onChanged: (bool value) => setState(() => _isActive = value),
    );
    final Widget saveButton = FilledButton.icon(
      onPressed: (_saving || _deleting) ? null : _save,
      icon: _saving ? _miniSpinner() : const Icon(Icons.save_rounded, size: 16),
      label: Text(_saving ? 'Saving…' : 'Save'),
    );
    final Widget deleteButton = OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.danger,
        side: const BorderSide(color: AppColors.danger),
      ),
      onPressed: (_saving || _deleting) ? null : _delete,
      icon: _deleting
          ? _miniSpinner(color: AppColors.danger)
          : const Icon(Icons.delete_outline_rounded, size: 16),
      label: Text(_deleting ? 'Deleting…' : 'Delete'),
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
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: style.tint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(style.icon, size: 20, color: style.accent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      line.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Slug: ${line.slug} · $count '
                      '${count == 1 ? 'product' : 'products'} · '
                      '${line.isActive ? 'Active' : 'Hidden'}',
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
                        Expanded(flex: 4, child: nameField),
                        const SizedBox(width: 10),
                        Expanded(flex: 3, child: slugField),
                        const SizedBox(width: 10),
                        SizedBox(width: 120, child: sortField),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: activeToggle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        deleteButton,
                        const SizedBox(width: 10),
                        saveButton,
                      ],
                    ),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  nameField,
                  const SizedBox(height: 8),
                  slugField,
                  const SizedBox(height: 8),
                  sortField,
                  const SizedBox(height: 4),
                  Align(alignment: Alignment.centerLeft, child: activeToggle),
                  const SizedBox(height: 10),
                  SizedBox(width: double.infinity, child: deleteButton),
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
  bool _deleting = false;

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
    if (_saving || _deleting) return;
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

  Future<void> _delete() async {
    if (_saving || _deleting) return;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool ok = await _confirmDelete(
      context,
      title: 'Delete banner?',
      message:
          '"${widget.banner.title}" will be removed from the hero carousel. '
          'This cannot be undone.',
      confirmLabel: 'Delete banner',
    );
    if (!ok || !mounted) return;
    setState(() => _deleting = true);
    final bool done = await widget.admin.deleteBanner(widget.banner.id);
    if (mounted) {
      setState(() => _deleting = false);
    }
    if (done) {
      showMessengerMessage(
        messenger,
        'Banner deleted. Storefront updated live.',
      );
    } else {
      final String error = widget.admin.lastError.value;
      showMessengerMessage(
        messenger,
        error.isEmpty ? 'Could not delete the banner.' : error,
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

    final Widget lineDropdown = _BannerLineDropdown(
      value: _targetLineId,
      lines: widget.lines,
      onChanged: (String? value) => setState(() => _targetLineId = value),
    );

    final Widget activeToggle = _ToggleRow(
      label: 'Active',
      value: _isActive,
      onChanged: (bool value) => setState(() => _isActive = value),
    );

    final Widget saveButton = FilledButton.icon(
      onPressed: (_saving || _deleting) ? null : _save,
      icon: _saving ? _miniSpinner() : const Icon(Icons.save_rounded, size: 16),
      label: Text(_saving ? 'Saving…' : 'Save'),
    );

    final Widget deleteButton = OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.danger,
        side: const BorderSide(color: AppColors.danger),
      ),
      onPressed: (_saving || _deleting) ? null : _delete,
      icon: _deleting
          ? _miniSpinner(color: AppColors.danger)
          : const Icon(Icons.delete_outline_rounded, size: 16),
      label: Text(_deleting ? 'Deleting…' : 'Delete'),
    );

    final Widget actionButtons = Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 10,
      runSpacing: 8,
      children: <Widget>[deleteButton, saveButton],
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
                        ],
                      ),
                      const SizedBox(height: 10),
                      actionButtons,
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
              const SizedBox(height: 4),
              Align(alignment: Alignment.centerLeft, child: activeToggle),
              const SizedBox(height: 10),
              actionButtons,
            ],
          );
        },
      ),
    );
  }
}

/// Edits the brand name and logo. The logo can be uploaded from the
/// computer (web); big images are shrunk to fit before they are saved.
class _BrandingCard extends StatefulWidget {
  const _BrandingCard({required this.admin, required this.catalog});

  final AdminController admin;
  final CatalogController catalog;

  @override
  State<_BrandingCard> createState() => _BrandingCardState();
}

class _BrandingCardState extends State<_BrandingCard> {
  late final TextEditingController _name;
  late final TextEditingController _slogan;
  late final TextEditingController _logoUrl;
  bool _saving = false;
  bool _picking = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.catalog.siteName.value);
    _slogan = TextEditingController(text: widget.catalog.slogan.value);
    _logoUrl = TextEditingController(text: widget.catalog.logoUrl.value);
  }

  @override
  void dispose() {
    _name.dispose();
    _slogan.dispose();
    _logoUrl.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    if (_picking || _saving) return;
    setState(() => _picking = true);
    try {
      final String? dataUrl = await pickLogoDataUrl();
      if (!mounted) return;
      if (dataUrl == null) {
        setState(() => _picking = false);
        return;
      }
      setState(() {
        _logoUrl.text = dataUrl;
        _picking = false;
      });
      showStatusMessage(context, 'Logo ready. Tap Save to apply it.');
    } on FormatException {
      if (!mounted) return;
      setState(() => _picking = false);
      showStatusMessage(
        context,
        'Could not read that image. Use a PNG, JPG or WebP file.',
        isError: true,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _picking = false);
      showStatusMessage(
        context,
        'Could not read that image. Use a PNG, JPG or WebP file.',
        isError: true,
      );
    }
  }

  Future<void> _save() async {
    if (_saving || _picking) return;
    final String name = _name.text.trim();
    if (name.isEmpty) {
      showStatusMessage(context, 'Enter a site name.', isError: true);
      return;
    }
    final String slogan = _slogan.text.trim();
    if (slogan.isEmpty) {
      showStatusMessage(context, 'Enter a slogan.', isError: true);
      return;
    }
    setState(() => _saving = true);
    final bool ok = await widget.admin.saveSettings(
      siteName: name,
      slogan: slogan,
      logoUrl: _logoUrl.text,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      showStatusMessage(
        context,
        'Site name, slogan and logo saved. Storefront updated live.',
      );
    } else {
      final String error = widget.admin.lastError.value;
      showStatusMessage(
        context,
        error.isEmpty
            ? 'Could not save the branding. Run '
                  'supabase/migration_branding.sql once, then try again.'
            : '$error Run supabase/migration_branding.sql once, then try '
                  'again.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final Widget nameField = TextField(
      controller: _name,
      textCapitalization: TextCapitalization.words,
      maxLength: 40,
      decoration: const InputDecoration(
        labelText: 'Site name',
        hintText: 'For example: Ecora',
        counterText: '',
      ),
      onChanged: (_) => setState(() {}),
    );
    final Widget sloganField = TextField(
      controller: _slogan,
      textCapitalization: TextCapitalization.sentences,
      maxLength: 80,
      decoration: const InputDecoration(
        labelText: 'Slogan',
        hintText: "For example: Made from what's left behind",
        counterText: '',
      ),
      onChanged: (_) => setState(() {}),
    );
    final Widget logoField = TextField(
      controller: _logoUrl,
      decoration: const InputDecoration(
        labelText: 'Logo URL or asset path (optional)',
        hintText: 'Upload below, or paste https://... or assets/images/...',
      ),
    );
    final Widget preview = Container(
      constraints: const BoxConstraints(minHeight: 64, minWidth: 64),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.outline),
      ),
      child: ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[_logoUrl, _name, _slogan]),
        builder: (BuildContext context, Widget? child) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              BrandLogo(
                logoUrl: _logoUrl.text,
                name: _name.text,
                height: 48,
                maxWidth: 160,
              ),
              const SizedBox(height: 6),
              Text(
                _slogan.text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
              ),
            ],
          );
        },
      ),
    );
    final Widget uploadButton = OutlinedButton.icon(
      onPressed: (_picking || _saving) ? null : _pickLogo,
      icon: _picking
          ? _miniSpinner(color: AppColors.bambooDark)
          : const Icon(Icons.upload_rounded, size: 17),
      label: Text(_picking ? 'Reading…' : 'Upload logo'),
    );
    final Widget saveButton = FilledButton.icon(
      onPressed: (_picking || _saving) ? null : _save,
      icon: _saving ? _miniSpinner() : const Icon(Icons.save_rounded, size: 16),
      label: Text(_saving ? 'Saving…' : 'Save branding'),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            preview,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  nameField,
                  const SizedBox(height: 8),
                  sloganField,
                  const SizedBox(height: 8),
                  logoField,
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (supportsLogoUpload)
          const _MutedText(
            'Pick any PNG, JPG or WebP file. Big pictures are shrunk to '
            '256 px and scaled to fit the navbar automatically.',
          )
        else
          const _MutedText(
            'Logo upload works in the web app. Paste a logo URL or asset '
            'path here instead.',
          ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: <Widget>[if (supportsLogoUpload) uploadButton, saveButton],
        ),
      ],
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
  final TextEditingController _from = TextEditingController(
    text: Get.find<CatalogController>().siteName.value,
  );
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
      showStatusMessage(
        context,
        'Vendor renamed. All product cards updated live.',
      );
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
          ? _miniSpinner()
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
  late final TextEditingController _size;
  late final TextEditingController _description;
  late final TextEditingController _imageUrl;
  bool _inStock = true;
  bool _saving = false;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    final ProductModel product = widget.product;
    _title = TextEditingController(text: product.title);
    _vendor = TextEditingController(text: product.vendorName);
    _price = TextEditingController(
      text: product.price == null ? '' : _rawNumber(product.price!),
    );
    _size = TextEditingController(text: product.size);
    _description = TextEditingController(text: product.description);
    _imageUrl = TextEditingController(text: product.imageUrl);
    _inStock = product.inStock;
  }

  @override
  void dispose() {
    _title.dispose();
    _vendor.dispose();
    _price.dispose();
    _size.dispose();
    _description.dispose();
    _imageUrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || _deleting) return;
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
      size: _size.text,
      description: _description.text,
      inStock: _inStock,
      imageUrl: _imageUrl.text,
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

  Future<void> _delete() async {
    if (_saving || _deleting) return;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final ProductModel product = widget.product;
    final bool ok = await _confirmDelete(
      context,
      title: 'Delete product?',
      message:
          '"${product.title}" (${product.sku}) will be removed from the '
          'catalog. This cannot be undone.',
      confirmLabel: 'Delete product',
    );
    if (!ok || !mounted) return;
    setState(() => _deleting = true);
    final bool done = await widget.admin.deleteProduct(product.id);
    if (mounted) {
      setState(() => _deleting = false);
    }
    if (done) {
      showMessengerMessage(
        messenger,
        'Product deleted. Storefront updated live.',
      );
    } else {
      final String error = widget.admin.lastError.value;
      showMessengerMessage(
        messenger,
        error.isEmpty ? 'Could not delete the product.' : error,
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
    final Widget sizeField = TextField(
      controller: _size,
      decoration: const InputDecoration(
        labelText: 'Size (optional)',
        hintText: 'For example: 350 ml',
      ),
    );
    final Widget descriptionField = TextField(
      controller: _description,
      minLines: 2,
      maxLines: 4,
      textCapitalization: TextCapitalization.sentences,
      decoration: const InputDecoration(
        labelText: 'Description',
        hintText: 'Short text shown on the product card',
      ),
    );
    final Widget imageField = TextField(
      controller: _imageUrl,
      decoration: const InputDecoration(
        labelText: 'Image URL or asset path',
        hintText: 'https://... or assets/images/...',
      ),
    );
    final Widget stockRow = _ToggleRow(
      label: 'In stock',
      value: _inStock,
      onChanged: (bool value) => setState(() => _inStock = value),
    );
    final Widget saveButton = FilledButton.icon(
      onPressed: (_saving || _deleting) ? null : _save,
      icon: _saving ? _miniSpinner() : const Icon(Icons.save_rounded, size: 16),
      label: Text(_saving ? 'Saving…' : 'Save'),
    );
    final Widget deleteButton = OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.danger,
        side: const BorderSide(color: AppColors.danger),
      ),
      onPressed: (_saving || _deleting) ? null : _delete,
      icon: _deleting
          ? _miniSpinner(color: AppColors.danger)
          : const Icon(Icons.delete_outline_rounded, size: 16),
      label: Text(_deleting ? 'Deleting…' : 'Delete'),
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(flex: 2, child: sizeField),
                        const SizedBox(width: 10),
                        Expanded(flex: 5, child: descriptionField),
                      ],
                    ),
                    const SizedBox(height: 10),
                    imageField,
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: stockRow,
                          ),
                        ),
                        const SizedBox(width: 10),
                        deleteButton,
                        const SizedBox(width: 10),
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
                  const SizedBox(height: 8),
                  sizeField,
                  const SizedBox(height: 8),
                  descriptionField,
                  const SizedBox(height: 8),
                  imageField,
                  const SizedBox(height: 4),
                  Align(alignment: Alignment.centerLeft, child: stockRow),
                  const SizedBox(height: 10),
                  SizedBox(width: double.infinity, child: deleteButton),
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
