// ignore_for_file: library_private_types_in_public_api

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class WelcomeCharacter extends StatefulWidget {
  const WelcomeCharacter({super.key});

  @override
  _WelcomeCharacterState createState() => _WelcomeCharacterState();
}

class _WelcomeCharacterState extends State<WelcomeCharacter> {
  bool isButtonEnabled = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(seconds: 3), () {
      setState(() {
        isButtonEnabled = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Spacer(), // Pushes content towards the bottom

            // Character image with speech bubbles
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Image.asset(
                    "assets/images/welcome_character.png", // Single image containing both characters
                  ),
                  Positioned(
                    top: 0,
                    left: 10,
                    child: Container(
                      constraints: BoxConstraints(maxWidth: 150),
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.black),
                      ),
                      child: Text(
                        "السلام علیکم! میرا نام احمد ہے۔ \nمیں آپ کی مدد کے لئے حاضر ہوں۔",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: 10,
                    child: Container(
                      constraints: BoxConstraints(maxWidth: 150),
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.black),
                      ),
                      child: Text(
                        "السلام علیکم! میں اسد ہوں۔ \nآپ کے سوالات کے جوابات دینے میں خوشی ہوگی۔",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 20), // Space between image and button

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
              child: ElevatedButton(
                onPressed: isButtonEnabled
                    ? () {
                  Get.toNamed("/nextScreen"); // Change route as needed
                }
                    : null, // Disable button initially
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  disabledBackgroundColor: Colors.purple.shade300,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 12),
                ),
                child: Center(
                  child: Text(
                    "Next",
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
