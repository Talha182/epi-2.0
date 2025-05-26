import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:get/get.dart';

import '../../utils/ColorsSys.dart';

class BadgeScreen extends StatelessWidget {
  
  BadgeScreen({super.key});
  final List<BadgeModel> badges = [
    BadgeModel(
        "Influencer",
        "assets/images/influencer.png",
        "You’re mastering quizzes, keep it going! ",
        "Awarded for receiving a total of 50 upvotes on multiple forum posts."),
    BadgeModel(
        "Curious Bird",
        "assets/images/curious_bird.png",
        "Your curiosity is leading the way... ",
        "Awarded for actively engaging with the app by reading 15 FAQs, clicking on Mithu 15 times for walkthroughs, and liking 10 comments."),
    BadgeModel(
        "High Achiever",
        "assets/images/high_achiever.png",
        "Wohoo! You’re on the finish line!",
        "Awarded for scoring 90% or higher on a quiz."),
    BadgeModel(
        "Rising Star",
        "assets/images/rising_star.png",
        "You’re mastering quizzes, keep it going!",
        "Awarded for showing improvement in a previously attempted quiz."),
    BadgeModel(
        "The Solver",
        "assets/images/the_solver.png",
        "Wohoo! You’re on the finish line!",
        "Awarded for completing a specific number of questions in assessments."),
    BadgeModel(
        "Grand Scholar",
        "assets/images/grand_scholar.png",
        "Wohoo! You’re on the finish line!",
        "Awarded for completing all learning modules in the app."),
  ];

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    return AnimationLimiter(
      child: GridView.builder(
        padding: EdgeInsets.only(top: screenHeight * 0.05),
        itemCount: badges.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, // Two columns
          childAspectRatio: 1.1, // Adjusted for better spacing
          crossAxisSpacing: 16,
          mainAxisSpacing: 8, // Reduced vertical spacing
        ),
        itemBuilder: (context, index) {
          return AnimationConfiguration.staggeredGrid(
            position: index,
            duration: const Duration(milliseconds: 375),
            columnCount: 2, // Matches crossAxisCount
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: BadgeWidget(
                  badge: badges[index],
                  onTap: () => _showBadgeDialog(badges[index], context),
                ),
              ),
            ),
          );
        },
      ),
    );
  }


  void _showBadgeDialog(BadgeModel badge, BuildContext context) {
    final appTheme = Theme.of(context).textTheme;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(screenWidth * 0.05), // Responsive radius
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.05, // Responsive horizontal padding
            vertical: screenHeight * 0.025, // Responsive vertical padding
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              // Close Button
              Align(
                alignment: Alignment.topRight,
                child: GestureDetector(
                  onTap: () => Get.back(),
                  child: Icon(
                    Icons.close,
                    color: ColorSys.primary,
                    size: screenWidth * 0.06, // Responsive icon size
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.03), // Responsive spacing

              Padding(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.06),
                child: Text(
                  badge.heading,
                  textAlign: TextAlign.center,
                  style: appTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: ColorSys.primary,
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.025), // Responsive spacing
              // Badge Image
              Image.asset(
                badge.imagePath,
                height: screenHeight * 0.18, // Responsive image height
              ),
              SizedBox(height: screenHeight * 0.015), // Responsive spacing
              // Badge Title
              Text(
                badge.title,
                style: appTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: ColorSys.primary,
                ),
              ),
              SizedBox(height: screenHeight * 0.035), // Responsive spacing
              // Badge Description
              Padding(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                child: Text(
                  badge.description,
                  textAlign: TextAlign.center,
                  style: appTheme.labelSmall?.copyWith(
                    color: ColorSys.primary,
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.05), // Responsive spacing
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }
}
class BadgeWidget extends StatelessWidget {
  final BadgeModel badge;
  final VoidCallback onTap;

  const BadgeWidget({super.key, required this.badge, required this.onTap});

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double imageSize = screenWidth * 0.25;
    double overlap = imageSize * 0.3;
    final appTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [
              // Container (Card)
              Container(
                height: imageSize - screenWidth * 0.06,
                width: imageSize * 1.3,
                decoration: BoxDecoration(
                  color: ColorSys.primaryLight,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),

              Positioned(
                top: -overlap,
                child: Image.asset(
                  badge.imagePath,
                  height: imageSize,
                ),
              ),
            ],
          ),

          SizedBox(height: 8), // Reduced spacing

          // Badge Title (Below the Container)
          Text(badge.title,
              textAlign: TextAlign.center,
              style: appTheme.bodyLarge?.copyWith(
                  color: ColorSys.primary,
                  fontWeight: FontWeight.bold) // Responsive font size
              ),
        ],
      ),
    );
  }
}

class BadgeModel {
  final String title;
  final String imagePath;
  final String heading;
  final String description;

  BadgeModel(this.title, this.imagePath, this.heading, this.description);
}
