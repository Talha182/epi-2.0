import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
class CustomNavbarController extends GetxController {
  var currentIndex = 2.obs;
  var userImage = ''.obs;
  late PersistentTabController tabController;

  @override
  void onInit() {
    tabController = PersistentTabController(initialIndex: currentIndex.value);
    loadUserImage();
    super.onInit();
  }

  void loadUserImage() {
    userImage.value = GetStorage().read('userImage') ?? '';
  }
}
