// ignore_for_file: file_names, library_private_types_in_public_api

import 'package:epi/controllers/loginController.dart';
import 'package:epi/routes/app_routes.dart';
import 'package:epi/widgets/back_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:epi/widgets/myCustomButton.dart';
import 'package:epi/widgets/custom_label_textfield.dart';
import 'package:epi/utils/ColorsSys.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart'; // Import the package

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final LoginController loginController = Get.put(LoginController());

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: ColorSys.colorBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: CustomBackButton(),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: screenHeight * 0.08,
              horizontal: screenWidth * 0.05,
            ),
            child: Center(
              child: AnimationLimiter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: AnimationConfiguration.toStaggeredList(
                    duration: const Duration(milliseconds: 375),
                    childAnimationBuilder: (widget) => SlideAnimation(
                      verticalOffset: 50.0,
                      child: FadeInAnimation(
                        child: widget,
                      ),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text(
                          "Welcome Back",
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                color: ColorSys.primary,
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.04),
                      CustomTextField(
                        label: 'Phone Number',
                        hintText: 'Enter your phone number',
                        useBlueBorder: true,
                        controller: loginController.phoneNumberController,
                        textInputType: TextInputType.number,
                      ),
                      CustomTextField(
                        label: 'Password',
                        hintText: 'Enter your password',
                        isPassword: true,
                        useBlueBorder: true,
                        addBottomSpace: false,
                        controller: loginController.passwordController,
                      ),
                      SizedBox(height: screenHeight * 0.02),
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () {
                            Get.toNamed(AppRoutes.FORGOTPASSWORD);
                          },
                          child: Text(
                            "Forgot Password?",
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: ColorSys.colorBlue1000,
                                      fontWeight: FontWeight.w600,
                                    ),
                          ),
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.02),
                      Obx(() => MyCustomButton(
                            title: loginController.isLoading.value
                                ? "Loading..."
                                : "Login",
                            onPressed: () {
                              loginController.loginUser();
                            },
                          )),
                      SizedBox(height: screenHeight * 0.02),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Don't have an account?",
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: ColorSys.colorBlue1000,
                                      fontWeight: FontWeight.w500,
                                    ),
                          ),
                          SizedBox(width: screenHeight * 0.004),
                          GestureDetector(
                            onTap: () {
                              Get.toNamed(AppRoutes.REGISTER);
                            },
                            child: Text(
                              "Create an Account",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: ColorSys.colorBlue1000,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
