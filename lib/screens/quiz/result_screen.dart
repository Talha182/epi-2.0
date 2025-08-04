import 'package:epi/widgets/customAppBar.dart';
import 'package:epi/widgets/myCustomButton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../utils/ColorsSys.dart';

class ResultScreen extends StatelessWidget {
  final int score;
  final int totalQuestions;

  const ResultScreen(
      {super.key, required this.score, required this.totalQuestions});

  /// Get the header title based on the score percentage
  String get resultTitle {
    double percentage = (score / totalQuestions) * 100;
    switch (percentage.round()) {
      case 100:
        return "Impressive!";
      case 90:
      case 80:
        return "Brilliant!";
      case 70:
      case 60:
        return "Not Bad!";
      case 50:
      case 40:
        return "Keep Trying!";
      default:
        return "Oof!";
    }
  }

  /// Get the motivational text based on the score percentage
  String get resultMessage {
    double percentage = (score / totalQuestions) * 100;
    switch (percentage.round()) {
      case 100:
        return "You're soaring higher than me!\nKeep it flying!";
      case 90:
      case 80:
        return "Just a feather away from perfection!";
      case 70:
      case 60:
        return "Flap those wings a little more, and you'll be flying high!";
      case 50:
      case 40:
        return "You're halfway there!\nLet's get those wings stronger!";
      default:
        return "Even I can't fly with clipped wings...\nLet's try again!";
    }
  }

  /// Get the correct image based on the score percentage
  String get resultImage {
    double percentage = (score / totalQuestions) * 100;
    switch (percentage.round()) {
      case 100:
        return "assets/images/perfect_score.png";
      case 90:
      case 80:
        return "assets/images/good_score.png";
      case 70:
      case 60:
        return "assets/images/average.png";
      case 50:
        return "assets/images/ok.png";
      case 40:
        return "assets/images/bad_score.png";
      default:
        return "assets/images/bad_score.png";
    }
  }

  String get xpEarned {
    return "${score * 200} XPs Earned";
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final appTheme = Theme.of(context).textTheme;
    final mainContainerHeight = screenHeight * 0.45;
    final imagePlacement =  - mainContainerHeight * 0.20;
    return Scaffold(
      appBar: CustomAppBar(
        title: "Assessment Result",
        showBackButton: true,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.05),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: double.infinity, // Full Width
                  height: mainContainerHeight,
                  decoration: BoxDecoration(
                    color: Colors.indigo.shade50,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                          height: screenHeight *
                              0.05),
                      Text(
                        resultTitle,
                        textAlign: TextAlign.center,
                          style: appTheme.titleLarge
                              ?.copyWith(
                          color: ColorSys.primary
                        )
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "$score/$totalQuestions",
                          style: appTheme.headlineSmall?.copyWith(
                              color: ColorSys.primary,
                              fontWeight: FontWeight.bold
                          )
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: screenWidth * 0.08),
                        child: Text(
                          resultMessage,
                          textAlign: TextAlign.center,
                            style: appTheme.bodySmall?.copyWith(
                                color: ColorSys.primary
                            )
                        ),
                      ),
                      const SizedBox(height: 22),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: screenWidth * 0.03,
                            vertical: screenHeight * 0.004),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SvgPicture.asset(
                              "assets/images/xp.svg",
                              width: 20,
                              height: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              xpEarned,
                             style: appTheme.labelSmall?.copyWith(
                               color: ColorSys.primary,
                               fontWeight: FontWeight.bold
                             ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: imagePlacement,
                  child: Image.asset(
                    resultImage,
                    width: screenWidth * 0.50,
                    fit: BoxFit.contain,
                  ),
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.04),
            MyCustomButton(title: "Return to home", onPressed: () => Get.back())
          ],
        ),
      ),
    );
  }
}
