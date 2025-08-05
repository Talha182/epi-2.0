import 'package:epi/screens/contents/content_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../models/knob_game_model.dart';
import '../../utils/ColorsSys.dart';
import '../screens/content_types/knog_game.dart';



class UpdatedKnobGameController extends GetxController {
  final List<KnobGameImage> imageData;
  final int contentId;
  final String moduleNumber;
  final ContentController _contentController = Get.find<ContentController>();

  var currentImageIndex = 0.obs;
  var selectedOption = "".obs; // Track selected option
  var isSubmitted = false.obs; // Track if answer is submitted
  var isCorrect = false.obs;
  var showHotImage = false.obs;
  var showColdImage = false.obs;
  var showStarsGif = false.obs;
  var imageOpacity = 1.0.obs;
  var correctAnswers = 0.obs; // Track correct answers for XP calculation

  late PageController pageController;
  bool _hasShownCompletionMessage = false;

  UpdatedKnobGameController({
    required this.imageData,
    required this.contentId,
    required this.moduleNumber,
  });

  @override
  void onInit() {
    super.onInit();
    pageController = PageController();
  }

  @override
  void onClose() {
    _updateProgress();
    pageController.dispose();
    super.onClose();
  }

  void _updateProgress() {
    double progressPercentage = ((currentImageIndex.value + 1) / imageData.length) * 100;
    _contentController.updateContentProgress(contentId, progressPercentage);

    if (progressPercentage >= 100.0 && !_hasShownCompletionMessage) {
      _hasShownCompletionMessage = true;
    }
  }



  // Select an option (Upper or Lower section)
  void selectOption(String buttonTitle) {
    if (!isSubmitted.value) {
      selectedOption.value = buttonTitle;
    }
  }

  // Submit the selected answer
  void submitAnswer() {
    if (selectedOption.value.isEmpty) return;

    final currentImage = imageData[currentImageIndex.value];
    bool isLowerSection = selectedOption.value == "Lower Section of ILR";

    // Logic to determine if placement is correct based on vaccine type
    bool correctPlacement = false;
    if (currentImage.vaccineName.toLowerCase().contains('heat sensitive') ||
        currentImage.isHeatSensitive) {
      correctPlacement = isLowerSection;
    } else {
      correctPlacement = !isLowerSection;
    }

    isCorrect.value = correctPlacement;
    isSubmitted.value = true;

    // Increment correct answers count if answer is correct
    if (correctPlacement) {
      correctAnswers.value++;
    }

    // Show appropriate feedback
    if (correctPlacement) {
      showStarsGif.value = true;
      showHotImage.value = false;
      showColdImage.value = false;
    } else {
      showStarsGif.value = false;
      // Show appropriate image based on vaccine type and wrong placement
      if (currentImage.vaccineName.toLowerCase().contains('heat sensitive') ||
          currentImage.isHeatSensitive) {
        // Heat-sensitive vaccine placed in upper section (wrong) - show hot image
        showHotImage.value = true;
        showColdImage.value = false;
      } else {
        // Non heat-sensitive vaccine placed in lower section (wrong) - show cold image
        showHotImage.value = false;
        showColdImage.value = true;
      }
    }

    _updateProgress();
  }

  void moveToNextImage() {
    if (currentImageIndex.value < imageData.length - 1) {
      currentImageIndex.value++;
      _resetCurrentQuestion();

      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );

      _updateProgress();
    } else {
      _updateProgress();
      _navigateToResultScreen();
    }
  }

  void _navigateToResultScreen() {



    Get.off(() => ResultScreen(
      xpEarned: (correctAnswers * 100).toInt(),
      contentId: contentId,
    ));
  }

  void moveToPreviousImage() {
    if (currentImageIndex.value > 0) {
      currentImageIndex.value--;
      _resetCurrentQuestion();

      pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _resetCurrentQuestion() {
    selectedOption.value = "";
    isSubmitted.value = false;
    isCorrect.value = false;
    showHotImage.value = false;
    showColdImage.value = false;
    showStarsGif.value = false;
    imageOpacity.value = 1.0;
  }

  void saveProgressAndExit() {
    _updateProgress();
    Get.back();
  }

  // Get the button text based on current state
  String getButtonText() {
    if (!isSubmitted.value) {
      return "Submit";
    } else if (currentImageIndex.value < imageData.length - 1) {
      return "Next";
    } else {
      return "Complete";
    }
  }

  // Get button enabled state
  bool getButtonEnabled() {
    if (!isSubmitted.value) {
      return selectedOption.value.isNotEmpty;
    } else {
      return true; // Always enabled for Next/Complete
    }
  }

  // Handle button press
  void handleButtonPress() {
    if (!isSubmitted.value) {
      submitAnswer();
    } else {
      moveToNextImage();
    }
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
