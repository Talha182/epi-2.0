// ignore_for_file: non_constant_identifier_names, file_names

import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefManager {
  static const String _keyName = "name";
  static const String _keyAge = "age";
  static const String _keyGender = "gender";
  static const String _keyAvatar = "avatar";
  static const String _keyEmail = "email";
  static const String _keyPhoneNo = "phone_no";
  static const String _keyCNICNo = "cnic_no";
  static const String _keyPassword = "password";
  static const String _keyProvince = "province";
  static const String _keyDistrict = "district";
  static const String _keyTehsil = "tehsil";
  static const String _keyUnionConcil = "union_concil";
  static const String _keyEPICenter = "epi_center";
  static const String _keyEducation = "education";
  static const String _keyIsLoggedIn = "isLoggedIn";

  static const String _keyHasSeenIntro = "hasSeenIntro";

  // Save user data (Registration)
  static Future<void> saveUserData({
    required String name,
    required String age,
    required String gender,
    required String avatar,
    required String email,
    required String phoneNo,
    required String CNICNo,
    required String password,
    required String province,
    required String district,
    required String tehsil,
    required String unionConcil,
    required String EPICenter,
    required String education,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyName, name);
    await prefs.setString(_keyAge, age);
    await prefs.setString(_keyGender, gender);
    await prefs.setString(_keyAvatar, avatar);
    await prefs.setString(_keyEmail, email);
    await prefs.setString(_keyPhoneNo, phoneNo);
    await prefs.setString(_keyCNICNo, CNICNo);
    await prefs.setString(_keyPassword, password);
    await prefs.setString(_keyProvince, province);
    await prefs.setString(_keyDistrict, district);
    await prefs.setString(_keyTehsil, tehsil);
    await prefs.setString(_keyUnionConcil, unionConcil);
    await prefs.setString(_keyEPICenter, EPICenter);
    await prefs.setString(_keyEducation, education);
  }

  // Validate user login
  static Future<bool> loginUser(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    String? storedEmail = prefs.getString(_keyEmail);
    String? storedPassword = prefs.getString(_keyPassword);

    if (email == storedEmail && password == storedPassword) {
      await prefs.setBool(_keyIsLoggedIn, true); // Set login state
      return true;
    }
    return false;
  }

  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyName); // Access private key within the class
  }

  static Future<String?> getAvatarName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyAvatar);
  }

  // Check if user is logged in
  static Future<bool> isUserLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  // Logout user
  static Future<void> logoutUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, false);
  }

  // Check if the user has seen the intro video
  static Future<bool> hasSeenIntro() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyHasSeenIntro) ?? false;
  }

  // Mark the intro video as watched
  static Future<void> setIntroWatched() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyHasSeenIntro, true);
  }
}