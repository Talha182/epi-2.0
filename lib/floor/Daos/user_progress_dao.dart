// ✅ Updated UserProgressDao to handle both content and tests
import 'package:floor/floor.dart';
import '../Entities/user_progress_entity.dart';

@dao
abstract class UserProgressDao {

  // ✅ Get all progress for a user
  @Query('SELECT * FROM user_progress WHERE userId = :userId')
  Future<List<UserProgressEntity>> getAllUserProgress(int userId);

  // ✅ Get all progress for a user in a module
  @Query('SELECT * FROM user_progress WHERE userId = :userId AND moduleId = :moduleId')
  Future<List<UserProgressEntity>> getAllUserProgressForModule(int userId, int moduleId);

  // ✅ Get content progress for a user
  @Query('SELECT * FROM user_progress WHERE userId = :userId AND type = "content"')
  Future<List<UserProgressEntity>> getAllUserContentProgress(int userId);

  // ✅ Get test progress for a user
  @Query('SELECT * FROM user_progress WHERE userId = :userId AND type = "test"')
  Future<List<UserProgressEntity>> getAllUserTestProgress(int userId);

  // ✅ Get specific content progress
  @Query('SELECT * FROM user_progress WHERE userId = :userId AND itemId = :contentId AND type = "content"')
  Future<UserProgressEntity?> getUserContentProgress(int userId, int contentId);

  // ✅ Get specific test progress
  @Query('SELECT * FROM user_progress WHERE userId = :userId AND itemId = :testId AND type = "test"')
  Future<UserProgressEntity?> getUserTestProgress(int userId, int testId);

  // ✅ Get completed content for a user
  @Query('SELECT * FROM user_progress WHERE userId = :userId AND type = "content" AND isCompleted = 1')
  Future<List<UserProgressEntity>> getCompletedContent(int userId);

  // ✅ Get completed tests for a user
  @Query('SELECT * FROM user_progress WHERE userId = :userId AND type = "test" AND isCompleted = 1')
  Future<List<UserProgressEntity>> getCompletedTests(int userId);

  // ✅ Get completed items for a user in a specific module
  @Query('SELECT * FROM user_progress WHERE userId = :userId AND moduleId = :moduleId AND isCompleted = 1')
  Future<List<UserProgressEntity>> getCompletedItemsForModule(int userId, int moduleId);

  // ✅ Get completed content for a user in a specific module
  @Query('SELECT * FROM user_progress WHERE userId = :userId AND moduleId = :moduleId AND type = "content" AND isCompleted = 1')
  Future<List<UserProgressEntity>> getCompletedContentForModule(int userId, int moduleId);

  // ✅ Get completed tests for a user in a specific module
  @Query('SELECT * FROM user_progress WHERE userId = :userId AND moduleId = :moduleId AND type = "test" AND isCompleted = 1')
  Future<List<UserProgressEntity>> getCompletedTestsForModule(int userId, int moduleId);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertUserProgress(UserProgressEntity progress);

  @Update()
  Future<void> updateUserProgress(UserProgressEntity progress);

  @delete
  Future<void> deleteUserProgress(UserProgressEntity progress);
}