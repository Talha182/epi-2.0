import 'package:flutter/material.dart';

import '../utils/ColorsSys.dart';

class CustomDialog extends StatelessWidget {
  final String title;
  final String subtitle;
  final String buttonText;
  final VoidCallback? onPressed;
  final bool showButton;
  final bool showImage;

  const CustomDialog({
    super.key,
    required this.title,
    required this.subtitle,
    this.buttonText = '',
    this.onPressed,
    this.showButton = true,
    this.showImage = true,
  });

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    final appTheme = Theme.of(context).textTheme;

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        // Show image only if showImage is true
        if (showImage)
          Positioned(
            top: screenHeight * 0.25, // Slightly adjusted
            child: Opacity(
              opacity: 1,
              child: Image.asset(
                "assets/images/ic-bird.png",
                width: screenWidth * 0.5,
                fit: BoxFit.cover,
              ),
            ),
          ),

        Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Stack(
            children: [
              Padding(
                padding: EdgeInsets.all(screenWidth * 0.05), // Parent padding for spacing
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(height: screenHeight * 0.02), // Space before title

                    // Title
                    Text(
                      title,
                      style: appTheme.bodyLarge?.copyWith(
                          color: ColorSys.primary, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12), // Even spacing

                    // Subtitle
                    Text(
                      subtitle,
                      style:
                          appTheme.bodySmall?.copyWith(color: ColorSys.primary),

                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20), // Even spacing

                    // Show button only if showButton is true
                    if (showButton)
                      SizedBox(
                        width: double.infinity, // Full width button
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ColorSys.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: onPressed,
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              buttonText,
                              style: appTheme.bodySmall
                                  ?.copyWith(color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Icon(Icons.close, color: ColorSys.primary, size: screenWidth * 0.07),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
