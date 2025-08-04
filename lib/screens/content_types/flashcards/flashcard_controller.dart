import 'package:epi/controllers/bookmark_controller.dart';
import 'package:epi/models/content_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../contents/content_controller.dart';

class FlashcardsController extends GetxController {
  final int contentId;
  final int totalCards;
  final ContentController contentController = Get.find<ContentController>();
  final BookmarkController bookmarkController = Get.find<BookmarkController>();
  final GetStorage box = GetStorage();

  final PageController pageController = PageController();

  var currentIndex = 0.obs;
  var isFlipped = false.obs;
  RxBool isBookmarked = false.obs;

  FlashcardsController({
    required this.contentId,
    required this.totalCards,
  });

  void nextCard() {
    if (isFlipped.value) {
      if (currentIndex.value < totalCards - 1) {
        pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
        isFlipped.value = false;

        // ✅ Update progress as user moves through cards (auto-completes at 100%)
        _updateProgress();
      } else {
        // ✅ User has reached the last card, set progress to 100% (auto-completes)
        contentController.updateContentProgress(contentId, 100.0);

        // // ✅ Show completion message
        // Get.snackbar(
        //   'Congratulations!',
        //   'You have completed all flashcards!',
        //   snackPosition: SnackPosition.BOTTOM,
        //   backgroundColor: Colors.green,
        //   colorText: Colors.white,
        //   duration: const Duration(seconds: 2),
        // );
      }
    }
  }

  void previousCard() {
    if (currentIndex.value > 0) {
      pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      isFlipped.value = false;

      // ✅ Update progress when going back (auto-handles completion)
      _updateProgress();
    }
  }

  void onCardFlipped() {
    isFlipped.value = true;

    // ✅ Update progress when card is flipped (auto-handles completion)
    _updateProgress();
  }

  // ✅ Single method to update progress (auto-completes at 100%)
  void _updateProgress() {
    double progressPercentage = ((currentIndex.value + 1) / totalCards) * 100;
    contentController.updateContentProgress(contentId, progressPercentage);
    // ✅ No need for separate completion logic - handled automatically!
  }

  // ✅ Method to jump to a specific card and update progress
  void jumpToCard(int index) {
    if (index >= 0 && index < totalCards) {
      pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      currentIndex.value = index;
      isFlipped.value = false;
      _updateProgress(); // ✅ Auto-handles completion
    }
  }

  // ✅ Method to complete all cards (sets progress to 100%)
  void markAllAsViewed() {
    currentIndex.value = totalCards - 1;
    contentController.updateContentProgress(contentId, 100.0); // ✅ Auto-completes
  }

  Future<void> toggleBookmark(List<String> images, String title) async {
    isBookmarked.value = !isBookmarked.value;

    if (isBookmarked.value) {
      try {
        int? moduleId = await contentController.dbService.contentDao
            .getModuleIdByContentId(contentId);

        if (moduleId == null) {
          Get.snackbar('Error', 'Module ID not found');
          return;
        }

        await bookmarkController.saveBookmark(
          contentId: contentId,
          type: 'flashcards',
          title: title,
          data: ContentData(images: images),
          moduleNumber: "Module 1",
        );
      } catch (e) {
        Get.snackbar('Error', 'Bookmark failed');
      }
    }
  }

  // ✅ Simplified method - no need for separate completion tracking
  Future<void> saveProgressAndExit() async {
    double progressPercentage = ((currentIndex.value + 1) / totalCards) * 100;
    int? userId = box.read('userId');
    if (userId == null) return;

    double existingProgress = contentController.getContentProgress(contentId);

    // ✅ Only update if new progress is higher (auto-completes at 100%)
    if (progressPercentage > existingProgress) {
      await contentController.updateContentProgress(contentId, progressPercentage);
    }
  }

  // ✅ Method to get current progress percentage
  double get progressPercentage => ((currentIndex.value + 1) / totalCards) * 100;

  // ✅ Method to check if content is completed
  bool get isCompleted => contentController.isContentCompleted(contentId);

  @override
  void onClose() {
    saveProgressAndExit();
    pageController.dispose();
    super.onClose();
  }
}