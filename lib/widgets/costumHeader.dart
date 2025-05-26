// ignore_for_file: file_names

import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';

import '../utils/ColorsSys.dart';

class CustomHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final String description;
  final String iconPath;
  final VoidCallback? onIconTap;
  final bool showDescription;
  final VoidCallback? onHideDescription;

  const CustomHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.iconPath,
    this.onIconTap,
    this.showDescription = false,
    this.onHideDescription,
  });

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;

    if (showDescription) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(Duration(seconds: 5), () {
          if (onHideDescription != null) {
            onHideDescription!(); // Notify parent to hide text
          }
        });
      });
    }

    return Stack(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.headlineSmall ?.copyWith(color: ColorSys.colorBlue1000, fontWeight: FontWeight.bold)

                  ),
                  SizedBox(height: screenHeight * 0.005),
                  Text(
                    subtitle,
                      style: Theme.of(context).textTheme.bodySmall ?.copyWith(color: ColorSys.textGrey)

                  ),
                ],
              ),
            ),
             GestureDetector(
              onTap: onIconTap,
              child: Image.asset(
                iconPath,
                fit: BoxFit.contain,
                width: 100,
                height: 100,
              ),
            ),
          ],
        ),

        // Animated Dialogue Box
        if (showDescription)
          Positioned(
            left: 140, // Adjusted position to be next to the icon
            top: 10,
            child: AnimatedContainer(
              duration: Duration(milliseconds: 500),
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 5,
                    spreadRadius: 1,
                  ),
                ],
              ),
              constraints: BoxConstraints(maxWidth: 270),
              child: AnimatedTextKit(
                animatedTexts: [
                  TypewriterAnimatedText(
                    description,
                    textStyle: TextStyle(fontSize: 12),
                    speed: Duration(milliseconds: 50),
                  ),
                ],
                totalRepeatCount: 1,
              ),
            ),
          ),
      ],
    );
  }
}
