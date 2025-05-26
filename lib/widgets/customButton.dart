// ignore_for_file: file_names

import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;
  final double screenHeight;
  final double screenWidth;
  final Color borderColor;
  final Color textColor;
  final Color backgroundColor;

  const CustomButton({
    super.key,
    required this.onPressed,
    required this.text,
    required this.screenHeight,
    required this.screenWidth,
    this.borderColor = Colors.blue, 
    this.textColor = Colors.blue,
    this.backgroundColor = Colors.transparent,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(screenHeight * 0.025),
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: borderColor),
          padding: EdgeInsets.symmetric(
              vertical: screenHeight * 0.015, horizontal: screenWidth * 0.38),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          foregroundColor: textColor,
          backgroundColor: backgroundColor,
        ),
        child: Text(
          text,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}