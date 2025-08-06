import 'package:epi/screens/achievements/achievement_screen.dart';
import 'package:epi/screens/chat/group_screen.dart';
import 'package:epi/screens/reports/reportScreen.dart';
import 'package:epi/screens/settings/setting_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../screens/modules/module_screen.dart';
import '../utils/ColorsSys.dart';
import '../utils/showcase_keys.dart';
import 'custom_navbar_controller.dart';
import 'custom_showcase.dart';

class CustomNavbar extends StatelessWidget {
  const CustomNavbar({super.key});

  @override
  Widget build(BuildContext context) {
    final navController = Get.find<CustomNavbarController>();
    return Scaffold(
      body: Obx(() => _buildScreens()[navController.currentIndex.value]),
      bottomNavigationBar: Obx(() {
        final bottomNavBar = BottomNavigationBar(
          currentIndex: navController.currentIndex.value,
          onTap: (index) {
            navController.currentIndex.value = index;
          },
          items: _navBarsItems(navController, context),
          selectedItemColor: ColorSys.primary,
          unselectedItemColor: Colors.grey,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedLabelStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 11,
                letterSpacing: -0.2,
                color: ColorSys.colorBlue1000,
                fontWeight: FontWeight.w500,
              ),
          unselectedLabelStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 11,
                letterSpacing: -0.2,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
        );

        return navbarKey != null
            ? CustomShowcase(
                showcaseKey: navbarKey,
                description: "Navigate through the app using the bottom bar!",
                imageIndex: 2, // Different image for navbar showcase
                isFinished: true, // Last showcase in sequence
                child: bottomNavBar,
                borderRadius: 0, // No border radius for navbar
                overlayPadding: const EdgeInsets.all(8),
                showAbove: true, // Show showcase above navbar
              )
            : bottomNavBar;
      }),
    );
  }

  List<Widget> _buildScreens() => [
        const SettingScreen(),
        const ReportScreen(),
        ModuleScreen(),
        const AchievementsScreen(),
        GroupScreen(),
      ];

  List<BottomNavigationBarItem> _navBarsItems(
      CustomNavbarController navController, BuildContext context) {
    return ['Settings', 'Reports', 'Home', 'Achievements', 'Chat']
        .map((label) => _buildNavItem(label, navController, context))
        .toList();
  }

  BottomNavigationBarItem _buildNavItem(String label,
      CustomNavbarController navController, BuildContext context) {
    return BottomNavigationBarItem(
      icon: Obx(() {
        return Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (label == 'Settings' &&
                  navController.userImage.value.isNotEmpty)
                CircleAvatar(
                  radius: 14,
                  backgroundImage: AssetImage(navController.userImage.value),
                )
              else
                SvgPicture.asset(
                  navController.currentIndex.value == _getTabIndex(label)
                      ? _getSelectedIconPath(label)
                      : _getIconPath(label),
                  width: 24,
                  height: 24,
                ),
            ],
          ),
        );
      }),
      label: label,
    );
  }

  int _getTabIndex(String label) {
    const tabIndexes = {
      'Settings': 0,
      'Reports': 1,
      'Home': 2,
      'Achievements': 3,
      'Chat': 4
    };
    return tabIndexes[label] ?? -1;
  }

  String _getIconPath(String label) =>
      'assets/images/${label.toLowerCase()}.svg';

  String _getSelectedIconPath(String label) =>
      'assets/images/${label.toLowerCase()}_selected.svg';
}
