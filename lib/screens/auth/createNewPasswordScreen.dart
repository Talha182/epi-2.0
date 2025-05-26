// ignore_for_file: file_names

import 'package:epi/utils/ColorsSys.dart';
import 'package:epi/widgets/custom_label_textfield.dart';
import 'package:epi/widgets/myCustomButton.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart'; // Import animations

import '../../widgets/back_button.dart';

class CreateNewPasswordScreen extends StatelessWidget {
  const CreateNewPasswordScreen({super.key});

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
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
                      "Create New Password",
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: ColorSys.primary,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 6,),
                    Text(
                      "Your new password must be different from your previously used passwords",
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: ColorSys.colorBlue1000,
                          ),
                    ),
                    SizedBox(height: screenHeight * 0.05),

                    // New Password Field
                    CustomTextField(
                      hintText: 'Enter your password',
                      label: 'New Password',
                      isPassword: true,
                      useBlueBorder: true,
                    ),
                    SizedBox(height: screenHeight * 0.015), // Adjusted spacing

                    // Confirm Password Field
                    CustomTextField(
                      hintText: 'Confirm your password',
                      label: 'Confirm Password',
                      isPassword: true,
                      useBlueBorder: true,
                    ),
                    SizedBox(height: screenHeight * 0.018),

                    // Create Password Button
                    MyCustomButton(
                      title: 'Create Password',
                      onPressed: () {
                        Get.offNamed('/LandingPage', arguments: 'Landing Page');
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
