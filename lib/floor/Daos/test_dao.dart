import 'package:floor/floor.dart';
import '../Entities/test_entity.dart';

@dao
abstract class TestDao {
  // Insert a test
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<int> insertTest(TestEntity test);

  // Insert multiple tests
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<List<int>> insertTests(List<TestEntity> tests);

  // Update a test
  @Update(onConflict: OnConflictStrategy.replace)
  Future<void> updateTest(TestEntity test);

  // Delete a test
  @delete
  Future<void> deleteTest(TestEntity test);

  // Get a test by ID
  @Query('SELECT * FROM tests WHERE id = :id')
  Future<TestEntity?> getTestById(int id);

  // Get all tests for a module
  @Query('SELECT * FROM tests WHERE moduleId = :moduleId')
  Future<List<TestEntity>> getTestsByModuleId(int moduleId);
}

@dao
abstract class QuestionDao {
  // Insert a question
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<int> insertQuestion(QuestionEntity question);

  // Insert multiple questions
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<List<int>> insertQuestions(List<QuestionEntity> questions);

  // Update a question
  @Update(onConflict: OnConflictStrategy.replace)
  Future<void> updateQuestion(QuestionEntity question);

  // Delete a question
  @delete
  Future<void> deleteQuestion(QuestionEntity question);

  // Get questions by test ID
  @Query('SELECT * FROM questions WHERE testId = :testId')
  Future<List<QuestionEntity>> getQuestionsByTestId(int testId);
}

@dao
abstract class OptionDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertOption(OptionEntity option);

  // **Fix: Ensure batch insertion works**
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<List<int>> insertOptions(List<OptionEntity> options);

  @Query('SELECT * FROM options WHERE questionId = :questionId')
  Future<List<OptionEntity>> getOptionsByQuestionId(int questionId);
}
