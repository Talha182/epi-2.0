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
    }
  }

  void onCardFlipped() {
    isFlipped.value = true;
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
          data: ContentData(images: images), moduleNumber: "Module 1",
        );
      } catch (e) {
        Get.snackbar('Error', 'Bookmark failed');
      }
    }
  }

  Future<void> saveProgressAndExit() async {
    double progressPercentage = ((currentIndex.value + 1) / totalCards) * 100;
    int? userId = box.read('userId');
    if (userId == null) return;

    double existingProgress = contentController.getContentProgress(contentId);
    if (progressPercentage > existingProgress) {
      await contentController.updateContentProgress(contentId, progressPercentage);
    }
  }

  @override
  void onClose() {
    saveProgressAndExit();
    pageController.dispose();
    super.onClose();
  }
}
