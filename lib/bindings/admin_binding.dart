import 'package:get/get.dart';

import '../controllers/admin_controller.dart';
import '../services/resha_backend.dart';

/// Dependencies for the admin panel. The controller is created on first use
/// and removed when the admin page closes.
class AdminBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AdminController>(
      () => AdminController(Get.find<ReshaBackend>()),
    );
  }
}
