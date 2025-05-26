// ignore_for_file: file_names

import 'dart:async';

import 'package:epi/utils/ColorsSys.dart';
import 'package:epi/widgets/myCustomButton.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart'; // Import animation package

import '../../routes/app_routes.dart';
import '../../widgets/back_button.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({
    super.key,
    this.phoneNumber,
  });

  final String? phoneNumber;

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  TextEditingController textEditingController = TextEditingController();
  StreamController<ErrorAnimationType>? errorController;

  bool hasError = false;
  String currentText = "";
  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    errorController = StreamController<ErrorAnimationType>();
    super.initState();
  }

  @override
  void dispose() {
    errorController!.close();
    super.dispose();
  }

  // snackBar Widget
  snackBar(String? message) {
    return ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message!),
        duration: const Duration(seconds: 2),
      ),
    );
  }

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
      body: Padding(
        padding: EdgeInsets.symmetric(
          vertical: screenHeight * 0.05,
          horizontal: screenWidth * 0.05,
        ),
        child: SingleChildScrollView(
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
                    "Verify Email",
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: ColorSys.primary,
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Text(
                    "Enter the 4-digit code sent to your email",
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: ColorSys.colorBlue1000,
                        ),
                  ),
                  SizedBox(height: screenHeight * 0.08),
                  Form(
                    key: formKey,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: screenHeight * 0.025,
                        horizontal: screenWidth * 0.22,
                      ),
                      child: PinCodeTextField(
                        appContext: context,
                        pastedTextStyle: TextStyle(
                          color: ColorSys.gray,
                          fontWeight: FontWeight.bold,
                        ),
                        length: 4,
                        obscureText: false,
                        animationType: AnimationType.fade,
                        validator: (v) =>
                            v!.length < 4 ? "Enter complete code" : null,
                        pinTheme: PinTheme(
                          shape: PinCodeFieldShape.box,
                          borderRadius: BorderRadius.circular(5),
                          fieldHeight: screenHeight * 0.062,
                          fieldWidth: screenWidth * 0.10,
                          activeFillColor: Color(0xFFD9D8E6),
                          inactiveColor: Color(0xFFD9D8E6),
                          inactiveFillColor: Color(0xFFD9D8E6),
                          selectedColor: Color(0xFFD9D8E6),
                          selectedFillColor: Color(0xFFD9D8E6),
                        ),
                        cursorColor: Colors.black,
                        animationDuration: const Duration(milliseconds: 300),
                        enableActiveFill: true,
                        errorAnimationController: errorController,
                        controller: textEditingController,
                        keyboardType: TextInputType.number,
                        onChanged: (value) {
                          setState(() => currentText = value);
                        },
                        beforeTextPaste: (text) => true,
                      ),
                    ),
                  ),
                  Center(
                    child: TextButton(
                      onPressed: () => snackBar("OTP resent!"),
                      child: Text(
                        "Resend Code",
                        style: TextStyle(
                          color: ColorSys.colorBlue1000,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  MyCustomButton(
                    title: "Verify Email",
                    onPressed: () => Get.toNamed(AppRoutes.NEWPASSWORD),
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
