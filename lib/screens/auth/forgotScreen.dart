// ignore_for_file: file_names

import 'package:epi/routes/app_routes.dart';
import 'package:epi/utils/ColorsSys.dart';
import 'package:epi/widgets/custom_label_textfield.dart';
import 'package:epi/widgets/myCustomButton.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../widgets/back_button.dart';

class ForgotScreen extends StatelessWidget {
  const ForgotScreen({super.key});

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: CustomBackButton(),
      ),
      backgroundColor: ColorSys.colorBackground,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: screenHeight * 0.05,
            horizontal: screenWidth * 0.05,
          ),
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
                  Text(
                    "Forgot Password",
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: ColorSys.primary,
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Text(
                    "Enter the email associated with your account to receive a verification code",
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: ColorSys.colorBlue1000,
                        ),
                  ),
                  SizedBox(height: screenHeight * 0.05),
                  CustomTextField(
                    useBlueBorder: true,
                    hintText: "Enter your email or phone number",
                  ),
                  SizedBox(height: screenHeight * 0.025),
                  MyCustomButton(
                    title: "Send Code",
                    onPressed: () {
                      Get.toNamed(AppRoutes.VERIFYEMAIL,
                          arguments: 'Verify Email Page');
                    },
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
