import 'package:floor/floor.dart';

import '../Entities/dd_entity.dart';

@dao
abstract class DragAndDropGameItemDao {
  /// ✅ Insert multiple Drag and Drop Game items
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertGameItems(List<DragAndDropGameItemEntity> items);

  /// ✅ Retrieve all game items for a given contentId
  @Query('SELECT * FROM drag_and_drop_game_items WHERE contentId = :contentId')
  Future<List<DragAndDropGameItemEntity>> getGameItemsByContentId(int contentId);

  /// ✅ Delete all items related to a specific contentId (for updates)
  @Query('DELETE FROM drag_and_drop_game_items WHERE contentId = :contentId')
  Future<void> deleteGameItemsByContentId(int contentId);
}
