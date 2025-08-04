import 'package:epi/floor/Entities/badge_entitiy.dart';
import 'package:epi/floor/database_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../utils/ColorsSys.dart';

class BadgeModel {
  final String title;
  final String imagePath;
  final String heading;
  final String description;

  BadgeModel(this.title, this.imagePath, this.heading, this.description);

  factory BadgeModel.fromBadgeEntity(BadgeEntity entity) {
    return BadgeModel(
      entity.title,
      entity.imagePath,
      entity.heading,
      entity.description,
    );
  }
}

class BadgeScreen extends StatelessWidget {
  BadgeScreen({super.key});

  final DatabaseService databaseService = Get.put(DatabaseService());
  final GetStorage box = GetStorage();

  Future<List<BadgeModel>> _fetchUserBadges() async {
    // Get user ID from GetStorage
    int? userId = box.read('userId');
    if (userId == null) {
      // Fallback to default user
      final users = await databaseService.userDao.findAllUsers();
      if (users.isEmpty) {
        throw Exception('No user found in database');
      }
      userId = users.first.id;
    }

    final badges = await databaseService.userBadgeDao.findBadgesForUser(userId!);
    return badges.map((badge) => BadgeModel.fromBadgeEntity(badge)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    return FutureBuilder<List<BadgeModel>>(
      future: _fetchUserBadges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const Center(child: Text('Error loading badges'));
        }
        final badges = snapshot.data ?? [];
        if (badges.isEmpty) {
          return const Center(child: Text('No badges earned yet!'));
        }
        return AnimationLimiter(
          child: GridView.builder(
            padding: EdgeInsets.only(top: screenHeight * 0.05),
            itemCount: badges.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.1,
              crossAxisSpacing: 16,
              mainAxisSpacing: 8,
            ),
            itemBuilder: (context, index) {
              return AnimationConfiguration.staggeredGrid(
                position: index,
                duration: const Duration(milliseconds: 375),
                columnCount: 2,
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
      },
    );
  }

  void _showBadgeDialog(BadgeModel badge, BuildContext context) {
    final appTheme = Theme.of(context).textTheme;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(screenWidth * 0.05),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.05,
            vertical: screenHeight * 0.025,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: GestureDetector(
                  onTap: () => Get.back(),
                  child: Icon(
                    Icons.close,
                    color: ColorSys.primary,
                    size: screenWidth * 0.06,
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.03),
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
              SizedBox(height: screenHeight * 0.025),
              Image.asset(
                badge.imagePath,
                height: screenHeight * 0.18,
              ),
              SizedBox(height: screenHeight * 0.015),
              Text(
                badge.title,
                style: appTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: ColorSys.primary,
                ),
              ),
              SizedBox(height: screenHeight * 0.035),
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
              SizedBox(height: screenHeight * 0.05),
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
          SizedBox(height: 8),
          Text(
            badge.title,
            textAlign: TextAlign.center,
            style: appTheme.bodyLarge?.copyWith(
              color: ColorSys.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}