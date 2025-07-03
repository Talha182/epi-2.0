import 'package:epi/routes/app_routes.dart';
import 'package:epi/screens/acknowledgement_screen.dart';
import 'package:epi/screens/chat/group_setting.dart';
import 'package:epi/screens/settings/bookmark/bookmark_screen.dart';
import 'package:epi/screens/settings/help/help_screen.dart';
import 'package:epi/screens/settings/notificationSettings.dart';
import 'package:epi/widgets/customAppBar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../utils/ColorsSys.dart';
import 'edit_profile.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class SettingScreen extends StatelessWidget {
  const SettingScreen({super.key});

  void _logout() {
    final box = GetStorage();
    box.remove('isLoggedIn');
    Get.offNamed(AppRoutes.ONBOARDING);
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final iconSize = screenWidth * 0.06;
    final appTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: CustomAppBar(
        showSearchIcon: true,
        showNotificationIcon: true,
        showProfileImage: true,
      ),
      body: AnimationLimiter(
        child: ListView(
          children: AnimationConfiguration.toStaggeredList(
            duration: const Duration(milliseconds: 375),
            childAnimationBuilder: (widget) => SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: widget,
              ),
            ),
            children: [
              /// **Header Image**
              Container(
                height: screenHeight * 0.3,
                width: double.infinity,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/images/settings_main.png'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.02),

              /// **Settings Tiles**
              Padding(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                child: AnimationLimiter(
                  child: Column(
                    children: AnimationConfiguration.toStaggeredList(
                      duration: const Duration(milliseconds: 375),
                      childAnimationBuilder: (widget) => SlideAnimation(
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: widget,
                        ),
                      ),
                      children: [
                        _buildListTile(
                          icon: 'assets/images/bookmark.svg',
                          title: 'Bookmarks',
                          onTap: () {
                            Get.to(() => BookmarkScreen(),
                                transition: Transition.rightToLeft,
                                curve: Curves.ease,
                                duration: Duration(milliseconds: 200));
                          },
                          iconSize: iconSize,
                          textStyle: appTheme.bodyLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        _divider(),
                        _buildListTile(
                          icon: 'assets/images/notification-icon.svg',
                          title: 'Notifications',
                          onTap: () {
                            Get.to(() => NotificationSettingScreen(),
                                transition: Transition.rightToLeft,
                                curve: Curves.ease,
                                duration: Duration(milliseconds: 200));
                          },
                          iconSize: iconSize,
                          textStyle: appTheme.bodyLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        _divider(),
                        _buildListTile(
                          icon: 'assets/images/profile.svg',
                          title: 'Account',
                          onTap: () {
                            Get.to(() => EditProfileScreen(),
                                transition: Transition.rightToLeft,
                                curve: Curves.ease,
                                duration: Duration(milliseconds: 200));
                          },
                          iconSize: iconSize,
                          textStyle: appTheme.bodyLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        _divider(),
                        _buildListTile(
                          icon: 'assets/images/info.svg',
                          title: 'Help',
                          onTap: () {
                            Get.to(() => HelpScreen(),
                                transition: Transition.rightToLeft,
                                curve: Curves.ease,
                                duration: Duration(milliseconds: 200));
                          },
                          iconSize: iconSize,
                          textStyle: appTheme.bodyLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        _divider(),
                        _buildListTile(
                          icon: 'assets/images/info.svg',
                          title: 'Acknowledgements',
                          onTap: () {
                            Get.to(() => AcknowledgmentScreen());
                          },
                          iconSize: iconSize,
                          textStyle: appTheme.bodyLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        _divider(),
                        ListTile(
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: screenWidth * 0.05),
                          leading: Icon(Icons.logout, color: ColorSys.primary),
                          title: Text(
                            'Logout',
                            style: appTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: ColorSys.primary),
                          ),
                          onTap: () {
                            Get.dialog(
                              Dialog(
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16)),
                                insetPadding: EdgeInsets.symmetric(
                                    horizontal: 24, vertical: 24),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 20, horizontal: 20),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      SizedBox(height: 10),
                                      Text("Logout",
                                          textAlign: TextAlign.center,
                                          style: appTheme.headlineSmall
                                              ?.copyWith(
                                                  color: ColorSys.primary,
                                                  fontWeight: FontWeight.bold)),
                                      SizedBox(height: 16),
                                      Text(
                                        "Are you sure you want to logout?",
                                        textAlign: TextAlign.center,
                                        style: TextStyle(fontSize: 14),
                                      ),
                                      SizedBox(height: 20),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: ColorSys.primary,
                                          foregroundColor: Colors.white,
                                        ),
                                        onPressed: () {
                                          Get.back();
                                          _logout();
                                        },
                                        child: Text("Yes"),
                                      ),
                                      OutlinedButton(
                                        style: OutlinedButton.styleFrom(
                                          side: BorderSide(
                                              color: ColorSys.primary),
                                          foregroundColor: ColorSys.primary,
                                        ),
                                        onPressed: () => Get.back(),
                                        child: Text("No"),
                                      ),
                                      SizedBox(height: 10),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        SizedBox(
                          height: 40,
                        )
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// **Reusable ListTile Builder**
  Widget _buildListTile({
    required String icon,
    required String title,
    required VoidCallback onTap,
    required double iconSize,
    required TextStyle? textStyle,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      leading: SvgPicture.asset(icon, width: iconSize, height: iconSize),
      title: Text(title, style: textStyle),
      onTap: onTap,
    );
  }

  /// **Reusable Divider**
  Widget _divider() {
    return const Divider(thickness: 1, height: 10);
  }
}
