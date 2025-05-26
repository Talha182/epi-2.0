import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../utils/ColorsSys.dart';

class CustomBackButton extends StatelessWidget {
  const CustomBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(
        Icons.arrow_back_ios_new_rounded,
        color: ColorSys.primary,
      ),
      onPressed: () => Get.back(),

    );
  }
}
