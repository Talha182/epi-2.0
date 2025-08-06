import 'package:epi/widgets/custom_showcase.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:showcaseview/showcaseview.dart';
import '../../../utils/ColorsSys.dart';
import 'package:epi/widgets/customAppBar.dart';
import 'package:flip_card/flip_card.dart';
import 'flashcard_controller.dart';

class FlashcardsScreen extends StatelessWidget {
  final String title;
  final String moduleNumber;
  final List<String> images;
  final int contentId;

  const FlashcardsScreen({
    super.key,
    required this.title,
    required this.moduleNumber,
    required this.images,
    required this.contentId,
  });

  @override
  Widget build(BuildContext context) {
    int totalCards = images.length ~/ 2;
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    final appTheme = Theme.of(context).textTheme;
    final box = GetStorage();

    // Global keys for the showcases
    final GlobalKey bookmarkKey = GlobalKey();
    final GlobalKey flashcardShowcaseKey = GlobalKey();

    // Initialize the controller with required parameters
    final FlashcardsController controller = Get.put(
      FlashcardsController(contentId: contentId, totalCards: totalCards),
    );

    // Check if this is the first visit to flashcards
    bool isFirstVisitFlashcards = box.read('isFirstVisitFlashcards') ?? true;
    if (isFirstVisitFlashcards) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(seconds: 1), () {
          ShowCaseWidget.of(context).startShowCase([bookmarkKey, flashcardShowcaseKey]);
        });
      });
      box.write('isFirstVisitFlashcards', false);
    }

    return Scaffold(
      appBar: CustomAppBar(
        showBackButton: true,
        showProfileImage: true,
        title: moduleNumber,
        onBackPressed: () {
          controller.saveProgressAndExit;
          Get.back();
        },
        showcaseKeys: [
          bookmarkKey,
          flashcardShowcaseKey,
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: screenHeight * 0.02),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: appTheme.bodyLarge?.copyWith(
                      color: ColorSys.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  CustomShowcase(
                    description:
                    "Got a tricky one? Bookmark it! In future you'll thank yourself.",
                    showcaseKey: bookmarkKey,
                    isRound: true,
                    imageIndex: 4,
                    isFinished: false, // First showcase - show "Next"
                    overlayPadding: const EdgeInsets.all(8),
                    child: GestureDetector(
                      onTap: () => controller.toggleBookmark(
                          images, title), // ✅ This works

                      child: Obx(
                            () => SvgPicture.asset(
                          controller.isBookmarked.value
                              ? 'assets/images/bookmark-filled.svg'
                              : 'assets/images/bookmark.svg',
                          width: 20, // Adjust size as needed
                          height: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
              child: Align(
                alignment: Alignment.centerRight,
                child: Obx(
                      () => Text(
                    '${controller.currentIndex.value + 1} / $totalCards',
                    style:
                    appTheme.bodySmall?.copyWith(color: ColorSys.primary),
                  ),
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.01),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
              child: Obx(
                    () => LinearProgressIndicator(
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(10),
                  backgroundColor: ColorSys.primaryLight,
                  color: ColorSys.primary,
                  value: (controller.currentIndex.value + 1) / totalCards,
                ),
              ),
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Obx(() => IconButton(
                    icon: Icon(
                      Icons.chevron_left,
                      size: screenWidth * 0.06,
                      color: controller.currentIndex.value > 0
                          ? ColorSys.primary
                          : Colors.grey,
                    ),
                    onPressed: controller.currentIndex.value > 0
                        ? controller.previousCard
                        : null,
                  )),
                  Expanded(
                    child: CustomShowcase(
                      description:
                      "Flashcards! Tap! Swipe or just poke anywhere...I'm sure something will happen.",
                      showcaseKey: flashcardShowcaseKey,
                      isRound: false,
                      imageIndex: 3,
                      isFinished: true, // Last showcase - show "Finish"
                      overlayPadding: EdgeInsets.all(8),
                      child: SizedBox(
                        height: screenHeight * 0.6,
                        child: PageView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          controller: controller.pageController,
                          onPageChanged: (index) {
                            controller.currentIndex.value = index;
                            controller.isFlipped.value = false;
                          },
                          itemCount: totalCards,
                          itemBuilder: (context, index) {
                            // Create a new GlobalKey for each FlipCard instance
                            GlobalKey<FlipCardState> flipKey =
                            GlobalKey<FlipCardState>();
                            return FlipCard(
                              key: flipKey,
                              onFlip: controller.onCardFlipped,
                              front: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Image.asset(
                                  images[index * 2],
                                  fit: BoxFit.contain,
                                  width: screenWidth,
                                ),
                              ),
                              back: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: (index * 2 + 1 < images.length)
                                    ? Image.asset(
                                  images[index * 2 + 1],
                                  fit: BoxFit.contain,
                                  width: screenWidth,
                                )
                                    : const Center(
                                    child: Text('No Back Image')),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  Obx(() => IconButton(
                    icon: Icon(
                      Icons.chevron_right,
                      size: screenWidth * 0.06,
                      color: (controller.isFlipped.value &&
                          controller.currentIndex.value <
                              controller.totalCards - 1)
                          ? ColorSys.primary
                          : Colors.grey,
                    ),
                    onPressed: (controller.isFlipped.value &&
                        controller.currentIndex.value <
                            controller.totalCards - 1)
                        ? controller.nextCard
                        : null,
                  )),
                ],
              ),
            ),
            SizedBox(height: screenHeight * 0.01),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
              child: Obx(
                    () => ElevatedButton(
                  onPressed: controller.isFlipped.value
                      ? () async {
                    if (controller.currentIndex.value ==
                        controller.totalCards - 1) {
                      await controller.saveProgressAndExit();
                      Get.back();
                    } else {
                      controller.nextCard();
                    }
                  }
                      : null,

                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorSys.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    minimumSize: Size(screenWidth * 0.9, screenHeight * 0.06),
                    textStyle: TextStyle(fontSize: screenWidth * 0.045),
                  ),
                  child: Text(
                    'Continue',
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(color: Colors.white),
                  ),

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