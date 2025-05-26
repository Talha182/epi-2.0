// ignore_for_file: file_names

import 'package:epi/widgets/customAppBar.dart';
import 'package:flutter/material.dart';
import 'package:epi/utils/ColorsSys.dart';

class ProfileScreen extends StatelessWidget {
  final String name;
  final String imageUrl;
  final int xpPoints;
  final int rank;
  const ProfileScreen(
      {super.key,
      required this.name,
      required this.xpPoints,
      required this.rank,
      required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final appTheme = Theme.of(context).textTheme;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        showBackButton: true,
        title: "Profile",
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.05,
          vertical: screenHeight * 0.02,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Profile Picture
            CircleAvatar(
              radius: screenWidth * 0.15, 
              backgroundColor: Colors.grey.shade200,
              backgroundImage: AssetImage(imageUrl), 
            ),
            SizedBox(height: screenHeight * 0.015),

            Text(
              name,
              style: appTheme.titleLarge?.copyWith(
                color: ColorSys.primary,
                fontWeight: FontWeight.bold,
                fontSize: screenWidth * 0.06, 
              ),
            ),
            SizedBox(
              height: 8,
            ),
            Text(
              "@${name}12",
              style: appTheme.bodySmall?.copyWith(
                color: ColorSys.primary,
                fontSize: screenWidth * 0.04,
              ),
            ),
            SizedBox(height: screenHeight * 0.005),
            Text(
              "Joined January 2024",
              style: appTheme.bodySmall?.copyWith(
                color: ColorSys.primary,
                fontSize: screenWidth * 0.035,
              ),
            ),
            SizedBox(height: screenHeight * 0.03),

            // XP Points & Rank Card
            Container(
              padding: EdgeInsets.symmetric(
                vertical: screenHeight * 0.02,
                horizontal: screenWidth * 0.05,
              ),
              decoration: BoxDecoration(
                color: ColorSys.secondaryLight,
                borderRadius: BorderRadius.circular(screenWidth * 0.04),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Column(
                    children: [
                      Text(
                        "XP Points",
                        style: appTheme.bodySmall?.copyWith(
                          color: ColorSys.primary,
                          fontSize: screenWidth * 0.035,
                        ),
                      ),
                      Text(
                        xpPoints.toString(),
                        style: appTheme.bodyLarge?.copyWith(
                          color: ColorSys.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: screenWidth * 0.05,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    height: screenHeight * 0.08,
                    width: 1,
                    color: ColorSys.primary,
                  ),
                  Column(
                    children: [
                      Text(
                        "Rank",
                        style: appTheme.bodySmall?.copyWith(
                          color: ColorSys.primary,
                          fontSize: screenWidth * 0.035,
                        ),
                      ),
                      Text(
                        rank.toString(),
                        style: appTheme.bodyLarge?.copyWith(
                          color: ColorSys.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: screenWidth * 0.05,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: screenHeight * 0.03),

            // Badges Section
            Text(
              "Badges",
              style: appTheme.titleLarge?.copyWith(
                color: ColorSys.primary,
                fontWeight: FontWeight.bold,
                fontSize: screenWidth * 0.05,
              ),
            ),
            SizedBox(height: screenHeight * 0.02),

            // Badges Grid
            Padding(
              padding: EdgeInsets.symmetric(
                vertical: screenHeight * 0.015,
                horizontal: screenWidth * 0.1,
              ),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: screenWidth * 0.06,
                  mainAxisSpacing: screenHeight * 0.02,
                  childAspectRatio: 1.1,
                ),
                itemCount: 4, // Number of badges
                itemBuilder: (context, index) {
                  List<Map<String, String>> badges = [
                    {
                      "image": "assets/images/influencer.png",
                      "title": "Influencer"
                    },
                    {
                      "image": "assets/images/curious_bird.png",
                      "title": "Curious Bird"
                    },
                    {
                      "image": "assets/images/high_achiever.png",
                      "title": "High Achiever"
                    },
                    {
                      "image": "assets/images/rising_star.png",
                      "title": "Rising Star"
                    },
                  ];

                  return Column(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          // Background Container
                          Container(
                            width: screenWidth * 0.25,
                            height: screenWidth * 0.18,
                            decoration: BoxDecoration(
                              color: ColorSys.primaryLight,
                              borderRadius:
                                  BorderRadius.circular(screenWidth * 0.05),
                            ),
                          ),

                          // Badge Circle Avatar
                          Positioned(
                            top: -screenWidth * 0.025,
                            child: CircleAvatar(
                              radius: screenWidth * 0.10,
                              backgroundColor: Colors.transparent,
                              backgroundImage: AssetImage(
                                  badges[index]["image"]!), // Badge Image
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      Text(
                        badges[index]["title"]!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: screenWidth * 0.035,
                          fontWeight: FontWeight.bold,
                          color: ColorSys.primary,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
