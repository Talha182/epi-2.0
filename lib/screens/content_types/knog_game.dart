// ignore_for_file: library_private_types_in_public_api
import 'package:epi/controllers/bookmark_controller.dart';
import 'package:epi/models/knob_game_model.dart';
import 'package:epi/widgets/customAppBar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/content_model.dart';
import '../../utils/ColorsSys.dart';
import '../contents/content_controller.dart';

class PlacementButton extends StatelessWidget {
  final String title;
  final bool isCorrect;
  final bool isClicked;
  final String clickedButtonTitle;
  final bool isSubmitted;
  final VoidCallback onPressed;

  const PlacementButton({
    super.key,
    required this.title,
    required this.isCorrect,
    required this.isClicked,
    required this.clickedButtonTitle,
    required this.isSubmitted,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final appTheme = Theme.of(context).textTheme;

    // Determine button color based on state
    Color currentColor = Colors.white;

    if (isSubmitted && title == clickedButtonTitle) {
      // After submission, show correct/incorrect colors
      currentColor = isCorrect ? Color(0xFFDCF2E6) : Color(0xFFF1CED1);
    } else if (!isSubmitted && isClicked) {
      // Before submission, show selected state with primary light color
      currentColor = ColorSys.primaryLight;
    }

    return GestureDetector(
      onTap: isSubmitted ? null : onPressed, // Disable onTap if already submitted
      child: AnimatedContainer(
        width: double.infinity,
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        decoration: BoxDecoration(
          color: currentColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: ColorSys.primary,
            width: 2,
          ),
        ),
        child: Text(
          title,
          style: appTheme.bodySmall?.copyWith(
            color: ColorSys.primary,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class CustomActionButton extends StatelessWidget {
  final String title;
  final VoidCallback onPressed;
  final bool isEnabled;

  const CustomActionButton({
    super.key,
    required this.title,
    required this.onPressed,
    required this.isEnabled,
  });

  @override
  Widget build(BuildContext context) {
    final appTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: isEnabled ? onPressed : null,
      child: AnimatedContainer(
        width: double.infinity,
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        decoration: BoxDecoration(
          color: isEnabled ? ColorSys.primary : Color(0xFFD9D9D9),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Text(
          title,
          style: appTheme.bodySmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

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
      _showCompletionMessage();
    }
  }

  void _showCompletionMessage() {
    Get.snackbar(
      'Congratulations!',
      'You have completed the knob game!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
    );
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

    // Show appropriate feedback
    if (correctPlacement) {
      showStarsGif.value = true;
      showHotImage.value = false;
      showColdImage.value = false;
    } else {
      showStarsGif.value = false;
      // Only change image if answer is wrong
      showHotImage.value = true;
      showColdImage.value = false;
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
      Get.back();
    }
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

class KnobGameScreen extends StatelessWidget {
  final List<KnobGameImage> imageData;
  final int contentId;
  final String moduleNumber;
  final String title;

  const KnobGameScreen({
    super.key,
    required this.imageData,
    required this.contentId,
    required this.moduleNumber,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final UpdatedKnobGameController controller = Get.put(
      UpdatedKnobGameController(
        imageData: imageData,
        contentId: contentId,
        moduleNumber: moduleNumber,
      ),
    );

    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    final appTheme = Theme.of(context).textTheme;
    final BookmarkController bookmarkController = Get.find();

    return Scaffold(
      appBar: CustomAppBar(
        showBackButton: true,
        title: moduleNumber,
        showProfileImage: true,
        showBookmark: true,
        onBackPressed: controller.saveProgressAndExit,
        onBookmarkPressed: () {
          bookmarkController.saveBookmark(
            contentId: contentId,
            type: 'knobGame',
            title: title,
            moduleNumber: moduleNumber,
            data: ContentData(knobGameImages: imageData),
          );
        },
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: Obx(
                          () => Text(
                        "${controller.currentImageIndex.value + 1} of ${imageData.length}",
                        style: appTheme.bodySmall?.copyWith(color: ColorSys.primary),
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Obx(
                        () => LinearProgressIndicator(
                      value: (controller.currentImageIndex.value + 1) / imageData.length,
                      backgroundColor: ColorSys.primaryLight,
                      color: ColorSys.primary,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                ],
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            Container(
              height: screenHeight * 0.37,
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: screenHeight * 0.03),
              child: Stack(
                children: [
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: screenHeight * 0.185,
                      decoration: BoxDecoration(
                        color: ColorSys.primaryLight,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: controller.moveToPreviousImage,
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: ColorSys.secondaryLight,
                              shape: BoxShape.circle,
                            ),
                            child: Obx(
                                  () => Icon(
                                Icons.chevron_left,
                                size: screenWidth * 0.06,
                                color: controller.currentImageIndex.value > 0
                                    ? ColorSys.primary
                                    : Colors.grey,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Container(
                          width: screenWidth * 0.45,
                          height: screenHeight * 0.29,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: ColorSys.primary, width: 2),
                          ),
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: PageView.builder(
                                  controller: controller.pageController,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: imageData.length,
                                  itemBuilder: (context, index) {
                                    return Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Obx(
                                            () => AnimatedOpacity(
                                          opacity: controller.imageOpacity.value,
                                          duration: const Duration(milliseconds: 300),
                                          child: Image.asset(
                                            controller.showHotImage.value
                                                ? imageData[controller.currentImageIndex.value].hotImageUrl
                                                : controller.showColdImage.value
                                                ? imageData[controller.currentImageIndex.value].coldImageUrl
                                                : imageData[controller.currentImageIndex.value].imageUrl,
                                            fit: BoxFit.contain,
                                            width: screenWidth * 0.6,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              // Show stars GIF above the image when correct
                              Obx(
                                    () => Visibility(
                                  visible: controller.showStarsGif.value,
                                  child: Positioned(
                                    top: 0,
                                    left: 0,
                                    right: 0,
                                    child: Image.asset(
                                      'assets/images/star.gif',
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 15),
                        GestureDetector(
                          onTap: controller.currentImageIndex.value < imageData.length - 1
                              ? controller.moveToNextImage
                              : null,
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: ColorSys.secondaryLight,
                              shape: BoxShape.circle,
                            ),
                            child: Obx(
                                  () => Icon(
                                Icons.chevron_right,
                                size: screenWidth * 0.06,
                                color: controller.currentImageIndex.value < imageData.length - 1
                                    ? ColorSys.primary
                                    : Colors.grey,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.1),
              child: Text(
                "ویکسینز کو آئی ایل آر میں اُس جانب رکھیں جہاں ان کا ذخیرہ کیا جانا ضروری ہے۔ ",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: "UrduType",
                  fontSize: 18,
                  color: ColorSys.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Spacer(),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
              child: Column(
                children: [
                  Obx(
                        () => PlacementButton(
                      title: "Upper Section of ILR",
                      isCorrect: controller.isCorrect.value,
                      isClicked: controller.selectedOption.value == "Upper Section of ILR",
                      clickedButtonTitle: controller.selectedOption.value,
                      isSubmitted: controller.isSubmitted.value,
                      onPressed: () => controller.selectOption("Upper Section of ILR"),
                    ),
                  ),
                  Obx(
                        () => PlacementButton(
                      title: "Lower Section of ILR",
                      isCorrect: controller.isCorrect.value,
                      isClicked: controller.selectedOption.value == "Lower Section of ILR",
                      clickedButtonTitle: controller.selectedOption.value,
                      isSubmitted: controller.isSubmitted.value,
                      onPressed: () => controller.selectOption("Lower Section of ILR"),
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
              child: Obx(
                    () => CustomActionButton(
                  title: controller.getButtonText(),
                  onPressed: controller.handleButtonPress,
                  isEnabled: controller.getButtonEnabled(),
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
          ],
        ),
      ),
    );
  }
}