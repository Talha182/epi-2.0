// lib/bindings/navbar_binding.dart
import 'package:get/get.dart';

import '../../widgets/custom_navbar_controller.dart';

class NavbarBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CustomNavbarController>(() => CustomNavbarController());
  }
}
