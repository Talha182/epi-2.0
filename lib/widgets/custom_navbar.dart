import 'package:epi/screens/achievements/achievement_screen.dart';
import 'package:epi/screens/chat/group_screen.dart';
import 'package:epi/screens/reports/reportScreen.dart';
import 'package:epi/screens/settings/setting_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import '../screens/modules/module_screen.dart';
import '../utils/ColorsSys.dart';
import 'custom_navbar_controller.dart';

class CustomNavbar extends StatelessWidget {
  const CustomNavbar({super.key});

  @override
  Widget build(BuildContext context) {
    final navController = Get.find<CustomNavbarController>();
    return
        PersistentTabView(  
          bottomScreenMargin: 30,
          context,
          controller: navController.tabController,
          screens: _buildScreens(),
          items: _navBarsItems(navController, context),
          navBarStyle: NavBarStyle.simple,
          navBarHeight: 65,
          onItemSelected: (index) {
            navController.currentIndex.value = index;
          },
        );
  }

  List<Widget> _buildScreens() => [
        SettingScreen(),
        ReportScreen(),
        ModuleScreen(),
        AchievementsScreen(),
        GroupScreen(),
      ];
  List<PersistentBottomNavBarItem> _navBarsItems(
      CustomNavbarController navController, BuildContext context) {
    return ['Settings', 'Reports', 'Home', 'Achievements', 'Chat']
        .map((label) => _buildPersistentNavItem(label, navController, context))
        .toList();
  }
PersistentBottomNavBarItem _buildPersistentNavItem(String labelKey,
      CustomNavbarController navController, BuildContext context) {
    return PersistentBottomNavBarItem(
      icon: Obx(() {
        return Padding(
          padding: EdgeInsets.only(bottom: 10), // ✅ Reduce bottom spacing
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (labelKey == 'Settings' &&
                  navController.userImage.value.isNotEmpty)
                CircleAvatar(
                  radius: 14,
                  backgroundImage: AssetImage(navController.userImage.value),
                )
              else
                SvgPicture.asset(
                  navController.currentIndex.value == _getTabIndex(labelKey)
                      ? _getSelectedIconPath(labelKey)
                      : _getIconPath(labelKey),
                ),
              SizedBox(height: 2), // ✅ Reduce space between icon and text
              Text(
                labelKey,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 11, // ✅ Keep font size 12
                      letterSpacing: -0.2, // ✅ Reduce spacing to fit better
                      color: ColorSys.colorBlue1000,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ],
          ),
        );
      }),
      activeColorPrimary: ColorSys.primary,
      inactiveColorPrimary: Colors.grey,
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
