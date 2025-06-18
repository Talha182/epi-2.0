// ignore_for_file: file_names

import 'package:flutter/material.dart';

import '../utils/ColorsSys.dart';

class MyCustomButton extends StatelessWidget {
  final String title;
  final VoidCallback onPressed;
  final bool isOutlined;
  final Color? backgroundColor; // Optional background color
  final Color? textColor; // Optional text color
  final Color? borderColor; // Optional border color
  final double? borderWidth; // Optional border width
  final double? fontSize; // Optional font size
  final EdgeInsets? padding; // Optional padding
  final double? borderRadius; // Optional border radius

  const MyCustomButton({
    super.key,
    required this.title,
    required this.onPressed,
    this.isOutlined = false,
    this.backgroundColor,
    this.textColor,
    this.borderColor,
    this.borderWidth,
    this.fontSize,
    this.padding,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return Center(
      child: SizedBox(
        width: screenWidth,
        child: isOutlined
            ? OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: borderColor ?? ColorSys.primary,
                    width: borderWidth ?? 2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(borderRadius ?? 12),
                  ),
                  padding: padding ??
                      EdgeInsets.symmetric(vertical: screenHeight * 0.018),
                ),
                onPressed: onPressed,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: textColor ?? ColorSys.primary,
                        fontSize: fontSize,
                      ),
                ),
              )
            : ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: backgroundColor ?? ColorSys.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(borderRadius ?? 12),
                  ),
                  padding: padding ??
                      EdgeInsets.symmetric(vertical: screenHeight * 0.018),
                ),
                onPressed: onPressed,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: textColor ?? Colors.white,
                        fontSize: fontSize,
                      ),
                ),
              ),
      ),
    );
  }
}
