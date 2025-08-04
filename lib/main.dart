import 'package:epi/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'app.dart';
import 'floor/database_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  await Get.put(DatabaseService()).init();
  final notificationService = NotificationService();
  await notificationService.init();
  Get.put(notificationService);
  // Retrieve or set userId
  final box = GetStorage();
  int? userId = box.read('userId');
  

  // Schedule motivational notifications
  if(userId != null){
  await notificationService.scheduleMotivationalNotifications(userId: userId);

  }

  runApp(MyApp());
}
