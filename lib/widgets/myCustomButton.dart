// ignore_for_file: file_names

import 'package:flutter/material.dart';

import '../utils/ColorsSys.dart';

class MyCustomButton extends StatelessWidget {
  final String title;
  final VoidCallback onPressed;
  final bool isOutlined;

  const MyCustomButton({
    super.key,
    required this.title,
    required this.onPressed,
    this.isOutlined = false,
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
                  side: BorderSide(color: ColorSys.primary, width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: EdgeInsets.symmetric(vertical: screenHeight * 0.018),
                ),
                onPressed: onPressed,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: ColorSys.primary,
                      ),
                ),
              )
            : ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorSys.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: EdgeInsets.symmetric(vertical: screenHeight * 0.018),
                ),
                onPressed: onPressed,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white),
                ),
              ),
      ),
    );
  }
}
