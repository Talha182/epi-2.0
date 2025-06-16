import 'package:epi/floor/database_service.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../floor/Entities/user_xp_entity.dart';
import '../../models/test_model.dart';
import 'result_screen.dart';

class QuizController extends GetxController {
  var currentQuestionIndex = 0.obs;
  var selectedOptionIndex = (-1).obs;
  var isAnswerChecked = false.obs;
  var score = 0.obs;
  var isCorrect = false.obs;
  final _databaseService = DatabaseService();
  final box = GetStorage();

  /// Select an option if no answer has been confirmed yet
  void selectOption(int index) {
    if (!isAnswerChecked.value) {
      selectedOptionIndex.value = index;
    }
  }

  /// Check if the selected option is correct
  void checkAnswer(Question question) {
    isCorrect.value = selectedOptionIndex.value == question.correctAnswer;
    if (isCorrect.value) score.value++;
    isAnswerChecked.value = true;
  }

  /// Move to the next question or navigate to the result screen
  void nextQuestion(List<Question> questions) {
    if (currentQuestionIndex.value < questions.length - 1) {
      selectedOptionIndex.value = -1;
      isAnswerChecked.value = false;
      currentQuestionIndex.value++;
    } else {
      showFinalScore(questions.length);
    }
  }

  /// Show the final score and navigate to the result screen
  Future<void> showFinalScore(int totalQuestions) async {

    // Navigate to the ResultScreen
    Get.off(() => ResultScreen(
          score: score.value,
          totalQuestions: totalQuestions,
        ));
  }

  Future<void> saveXP({
    required int moduleId,
    required String moduleTitle,
    required String testType,
    required int totalQuestions,
    required int correctQuestions,
  }) async {
    final userId = box.read('userId');

    if (userId == null) return;

    final int xpEarned = score.value * 200;

    final newXP = UserXP(
      userId: userId,
      xpEarned: xpEarned,
      moduleId: moduleId,
      moduleTitle: moduleTitle,
      testType: testType,
      totalQuestions: totalQuestions,
      correctQuestions: correctQuestions
    );

    await _databaseService.userXpDao.insertUserXP(newXP);
  }


  /// Reset quiz for a new attempt
  void resetQuiz() {
    currentQuestionIndex.value = 0;
    selectedOptionIndex.value = -1;
    isAnswerChecked.value = false;
    score.value = 0;
  }
}
