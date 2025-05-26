import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:animated_text_kit/animated_text_kit.dart';

import '../../utils/ColorsSys.dart';
import '../../routes/app_routes.dart';

class MithuCharacter extends StatefulWidget {
  const MithuCharacter({super.key});

  @override
  _MithuCharacterState createState() => _MithuCharacterState();
}

class _MithuCharacterState extends State<MithuCharacter> {
  final List<String> texts = [
    "Oh hey! I’m Mithu!",
    "I think I’m supposed to guide you…",
    "Oh yeah! Let’s gooo!",
  ];

  int currentTextIndex = 0;

  @override
  Widget build(BuildContext context) {
    final appTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (currentTextIndex >= 0)
              AnimatedTextKit(
                isRepeatingAnimation: false,
                animatedTexts: [
                  TypewriterAnimatedText(
                    texts[0],
                    textStyle: appTheme.titleLarge?.copyWith(
                        color: ColorSys.primary, fontWeight: FontWeight.bold),
                    speed: const Duration(milliseconds: 20),
                  ),
                ],
                onFinished: () => setState(() => currentTextIndex = 1),
              ),
            Image.asset("assets/images/character_mithu.gif",
                height: MediaQuery.of(context).size.height * 0.44),
            if (currentTextIndex >= 1)
              AnimatedTextKit(
                isRepeatingAnimation: false,
                animatedTexts: [
                  TypewriterAnimatedText(
                    texts[1],
                    textStyle: appTheme.bodyLarge?.copyWith(
                        color: ColorSys.primary, fontWeight: FontWeight.bold),
                    speed: const Duration(milliseconds: 20),
                  ),
                ],
                onFinished: () => setState(() => currentTextIndex = 2),
              ),
            if (currentTextIndex >= 2)
              AnimatedTextKit(
                isRepeatingAnimation: false,
                animatedTexts: [
                  TypewriterAnimatedText(
                    texts[2],
                    textStyle: appTheme.bodyLarge?.copyWith(
                        color: ColorSys.primary, fontWeight: FontWeight.bold),
                    speed: const Duration(milliseconds: 20),
                  ),
                ],
                onFinished: () {
                  Future.delayed(const Duration(seconds: 1), () {
                    Get.offNamed(AppRoutes.REGISTER);
                  });
                },
              ),
          ],
        ),
      ),
    );
  }
}

