import 'package:floor/floor.dart';
import '../Entities/content_entity.dart';

@dao
abstract class ContentDao {
  // Insert a content item
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<int> insertContent(ContentEntity content);

  @Query('SELECT * FROM contents WHERE id = :contentId')
  Future<ContentEntity?> getContentById(int contentId);

  // Insert multiple contents
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<List<int>> insertContents(List<ContentEntity> contents);

  // Update a content item
  @Update(onConflict: OnConflictStrategy.replace)
  Future<void> updateContent(ContentEntity content);

  @Query(
      'SELECT * FROM contents WHERE sectionId IN (SELECT id FROM sections WHERE moduleId = :moduleId)')
  Future<List<ContentEntity>> getContentsByModuleId(int moduleId);

  // Delete a content item
  @delete
  Future<void> deleteContent(ContentEntity content);

  // Get contents by section ID
  @Query('SELECT * FROM contents WHERE sectionId = :sectionId')
  Future<List<ContentEntity>> getContentsBySectionId(int sectionId);

  @Query('''
  SELECT modules.id FROM modules
  INNER JOIN sections ON sections.moduleId = modules.id
  INNER JOIN contents ON contents.sectionId = sections.id
  WHERE contents.id = :contentId
  LIMIT 1
''')
  Future<int?> getModuleIdByContentId(int contentId);

  @Query('SELECT * from contents WHERE title LIKE :query OR description LIKE :query')
  Future<List<ContentEntity>> searchContents(String query);

}

@dao
abstract class ContentDataDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<int> insertContentData(ContentDataEntity contentData);

  @Query('SELECT * FROM content_data WHERE contentId = :contentId')
  Future<ContentDataEntity?> getContentDataByContentId(int contentId);
}

@dao
abstract class ContentImageDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertImage(ContentImageEntity image);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertImages(List<ContentImageEntity> images); // Bulk insert

  @Query('SELECT * FROM content_images WHERE contentId = :contentId')
  Future<List<ContentImageEntity>> getImagesByContentId(int contentId);
}

@dao
abstract class ContentVideoDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertVideo(ContentVideoEntity video);

  @Update(onConflict: OnConflictStrategy.replace)
  Future<void> updateVideo(ContentVideoEntity video); // Add update method

  @Query('SELECT * FROM content_videos WHERE contentId = :contentId')
  Future<List<ContentVideoEntity>> getVideosByContentId(
      int contentId); // Return List instead of single row

  @Query(
      'SELECT * FROM content_videos WHERE contentId = :contentId LIMIT 1') // Ensure only one row is returned
  Future<ContentVideoEntity?> getVideoByContentId(int contentId);
}
