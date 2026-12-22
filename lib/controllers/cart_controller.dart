import 'package:get/get.dart';

import '../models/product_model.dart';
import 'catalog_controller.dart';

/// One line in the cart. The product is read live from the catalog.
class CartLine {
  const CartLine({required this.product, required this.quantity});

  final ProductModel product;
  final int quantity;

  /// Price times quantity. Null when the product has no price ("Price TBD").
  double? get lineTotal {
    final double? unit = product.price;
    if (unit == null) return null;
    return unit * quantity;
  }

  bool get hasPrice => product.price != null;
}

/// Holds the cart for the current session.
///
/// The cart stores product ids and quantities only. Prices, titles and stock
/// come live from [CatalogController], so cart totals update when the backend
/// changes.
class CartController extends GetxController {
  CartController(this._catalog);

  final CatalogController _catalog;

  /// Product id to quantity. Quantity is always 1 to 99.
  final RxMap<String, int> quantities = <String, int>{}.obs;

  static const int _maxQuantity = 99;

  int get totalCount {
    int total = 0;
    for (final int quantity in quantities.values) {
      total += quantity;
    }
    return total;
  }

  /// Cart lines with live product data. Lines for missing products are skipped.
  List<CartLine> get lines {
    final List<CartLine> result = <CartLine>[];
    quantities.forEach((String productId, int quantity) {
      final ProductModel? product = _catalog.productById(productId);
      if (product != null && quantity > 0) {
        result.add(CartLine(product: product, quantity: quantity));
      }
    });
    result.sort(
      (CartLine a, CartLine b) => a.product.title.compareTo(b.product.title),
    );
    return result;
  }

  bool get isEmpty => lines.isEmpty;

  bool get hasTbdItems => lines.any((CartLine line) => !line.hasPrice);

  /// True when every line has no price yet.
  bool get allTbd => lines.isNotEmpty && lines.every((CartLine l) => !l.hasPrice);

  /// Number of units that have no price yet.
  int get tbdUnitCount => lines
      .where((CartLine line) => !line.hasPrice)
      .fold(0, (int sum, CartLine line) => sum + line.quantity);

  /// Sum of priced lines. Lines with "Price TBD" add zero.
  double get subtotal => lines.fold(
        0,
        (double sum, CartLine line) => sum + (line.lineTotal ?? 0),
      );

  int quantityOf(String productId) => quantities[productId] ?? 0;

  void add(String productId, {int quantity = 1}) {
    if (quantity < 1) return;
    setQuantity(productId, (quantities[productId] ?? 0) + quantity);
  }

  void increment(String productId) =>
      setQuantity(productId, (quantities[productId] ?? 0) + 1);

  void decrement(String productId) =>
      setQuantity(productId, (quantities[productId] ?? 0) - 1);

  /// Sets the quantity. Zero or less removes the line.
  void setQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      quantities.remove(productId);
      return;
    }
    quantities[productId] =
        quantity > _maxQuantity ? _maxQuantity : quantity;
  }

  void remove(String productId) {
    quantities.remove(productId);
  }

  void clear() {
    quantities.clear();
  }
}
