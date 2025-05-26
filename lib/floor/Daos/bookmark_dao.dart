import 'package:floor/floor.dart';

import '../Entities/bookmark_entity.dart';

@dao
abstract class BookmarkDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertBookmark(BookmarkEntity bookmark);

  @Query('SELECT * FROM bookmarks')
  Future<List<BookmarkEntity>> getAllBookmarks();

  @Query('DELETE FROM bookmarks WHERE contentId = :contentId AND moduleId = :moduleId')
  Future<void> deleteBookmark(int contentId, int moduleId);

  @Query('DELETE FROM bookmarks')
  Future<void> clearAllBookmarks();
}
