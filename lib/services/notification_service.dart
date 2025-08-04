import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:epi/floor/database_service.dart';
import 'package:epi/floor/Entities/notification_entity.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'dart:math';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  final DatabaseService _databaseService = DatabaseService();
  final GetStorage _box = GetStorage();

  // List of motivational messages
  final List<Map<String, String>> _motivationalMessages = [
    {
      'title': 'Keep Learning!',
      'message': 'Dive into a new module today and boost your knowledge!'
    },
    {
      'title': 'Stay Motivated!',
      'message': 'Every step you take brings you closer to mastery!'
    },
    {
      'title': 'You’ve Got This!',
      'message': 'Complete a quiz today and earn a badge!'
    },
    {
      'title': 'Keep Going!',
      'message': 'Your progress is amazing—tackle another module!'
    },
    {
      'title': 'Learn Something New!',
      'message': 'Explore new content and level up your skills!'
    },
    {
      'title': 'Challenge Yourself!',
      'message': 'Take a quiz and see how much you’ve learned!'
    },
    {
      'title': 'Every Day is a Learning Opportunity!',
      'message': 'Engage with new content and expand your horizons!'
    },
    {
      'title': 'Celebrate Your Progress!',
      'message': 'You’re doing great—keep up the hard work!'
    },
    {
      'title': 'Knowledge is Power!',
      'message': 'Empower yourself by completing another module!'
    },
    {
      'title': 'Stay Curious!',
      'message': 'There’s always more to learn—dive into a new topic!'
    },
    {
      'title': 'Keep Pushing Forward!',
      'message': 'Your dedication is inspiring—let’s keep it going!'
    },
  ];

  Future<void> init() async {
    tz.initializeTimeZones();
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings();
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );
    
    // Request exact alarm permission for Android
    final androidImplementation = _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidImplementation != null) {
      await androidImplementation.requestExactAlarmsPermission();
    }

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (response) {
        if (response.payload != null) {
          final payload = response.payload!.split(':');
          if (payload[0] == 'badge') {
            Get.toNamed('/badges');
          } else if (payload[0] == 'module' || payload[0] == 'motivational') {
            Get.toNamed('/modules');
          }
        }
      },
    );

    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );

    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  Future<void> showBadgeNotification({
    required int userId,
    required String badgeTitle,
    required int badgeId,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'badge_channel',
      'Badge Notifications',
      channelDescription: 'Notifications for badge achievements',
      importance: Importance.max,
      priority: Priority.high,
    );
    const NotificationDetails notificationDetails =
        NotificationDetails(android: androidDetails);

    await _flutterLocalNotificationsPlugin.show(
      badgeId,
      'Badge Earned: $badgeTitle',
      'Congratulations! You earned the $badgeTitle badge!',
      notificationDetails,
      payload: 'badge:$badgeId',
    );

    final notification = NotificationEntity(
      userId: userId,
      title: 'Badge Earned: $badgeTitle',
      message: 'Congratulations! You earned the $badgeTitle badge!',
      type: 'badge',
      action: 'view_badge',
      actionId: badgeId,
      createdAt: DateTime.now(),
    );

    await _databaseService.notificationDao.insertNotification(notification);
  }

  Future<void> showModuleCompletionNotification({
    required int userId,
    required String moduleTitle,
    required int moduleId,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'module_channel',
      'Module Completion Notifications',
      channelDescription: 'Notifications for module completions',
      importance: Importance.max,
      priority: Priority.high,
    );
    const NotificationDetails notificationDetails =
        NotificationDetails(android: androidDetails);

    await _flutterLocalNotificationsPlugin.show(
      moduleId,
      'Module Completed: $moduleTitle',
      'Congratulations! You completed the $moduleTitle module!',
      notificationDetails,
      payload: 'module:$moduleId',
    );

    final notification = NotificationEntity(
      userId: userId,
      title: 'Module Completed: $moduleTitle',
      message: 'Congratulations! You completed the $moduleTitle module!',
      type: 'module',
      action: 'view_module',
      actionId: moduleId,
      createdAt: DateTime.now(),
    );

    await _databaseService.notificationDao.insertNotification(notification);
  }

  Future<void> scheduleMotivationalNotifications({
    required int userId,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'motivational_channel',
      'Motivational Notifications',
      channelDescription: 'Periodic motivational notifications',
      importance: Importance.max,
      priority: Priority.high,
    );
    const NotificationDetails notificationDetails =
        NotificationDetails(android: androidDetails);

    // Randomly select a motivational message
    final random = Random();
    final message = _motivationalMessages[random.nextInt(_motivationalMessages.length)];

    // Schedule daily at 9 AM
    final now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      9, // 9 AM
    );

    // If the scheduled time is in the past, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(Duration(days: 1));
    }

    await _flutterLocalNotificationsPlugin.zonedSchedule(
      userId * 1000, // Unique ID for motivational notifications
      message['title'],
      message['message'],
      scheduledDate,
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time, // Repeat daily
      payload: 'motivational:0',
    );

    // Store in database
    final notification = NotificationEntity(
      userId: userId,
      title: message['title']!,
      message: message['message']!,
      type: 'motivational',
      action: 'view_modules',
      actionId: null,
      createdAt: DateTime.now(),
    );

    await _databaseService.notificationDao.insertNotification(notification);
  }
}