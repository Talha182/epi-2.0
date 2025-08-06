import 'package:epi/utils/ColorsSys.dart';
import 'package:epi/widgets/customAppBar.dart';
import 'package:flutter/material.dart';
import '../../widgets/custom_tabbar.dart';
import 'badge_screen.dart';
import 'leaderboard_screen.dart';

class AchievementsScreen extends StatelessWidget {
  final bool? showBackButton;
  const AchievementsScreen({super.key, this.showBackButton});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final appTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: CustomAppBar(
        showNotificationIcon: true,
        showProfileImage: true,
        showBackButton: showBackButton ?? false,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
        child: Column(
          children: [
            SizedBox(height: screenHeight * 0.02), 

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Achievements", style: appTheme.headlineSmall?.copyWith(color: ColorSys.primary),),
                SizedBox()
                // IconButton(
                //     onPressed: () {},
                //     icon: Icon(
                //       Icons.share_rounded,
                //       color: ColorSys.primary,
                //     ))
              ],
            ),
            SizedBox(height: screenHeight * 0.02),
            Expanded(
              child: CustomTabBar(
                tabTitles: ["Badges", "Leaderboard"],
                tabScreens: [
                  BadgeScreen(),
                  LeaderboardScreen(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
