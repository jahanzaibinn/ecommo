import 'package:get/get.dart';

import '../bindings/admin_binding.dart';
import '../views/admin_view.dart';
import '../views/cart_view.dart';
import '../views/home_view.dart';
import '../views/product_detail_view.dart';

/// Route names for Resha.
abstract final class AppRoutes {
  static const String home = '/';
  static const String productDetailPattern = '/product/:id';
  static const String cart = '/cart';
  static const String admin = '/admin';

  static String product(String id) => '/product/$id';
}

/// All GetX pages with their bindings.
abstract final class AppPages {
  static final List<GetPage<dynamic>> routes = <GetPage<dynamic>>[
    GetPage<dynamic>(
      name: AppRoutes.home,
      page: () => const HomeView(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.productDetailPattern,
      page: () => const ProductDetailView(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.cart,
      page: () => const CartView(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.admin,
      page: () => const AdminView(),
      binding: AdminBinding(),
    ),
  ];
}
