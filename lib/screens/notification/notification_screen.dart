import 'package:epi/screens/achievements/achievement_screen.dart';
import 'package:epi/widgets/customAppBar.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:epi/floor/database_service.dart';
import 'package:epi/floor/Entities/notification_entity.dart';
import '../../utils/ColorsSys.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final DatabaseService databaseService = Get.find<DatabaseService>();
    final GetStorage box = GetStorage();

    const double verticalSpacingSmall = 8.0;
    const double verticalSpacingLarge = 24.0;
    const double horizontalPadding = 16.0;
    const double titlePadding = 16.0;

    Future<Map<String, List<NotificationEntity>>> _fetchNotifications() async {
      int? userId = box.read('userId');
      if (userId == null) {
        final users = await databaseService.userDao.findAllUsers();
        if (users.isNotEmpty) {
          userId = users.first.id;
        } else {
          return {};
        }
      }

      final notifications = await databaseService.notificationDao.getNotificationsForUser(userId!);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(Duration(days: 1));
      final last7Days = today.subtract(Duration(days: 7));

      final groupedNotifications = {
        'Today': <NotificationEntity>[],
        'Yesterday': <NotificationEntity>[],
        'Last 7 Days': <NotificationEntity>[],
      };

      for (var notification in notifications) {
        final createdAt = notification.createdAt;
        if (createdAt.isAfter(today)) {
          groupedNotifications['Today']!.add(notification);
        } else if (createdAt.isAfter(yesterday)) {
          groupedNotifications['Yesterday']!.add(notification);
        } else if (createdAt.isAfter(last7Days)) {
          groupedNotifications['Last 7 Days']!.add(notification);
        }
      }

      return groupedNotifications;
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        title: "Notifications",
        showBackButton: true,
        showProfileImage: true,
      ),
      body: SafeArea(
        child: FutureBuilder<Map<String, List<NotificationEntity>>>(
          future: _fetchNotifications(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return const Center(child: Text('Error loading notifications'));
            }
            final groupedNotifications = snapshot.data ?? {};
            if (groupedNotifications.isEmpty || groupedNotifications.values.every((list) => list.isEmpty)) {
              return const Center(child: Text('No notifications available'));
            }

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Today Section
                  if (groupedNotifications['Today']!.isNotEmpty) ...[
                    Padding(
                      padding: EdgeInsets.only(
                          bottom: titlePadding, left: horizontalPadding),
                      child: Text(
                        'Today',
                        style: textTheme.titleLarge?.copyWith(
                          color: ColorSys.primary,
                        ),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: ColorSys.primaryLight,
                      ),
                      child: Column(
                        children: groupedNotifications['Today']!
                            .asMap()
                            .entries
                            .map((entry) => Column(
                                  children: [
                                    NotificationCard(
                                      image: _getImageForNotification(entry.value),
                                      messageParts: [
                                        TextSpan(
                                          text: entry.value.message,
                                          style: textTheme.bodyMedium?.copyWith(
                                            color: ColorSys.primary,
                                          ),
                                        ),
                                        if (entry.value.action != null)
                                          TextSpan(
                                            text: ' Click to view.',
                                            style: textTheme.bodyMedium?.copyWith(
                                              color: ColorSys.primary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            recognizer: TapGestureRecognizer()
                                              ..onTap = () {
                                                if (entry.value.type == 'badge') {
                                                  Get.to(() => AchievementsScreen(showBackButton: true,));
                                                } else if (entry.value.type == 'module' || entry.value.type == 'motivational') {
                                                  Get.toNamed('/modules');
                                                }
                                              },
                                          ),
                                      ],
                                      onTap: () {
                                        if (entry.value.type == 'badge') {
                                                  Get.to(() => AchievementsScreen(showBackButton: true,));
                                        } else if (entry.value.type == 'module' || entry.value.type == 'motivational') {
                                          Get.toNamed('/modules');
                                        }
                                      },
                                    ),
                                    if (entry.key < groupedNotifications['Today']!.length - 1)
                                      SizedBox(height: verticalSpacingSmall),
                                  ],
                                ))
                            .toList(),
                      ),
                    ),
                    SizedBox(height: verticalSpacingLarge),
                  ],

                  // Yesterday Section
                  if (groupedNotifications['Yesterday']!.isNotEmpty) ...[
                    Padding(
                      padding: EdgeInsets.only(
                          bottom: titlePadding, left: horizontalPadding),
                      child: Text(
                        'Yesterday',
                        style: textTheme.bodyLarge?.copyWith(
                          color: ColorSys.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: ColorSys.primaryLight,
                      ),
                      child: Column(
                        children: groupedNotifications['Yesterday']!
                            .asMap()
                            .entries
                            .map((entry) => Column(
                                  children: [
                                    NotificationCard(
                                      image: _getImageForNotification(entry.value),
                                      messageParts: [
                                        TextSpan(
                                          text: entry.value.message,
                                          style: textTheme.bodySmall?.copyWith(
                                            color: ColorSys.primary,
                                          ),
                                        ),
                                        if (entry.value.action != null)
                                          TextSpan(
                                            text: ' Click to view.',
                                            style: textTheme.bodySmall?.copyWith(
                                              color: ColorSys.primary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            recognizer: TapGestureRecognizer()
                                              ..onTap = () {
                                                if (entry.value.type == 'badge') {
                                                  Get.to(() => AchievementsScreen(showBackButton: true));
                                                } else if (entry.value.type == 'module' || entry.value.type == 'motivational') {
                                                  Get.toNamed('/modules');
                                                }
                                              },
                                          ),
                                      ],
                                      onTap: () {
                                        if (entry.value.type == 'badge') {
                                                  Get.to(() => AchievementsScreen(showBackButton: true,));
                                        } else if (entry.value.type == 'module' || entry.value.type == 'motivational') {
                                          Get.toNamed('/modules');
                                        }
                                      },
                                    ),
                                    if (entry.key < groupedNotifications['Yesterday']!.length - 1)
                                      SizedBox(height: verticalSpacingSmall),
                                  ],
                                ))
                            .toList(),
                      ),
                    ),
                    SizedBox(height: verticalSpacingLarge),
                  ],

                  // Last 7 Days Section
                  if (groupedNotifications['Last 7 Days']!.isNotEmpty) ...[
                    Padding(
                      padding: EdgeInsets.only(
                          bottom: titlePadding, left: horizontalPadding),
                      child: Text(
                        'Last 7 Days',
                        style: textTheme.bodyLarge?.copyWith(
                          color: ColorSys.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: ColorSys.primaryLight,
                      ),
                      child: Column(
                        children: groupedNotifications['Last 7 Days']!
                            .asMap()
                            .entries
                            .map((entry) => Column(
                                  children: [
                                    NotificationCard(
                                      image: _getImageForNotification(entry.value),
                                      messageParts: [
                                        TextSpan(
                                          text: entry.value.message,
                                          style: textTheme.bodySmall?.copyWith(
                                            color: ColorSys.primary,
                                          ),
                                        ),
                                        if (entry.value.action != null)
                                          TextSpan(
                                            text: ' Click to view.',
                                            style: textTheme.bodySmall?.copyWith(
                                              color: ColorSys.primary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            recognizer: TapGestureRecognizer()
                                              ..onTap = () {
                                                if (entry.value.type == 'badge') {
                                                  Get.to(() => AchievementsScreen());
                                                } else if (entry.value.type == 'module' || entry.value.type == 'motivational') {
                                                  Get.toNamed('/modules');
                                                }
                                              },
                                          ),
                                      ],
                                      onTap: () {
                                        if (entry.value.type == 'badge') {
                                          Get.to(() => AchievementsScreen());
                                        } else if (entry.value.type == 'module' || entry.value.type == 'motivational') {
                                          Get.toNamed('/modules');
                                        }
                                      },
                                    ),
                                    if (entry.key < groupedNotifications['Last 7 Days']!.length - 1)
                                      SizedBox(height: verticalSpacingSmall),
                                  ],
                                ))
                            .toList(),
                      ),
                    ),
                    SizedBox(height: verticalSpacingLarge),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  String _getImageForNotification(NotificationEntity notification) {
    if (notification.type == 'badge') {
      switch (notification.actionId) {
        case 1:
          return "assets/images/influencer.png";
        case 2:
          return "assets/images/curious_bird.png";
        case 3:
          return "assets/images/high_achiever.png";
        case 4:
          return "assets/images/rising_star.png";
        case 5:
          return "assets/images/the_solver.png";
        case 6:
          return "assets/images/grand_scholar.png";
        default:
          return "assets/images/noti1.png";
      }
    }
    return "assets/images/noti1.png"; // Default image for module and motivational notifications
  }
}

class NotificationCard extends StatelessWidget {
  final String image;
  final List<TextSpan> messageParts;
  final VoidCallback onTap;

  const NotificationCard({
    super.key,
    required this.image,
    required this.messageParts,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          color: ColorSys.primaryLight,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset(
              image,
              width: 50,
              height: 50,
            ),
            const SizedBox(width: 12.0),
            Expanded(
              child: RichText(
                text: TextSpan(
                  children: messageParts,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}