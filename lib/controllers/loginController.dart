// ignore_for_file: file_names
import 'package:epi/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:epi/floor/database_service.dart';
import 'package:epi/floor/Entities/user_entity.dart';

import '../utils/ColorsSys.dart';

class LoginController extends GetxController {
  final TextEditingController phoneNumberController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  RxBool obscureText = true.obs; // For toggling password visibility
  RxBool isLoading = false.obs; // Loading indicator state
  final box = GetStorage(); // For session management

  // ✅ Login Function
  Future<void> loginUser() async {
    if (phoneNumberController.text.isEmpty || passwordController.text.isEmpty) {
      _showSnackbar(
        title: "Error",
        message: "Please enter both email and password",
        backgroundColor: ColorSys.primary,
      );
      return;
    }

    isLoading.value = true;
    try {
      // ✅ Initialize the Floor Database
      final database = DatabaseService();
      final userDao = database.userDao;

      // 🔍 Query User from Floor Database by email
      User? user = await userDao.findUserByPhone(phoneNumberController.text.trim());

      // ✅ Match password
      if (user != null && user.password == passwordController.text.trim()) {
        // Store user session in GetStorage
        box.write('isLoggedIn', true);
        box.write('userId', user.id);
        box.write('userName', user.name);
        box.write('userImage', user.imagePath);

        _showSnackbar(
          title: "Success",
          message: "Login Successful!",
          backgroundColor: ColorSys.primary,
        );

        // Navigate to CustomNavbar
        Get.offNamed(AppRoutes.NAVBAR);
      } else {
        _showSnackbar(
          title: "Error",
          message: "Invalid email or password",
          backgroundColor: ColorSys.primary,
        );
      }
    } catch (e) {
      _showSnackbar(
        title: "Error",
        message: "Something went wrong: $e",
        backgroundColor: ColorSys.primary,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // ✅ Snackbar Function with Themed Styling
  void _showSnackbar(
      {required String title,
      required String message,
      required Color backgroundColor}) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: backgroundColor,
      colorText: Colors.white,
      duration: Duration(seconds: 2),
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      borderRadius: 12,
      snackStyle: SnackStyle.FLOATING,
      messageText: Text(
        message,
        style: Get.textTheme.bodySmall?.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: Colors.white,
        ),
      ),
      titleText: Text(
        title,
        style: Get.textTheme.bodySmall?.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  // ✅ Clear Fields
  void clearFields() {
    phoneNumberController.clear();
    passwordController.clear();
  }

  @override
  void dispose() {
    phoneNumberController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
