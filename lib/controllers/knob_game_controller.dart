import 'package:audioplayers/audioplayers.dart';
import 'package:epi/controllers/bookmark_controller.dart';
import 'package:epi/screens/contents/content_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../models/knob_game_model.dart';
import '../../utils/ColorsSys.dart';
import '../screens/content_types/knog_game.dart';

class KnobGameController extends GetxController {
  final List<KnobGameImage> imageData;
  final int contentId;
  final String moduleNumber;

  late PageController pageController;
  RxInt currentImageIndex = 0.obs;
  final ContentController contentController = Get.find<ContentController>();
  final box = GetStorage();
  RxBool showHotImage = false.obs;
  RxBool showColdImage = false.obs;
  RxDouble imageOpacity = 1.0.obs;
  RxBool isCorrect = false.obs;
  RxBool currentQuestionAttempted = false.obs;
  RxString clickedButton = ''.obs; // New flag to track which button was clicked

  final AudioPlayer audioPlayer = AudioPlayer();

  KnobGameController({
    required this.imageData,
    required this.contentId,
    required this.moduleNumber,
  });

  @override
  void onInit() {
    super.onInit();
    pageController = PageController(viewportFraction: 1.0);
  }

  void checkPlacement(bool placedInLowerHalf, String buttonTitle) async {
    final currentVaccine = imageData[currentImageIndex.value];
    final isHeatSensitive = currentVaccine.isHeatSensitive;
    final isCorrectPlacement =
        (isHeatSensitive && placedInLowerHalf) ||
            (!isHeatSensitive && !placedInLowerHalf);

    isCorrect.value = isCorrectPlacement;
    currentQuestionAttempted.value = true;
    clickedButton.value = buttonTitle; // Set the clicked button title

    if (!isCorrectPlacement) {
      imageOpacity.value = 0.0;
      await Future.delayed(const Duration(milliseconds: 300));

      if (isHeatSensitive && !placedInLowerHalf) {
        showHotImage.value = true;
        showColdImage.value = false;
      } else if (!isHeatSensitive && placedInLowerHalf) {
        showColdImage.value = true;
        showHotImage.value = false;
      }

      await audioPlayer.play(AssetSource('sounds/incorrect.mp3'));
      imageOpacity.value = 1.0;
    } else {
      await audioPlayer.play(AssetSource('sounds/correct.mp3'));
    }
  }

  Future<void> saveProgress() async {
    int? userId = box.read('userId');
    if (userId == null) return;

    double newProgress =
        ((currentImageIndex.value + 1) / imageData.length) * 100;
    double existingProgress = contentController.getContentProgress(contentId);

    if (newProgress > existingProgress) {
      await contentController.updateContentProgress(contentId, newProgress);
    }
  }

  Future<void> saveProgressAndExit() async {
    await saveProgress();
    Get.back();
  }

  void moveToNextImage() {
    if (currentImageIndex.value < imageData.length - 1) {
      currentImageIndex.value++;
      showHotImage.value = false;
      showColdImage.value = false;
      isCorrect.value = false;
      imageOpacity.value = 1.0;
      currentQuestionAttempted.value = false;
      clickedButton.value = ''; // Reset the clicked button
      pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    } else {
      int xpEarned = 500;
      saveProgressAndExit();
      Get.off(() => ResultScreen(
        xpEarned: xpEarned,
        contentId: contentId,
      ));
    }
  }

  void moveToPreviousImage() {
    if (currentImageIndex.value > 0) {
      currentImageIndex.value--;
      showHotImage.value = false;
      showColdImage.value = false;
      isCorrect.value = false;
      imageOpacity.value = 1.0;
      currentQuestionAttempted.value = false;
      clickedButton.value = ''; // Reset the clicked button
      pageController.previousPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void onClose() {
    pageController.dispose();
    audioPlayer.dispose();
    super.onClose();
  }
}

class ResultScreen extends StatelessWidget {
  final int xpEarned;
  final int contentId;

  const ResultScreen({
    super.key,
    required this.xpEarned,
    required this.contentId,
  });

  String get resultTitle => xpEarned >= 500 ? "Game Completed" : "Game Over";

  String get resultMessage => xpEarned >= 500
      ? "Congratulations! Your skill, determination, and strategy led to victory. Well played!"
      : "Not quite there yet! But every mistake is a step toward mastery. Review, retry, and you’ll get it next time!";

  String get resultImage => xpEarned >= 500
      ? "assets/images/perfect_score.png"
      : "assets/images/bad_score.png";

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final appTheme = Theme.of(context).textTheme;
    final ResultScreenController controller = Get.put(
      ResultScreenController(contentId: contentId),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Spacer(),
            Text(
              resultTitle,
              textAlign: TextAlign.center,
              style: appTheme.titleLarge?.copyWith(
                color: ColorSys.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: screenHeight * 0.03),
            Image.asset(
              resultImage,
              width: screenWidth * 0.5,
              fit: BoxFit.contain,
            ),
            SizedBox(height: screenHeight * 0.03),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
              child: Text(
                resultMessage,
                textAlign: TextAlign.center,
                style: appTheme.bodySmall?.copyWith(
                  color: ColorSys.primary,
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.03),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.03,
                vertical: screenHeight * 0.004,
              ),
              decoration: BoxDecoration(
                color: ColorSys.primaryLight,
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
                    "$xpEarned XP",
                    style: appTheme.bodySmall?.copyWith(
                      color: ColorSys.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: screenHeight * 0.01),
            Text(
              "Total Points: 1000XP",
              style: appTheme.bodyMedium?.copyWith(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            Spacer(),
            CustomActionButton(
              title: "Return to home",
              onPressed: () async {
                await controller.saveProgressAndExit();
                Get.back();
              },
              isEnabled: true,
            ),
            SizedBox(height: screenHeight * 0.03),
          ],
        ),
      ),
    );
  }
}

class ResultScreenController extends GetxController {
  final int contentId;
  final ContentController contentController = Get.find<ContentController>();
  final GetStorage box = GetStorage();

  ResultScreenController({required this.contentId});

  Future<void> saveProgressAndExit() async {
    int? userId = box.read('userId');
    if (userId == null) return;

    double existingProgress = contentController.getContentProgress(contentId);

    if (existingProgress < 100) {
      await contentController.updateContentProgress(contentId, 100);
    }
  }
}