// ignore_for_file: deprecated_member_use
// GetX 4.7.3 builds on Flutter's built-in Material library, so the app uses
// `package:flutter/material.dart` too. See README for details.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'bindings/initial_binding.dart';
import 'core/app_theme.dart';
import 'routes/app_pages.dart';
import 'services/backend_factory.dart';
import 'services/resha_backend.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Backend: Supabase when keys are set, in-memory demo data otherwise.
  final ReshaBackend backend = await createReshaBackend();
  Get.put<ReshaBackend>(backend, permanent: true);

  runApp(const ReshaApp());
}

/// Root widget of the Resha storefront.
class ReshaApp extends StatelessWidget {
  const ReshaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: "Resha — Made from what's left behind",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      initialRoute: AppRoutes.home,
      initialBinding: InitialBinding(),
      getPages: AppPages.routes,
      defaultTransition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 200),
    );
  }
}
