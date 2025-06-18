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

  KnobGameController({
    required this.imageData,
    required this.contentId,
    required this.moduleNumber,
  });

  var currentImageIndex = 0.obs;
  var isCorrect = false.obs;
  var currentQuestionAttempted = false.obs;
  var clickedButton = ''.obs;
  var imageOpacity = 1.0.obs;
  var showHotImage = false.obs;
  var showColdImage = false.obs;
  var xpEarned = 0.obs; // Track XP earned
  final PageController pageController = PageController();

  @override
  void onInit() {
    super.onInit();
    // Initialize any additional setup if needed
  }

  void checkPlacement(bool isLowerSection, String buttonTitle) {
    currentQuestionAttempted.value = true;
    clickedButton.value = buttonTitle;

    // Check if the answer is correct based on isHeatSensitive
    bool isAnswerCorrect =
        imageData[currentImageIndex.value].isHeatSensitive == isLowerSection;
    isCorrect.value = isAnswerCorrect;

    // Award XP (e.g., 100 XP for correct, 0 for incorrect)
    if (isAnswerCorrect) {
      xpEarned.value += 100; // Adjust XP value as needed
    }

    // Show hot/cold image based on correctness
    if (isAnswerCorrect) {
      showHotImage.value = true;
      showColdImage.value = false;
    } else {
      showHotImage.value = false;
      showColdImage.value = true;
    }

    // Animate image change
    imageOpacity.value = 0;
    Future.delayed(const Duration(milliseconds: 300), () {
      imageOpacity.value = 1;
    });
  }

  void moveToNextImage() {
    if (currentImageIndex.value < imageData.length - 1) {
      // Move to the next image
      currentImageIndex.value++;
      pageController.jumpToPage(currentImageIndex.value);
      resetQuestionState();
    } else {
      // Game is complete, navigate to ResultScreen
      Get.off(() => ResultScreen(
            xpEarned: xpEarned.value,
            contentId: contentId,
          ));
    }
  }

  void moveToPreviousImage() {
    if (currentImageIndex.value > 0) {
      currentImageIndex.value--;
      pageController.jumpToPage(currentImageIndex.value);
      resetQuestionState();
    }
  }

  void resetQuestionState() {
    currentQuestionAttempted.value = false;
    isCorrect.value = false;
    clickedButton.value = '';
    showHotImage.value = false;
    showColdImage.value = false;
    imageOpacity.value = 1.0;
  }

  void saveProgressAndExit() {
    // Save progress logic (e.g., update content progress)
    Get.back();
  }

  @override
  void onClose() {
    pageController.dispose();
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
