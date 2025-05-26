import 'package:floor/floor.dart';

import '../Entities/user_progress_entity.dart';

@dao
abstract class UserProgressDao {

  @Query('SELECT * FROM user_progress WHERE userId = :userId')
  Future<List<UserProgressEntity>> getAllUserProgress(int userId); 


  @Query('SELECT * FROM user_progress WHERE userId = :userId AND moduleId = :moduleId')
  Future<List<UserProgressEntity>> getAllUserProgressForModule(
      int userId, int moduleId); 

  @Query(
      'SELECT * FROM user_progress WHERE userId = :userId AND contentId = :contentId')
  Future<UserProgressEntity?> getUserContentProgress(int userId, int contentId);

  @Insert(onConflict: OnConflictStrategy.ignore) 
  Future<void> insertUserProgress(UserProgressEntity progress);

  @Update()
  Future<void> updateUserProgress(UserProgressEntity progress);
}
