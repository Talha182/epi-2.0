// ignore_for_file: file_names

import 'package:epi/floor/Entities/user_entity.dart';
import 'package:epi/floor/database_service.dart';
import 'package:epi/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../utils/ColorsSys.dart';

class RegistrationController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final pageController = PageController();
  var currentPage = 0.obs;
  var isPolicyAccepted = false.obs;
  @override
  void onInit() {
    super.onInit();
    DatabaseService().init();
    if (provinces.isNotEmpty) {
      provinceController.text = provinces.first;
      districts.value = districtsMap[provinces.first] ?? [];
    }
  }

  final nameController = TextEditingController();
  final ageController = TextEditingController();
  final genderController = TextEditingController();
  final phoneController = TextEditingController();
  final cnicController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final provinceController = TextEditingController();
  final districtController = TextEditingController();
  final tehsilController = TextEditingController();
  final unionCouncilController = TextEditingController();
  final epiCenterController = TextEditingController();
  final educationController = TextEditingController();
  final serviceYearsController = TextEditingController();

  List<String> imagePaths = [
    'assets/images/boy.png',
    'assets/images/women.png',
    'assets/images/girl.png',
    'assets/images/men.png'
  ];
  var selectedImage = ''.obs;

  var isNextButtonEnabled = false.obs;

  // Sample data for cascading dropdowns
  final List<String> provinces = ['Province A', 'Province B'];
  final Map<String, List<String>> districtsMap = {
    'Province A': ['District A1', 'District A2'],
    'Province B': ['District B1', 'District B2'],
  };
  final Map<String, List<String>> tehsilsMap = {
    'District A1': ['Tehsil A1-1', 'Tehsil A1-2'],
    'District A2': ['Tehsil A2-1', 'Tehsil A2-2'],
    'District B1': ['Tehsil B1-1', 'Tehsil B1-2'],
    'District B2': ['Tehsil B2-1', 'Tehsil B2-2'],
  };
  final Map<String, List<String>> unionCouncilsMap = {
    'Tehsil A1-1': ['UC A1-1-1', 'UC A1-1-2'],
    'Tehsil A1-2': ['UC A1-2-1', 'UC A1-2-2'],
    'Tehsil A2-1': ['UC A2-1-1', 'UC A2-1-2'],
    'Tehsil A2-2': ['UC A2-2-1', 'UC A2-2-2'],
    'Tehsil B1-1': ['UC B1-1-1', 'UC B1-1-2'],
    'Tehsil B1-2': ['UC B1-2-1', 'UC B1-2-2'],
    'Tehsil B2-1': ['UC B2-1-1', 'UC B2-1-2'],
    'Tehsil B2-2': ['UC B2-2-1', 'UC B2-2-2'],
  };

  RxList<String> districts = <String>[].obs;
  RxList<String> tehsils = <String>[].obs;
  RxList<String> unionCouncils = <String>[].obs;

  void onProvinceChanged(String province) {
    provinceController.text = province;
    districts.value = districtsMap[province] ?? [];
    districtController.clear();
    tehsilController.clear();
    unionCouncilController.clear();
    tehsils.value = [];
    unionCouncils.value = [];
    validateForm();
  }

  void onDistrictChanged(String district) {
    districtController.text = district;
    tehsils.value = tehsilsMap[district] ?? [];
    tehsilController.clear();
    unionCouncilController.clear();
    unionCouncils.value = [];
    validateForm();
  }

  void onTehsilChanged(String tehsil) {
    tehsilController.text = tehsil;
    unionCouncils.value = unionCouncilsMap[tehsil] ?? [];
    unionCouncilController.clear();
    validateForm();
  }

  void onUnionCouncilChanged(String unionCouncil) {
    unionCouncilController.text = unionCouncil;
    validateForm();
  }

  void onPageChanged(int index) {
    currentPage.value = index;
    validateForm();
  }

  void validateForm() {
    bool isValid;

    if (currentPage.value == 0) {
      isValid = nameController.text.isNotEmpty &&
          ageController.text.isNotEmpty &&
          genderController.text.isNotEmpty &&
          selectedImage.value.isNotEmpty;
    } else if (currentPage.value == 1) {
      isValid =
          phoneController.text.isNotEmpty &&
          passwordController.text.isNotEmpty &&
          confirmPasswordController.text.isNotEmpty &&
          cnicController.text.isNotEmpty &&
          passwordController.text == confirmPasswordController.text &&
          isPolicyAccepted.value;
    } else {
      isValid = provinceController.text.isNotEmpty &&
          districtController.text.isNotEmpty &&
          tehsilController.text.isNotEmpty &&
          unionCouncilController.text.isNotEmpty &&
          epiCenterController.text.isNotEmpty &&
          educationController.text.isNotEmpty &&
          serviceYearsController.text.isNotEmpty &&
          selectedImage.value.isNotEmpty;
    }

    isNextButtonEnabled.value = isValid;
  }

  Future<void> submitForm() async {
    if (formKey.currentState?.validate() ?? false) {
      formKey.currentState?.save();

      int age;
      try {
        age = int.parse(ageController.text.trim());
      } catch (e) {
        Get.snackbar("Error", "Please enter a valid age",
            snackPosition: SnackPosition.TOP);
        return;
      }

      User newUser = User(
        name: nameController.text,
        age: age,
        gender: genderController.text,
        imagePath: selectedImage.value,
        phone: phoneController.text,
        cnic: cnicController.text,
        password: passwordController.text,
        province: provinceController.text,
        district: districtController.text,
        tehsil: tehsilController.text,
        unionCouncil: unionCouncilController.text,
        epiCenter: epiCenterController.text,
        education: educationController.text,
        serviceYears: int.parse(serviceYearsController.text),
      );

      await DatabaseService().userDao.insertUser(newUser);

      Get.snackbar(
        "",
        "",
        snackPosition: SnackPosition.TOP,
        backgroundColor: ColorSys.primary,
        titleText: Text(
          "Success",
          style: TextStyle(
              fontSize: 14,
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontFamily: "Noto"),
        ),
        messageText: Text(
          "User Registered Successfully!",
          style:
              TextStyle(fontSize: 12, color: Colors.white, fontFamily: "Noto"),
        ),
      );

      Get.offNamed(AppRoutes.LOGIN);

      clearForm();
    }
  }

  void clearForm() {
    nameController.clear();
    ageController.clear();
    genderController.clear();
    phoneController.clear();
    cnicController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    provinceController.clear();
    districtController.clear();
    tehsilController.clear();
    unionCouncilController.clear();
    epiCenterController.clear();
    educationController.clear();
    serviceYearsController.clear();
  }

  void nextOrSubmit() {
    if (currentPage.value < 2) {
      pageController.nextPage(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      submitForm();
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    ageController.dispose();
    genderController.dispose();
    phoneController.dispose();
    cnicController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    provinceController.dispose();
    districtController.dispose();
    tehsilController.dispose();
    unionCouncilController.dispose();
    epiCenterController.dispose();
    educationController.dispose();
    serviceYearsController.dispose();
    super.onClose();
  }
}
