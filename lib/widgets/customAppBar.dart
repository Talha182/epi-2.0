// ignore_for_file: file_names

import 'package:epi/screens/notification/notification_screen.dart';
import 'package:epi/screens/chatbot_screen.dart'; // Add this import for ChatbotScreen
import 'package:epi/utils/ColorsSys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart'; // Added for SVG support
import 'package:get/get.dart';
import 'package:showcaseview/showcaseview.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final bool showBackButton;
  final bool showSearchIcon;
  final bool showNotificationIcon;
  final bool showProfileImage;
  final bool showFavoriteIcon;
  final bool showThreeDots;
  final bool showBookmark; // Single parameter for bookmark
  final VoidCallback? onBackPressed;
  final VoidCallback? onSearchPressed;
  final VoidCallback? onNotificationPressed;
  final VoidCallback? onProfilePressed;
  final VoidCallback? onFavoritePressed;
  final VoidCallback? onThreeDotsPressed;
  final VoidCallback? onBookmarkPressed;
  final List<GlobalKey>? showcaseKeys;

  const CustomAppBar({
    super.key,
    this.title,
    this.showBackButton = false,
    this.showSearchIcon = false,
    this.showNotificationIcon = false,
    this.showProfileImage = false,
    this.showFavoriteIcon = false,
    this.showThreeDots = false,
    this.showBookmark = false, // Default to false
    this.onBackPressed,
    this.onSearchPressed,
    this.onNotificationPressed,
    this.onProfilePressed,
    this.onFavoritePressed,
    this.onThreeDotsPressed,
    this.onBookmarkPressed,
    this.showcaseKeys,
  });

  @override
  Widget build(BuildContext context) {
    void startShowcase(BuildContext context) {
      if (showcaseKeys != null && showcaseKeys!.isNotEmpty) {
        ShowCaseWidget.of(context).startShowCase(showcaseKeys!);
      }
    }

    final RxBool isBookmarked = false.obs;
    double screenWidth = MediaQuery.of(context).size.width;
    double iconSize = screenWidth * 0.07; // Adjust this value as needed
    iconSize = iconSize.clamp(20.0, 30.0); // Min: 20, Max: 30
    const double actionIconSpacing = 16.0;

    return AppBar(
      scrolledUnderElevation: 0,
      backgroundColor: Colors.white,
      elevation: 0,
      title: title != null
          ? Text(
        title!,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: ColorSys.primary, fontWeight: FontWeight.bold),
      )
          : const SizedBox.shrink(),
      centerTitle: false,
      leading: showBackButton
          ? GestureDetector(
        onTap: onBackPressed ??
                () {
              Get.back();
            },
        child: Icon(
          Icons.arrow_back_ios_new_rounded,
          color: ColorSys.colorBlue1000,
          size: iconSize * 0.8, // Consistent size
        ),
      )
          : Padding(
        padding: const EdgeInsets.only(left: 24),
        child: Image.asset(
          "assets/images/app-logo.png",
        ),
      ),
      actions: [
        if (showSearchIcon)
          Padding(
            padding: const EdgeInsets.only(right: actionIconSpacing),
            child: GestureDetector(
              onTap: onSearchPressed,
              child: Image.asset(
                "assets/images/Search.png",
                width: iconSize * 0.8,
              ),
            ),
          ),
        if (showNotificationIcon)
          Padding(
            padding: const EdgeInsets.only(right: actionIconSpacing),
            child: GestureDetector(
              onTap: () {
                Get.to(() => NotificationScreen());
              },
              child: Image.asset(
                "assets/images/Notification.png",
                width: iconSize, // Consistent size
              ),
            ),
          ),
        if (showFavoriteIcon)
          Padding(
            padding: const EdgeInsets.only(right: actionIconSpacing),
            child: IconButton(
              icon: Image.asset(
                "assets/images/ic-fav.png",
                width: iconSize, // Consistent size
              ),
              onPressed: onFavoritePressed,
            ),
          ),
        if (showBookmark)
          Padding(
            padding: const EdgeInsets.only(right: actionIconSpacing),
            child: GestureDetector(
              onTap: () {
                isBookmarked.value = !isBookmarked.value;
                if (onBookmarkPressed != null) {
                  onBookmarkPressed!();
                }
              },
              child: Obx(
                    () => SvgPicture.asset(
                  isBookmarked.value
                      ? "assets/images/bookmark-filled.svg"
                      : "assets/images/bookmark.svg",
                  width: iconSize * 0.7,
                ),
              ),
            ),
          ),
        if (showThreeDots)
          Padding(
            padding: const EdgeInsets.only(right: actionIconSpacing),
            child: IconButton(
              icon: Icon(
                Icons.more_vert,
                color: ColorSys.colorBlue1000,
                size: iconSize, // Consistent size
              ),
              onPressed: onThreeDotsPressed,
            ),
          ),
        if (showProfileImage)
          GestureDetector(
            onTap: () {
              if (showcaseKeys != null && showcaseKeys!.isNotEmpty) {
                startShowcase(context);
              } else {
                Get.to(() => ChatbotScreen()); // Navigate to ChatbotScreen if no showcaseKeys
              }
            },
            child: Padding(
              padding: const EdgeInsets.only(right: 15.0),
              child: Image.asset(
                "assets/images/app-bird.png",
                width: iconSize, // Consistent size
                fit: BoxFit.cover,
              ),
            ),
          ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}