import 'package:get/get.dart';

import '../controllers/cart_controller.dart';
import '../controllers/catalog_controller.dart';
import '../services/resha_backend.dart';

/// App-wide dependencies. These controllers stay alive for the whole session.
///
/// The backend is registered in `main.dart` before the app starts.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    final ReshaBackend backend = Get.find<ReshaBackend>();
    final CatalogController catalog = Get.put<CatalogController>(
      CatalogController(backend),
      permanent: true,
    );
    Get.put<CartController>(
      CartController(catalog),
      permanent: true,
    );
  }
}
