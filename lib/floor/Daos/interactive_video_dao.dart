import 'package:floor/floor.dart';
import '../Entities/interactive_video_entity.dart';

@dao
abstract class InteractiveQuestionDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<int> insertQuestion(InteractiveQuestionEntity question);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertQuestions(
      List<InteractiveQuestionEntity> questions); // Bulk insert

  @Query('SELECT * FROM interactive_questions WHERE contentId = :contentId')
  Future<List<InteractiveQuestionEntity>> getQuestionsByContentId(
      int contentId);
}

@dao
abstract class InteractiveQuestionOptionDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertOptions(List<InteractiveQuestionOptionEntity> options);

  // ✅ Add this method to fetch options by question ID
  @Query(
      'SELECT * FROM interactive_question_options WHERE questionId = :questionId')
  Future<List<InteractiveQuestionOptionEntity>> getOptionsByQuestionId(
      int questionId);
}
