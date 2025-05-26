import 'dart:convert';
import 'package:get/get.dart';
import 'package:epi/models/content_model.dart';
import 'package:epi/floor/Entities/bookmark_entity.dart';
import 'package:epi/floor/database_service.dart';

class BookmarkController extends GetxController {
  final dbService = DatabaseService();

  BookmarkController();

  Future<void> saveBookmark({
    required int contentId,
    required String type,
    required String title,
    required String moduleNumber,
    required ContentData data,
  }) async {
    try {
      // 🔍 Fetch moduleId from contentId
      int? moduleId = await dbService.contentDao.getModuleIdByContentId(contentId);

      if (moduleId == null) {
        Get.snackbar('Error', 'Module ID not found for this content');
        return;
      }

      final bookmark = BookmarkEntity(
        moduleId: moduleId,
        contentId: contentId,
        type: type,
        title: title,
        moduleNumber: moduleNumber,
        dataJson: jsonEncode(data.toJson()),
      );

      await dbService.bookmarkDao.insertBookmark(bookmark);
      // Get.snackbar('Bookmarked', 'Content saved to bookmarks');
    } catch (e) {
      Get.snackbar('Error', 'Failed to save bookmark');
    }
  }

  Future<List<BookmarkEntity>> getBookmarks() async {
    return await dbService.bookmarkDao.getAllBookmarks();
  }

  Future<void> deleteBookmark(int contentId, int moduleId) async {
    await dbService.bookmarkDao.deleteBookmark(contentId, moduleId);
  }

  Future<void> clearAllBookmarks() async {
    await dbService.bookmarkDao.clearAllBookmarks();
  }
}
