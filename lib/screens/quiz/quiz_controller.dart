import 'package:epi/floor/database_service.dart';
import 'package:epi/floor/Entities/user_badge_entity.dart';
import 'package:epi/floor/Entities/user_xp_entity.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../models/test_model.dart';
import '../contents/content_controller.dart';
import 'result_screen.dart';

class QuizController extends GetxController {
  var currentQuestionIndex = 0.obs;
  var selectedOptionIndex = (-1).obs;
  var isAnswerChecked = false.obs;
  var score = 0.obs;
  var isCorrect = false.obs;
  final _databaseService = DatabaseService();
  final box = GetStorage();

  // Add ContentController for progress tracking
  final ContentController _contentController = Get.find<ContentController>();

  // Test details for progress tracking
  int? testId;
  int? moduleId;
  String? testType;
  int totalQuestions = 0;
  int attemptedQuestions = 0;
  bool _hasShownCompletionMessage = false;

  // Initialize test progress tracking
  void initializeTest({
    required int testId,
    required int moduleId,
    required String testType,
    required int totalQuestions,
  }) {
    this.testId = testId;
    this.moduleId = moduleId;
    this.testType = testType;
    this.totalQuestions = totalQuestions;
    attemptedQuestions = 0;
    _hasShownCompletionMessage = false;

    // Initialize test progress at 0%
    _updateTestProgress();
  }

  // Update test progress based on attempted questions
  void _updateTestProgress() {
    if (testId == null || moduleId == null) return;

    double progressPercentage = totalQuestions > 0
        ? (attemptedQuestions / totalQuestions) * 100.0
        : 0.0;

    _contentController.updateTestProgress(testId!, moduleId!, progressPercentage);

    // Show completion message when all questions attempted
    if (progressPercentage >= 100.0 && !_hasShownCompletionMessage) {
      _hasShownCompletionMessage = true;
    }
  }

  // Get current test progress
  double get testProgress {
    if (testId == null) return 0.0;
    return _contentController.getTestProgress(testId!);
  }

  // Check if test is completed
  bool get isTestCompleted {
    if (testId == null) return false;
    return _contentController.isTestCompleted(testId!);
  }

  // Select an option if no answer has been confirmed yet
  void selectOption(int index) {
    if (!isAnswerChecked.value) {
      selectedOptionIndex.value = index;
    }
  }

  // Check if the selected option is correct and update progress
  void checkAnswer(Question question) {
    isCorrect.value = selectedOptionIndex.value == question.correctAnswer;
    if (isCorrect.value) score.value++;
    isAnswerChecked.value = true;

    // Increment attempted questions and update progress
    if (attemptedQuestions < totalQuestions) {
      attemptedQuestions++;
      _updateTestProgress();
    }
  }

  // Move to the next question or navigate to the result screen
  void nextQuestion(List<Question> questions) {
    if (currentQuestionIndex.value < questions.length - 1) {
      selectedOptionIndex.value = -1;
      isAnswerChecked.value = false;
      currentQuestionIndex.value++;
    } else {
      // Ensure test is marked as completed before showing final score
      _completeTest();
      showFinalScore(questions.length);
    }
  }

  // Mark test as completed
  void _completeTest() {
    if (testId != null && moduleId != null) {
      // Ensure 100% completion
      _contentController.markTestAsCompleted(testId!, moduleId!);
    }
  }

  // Show the final score and navigate to the result screen
  Future<void> showFinalScore(int totalQuestions) async {
    // Save XP and ensure test completion
    if (testId != null && moduleId != null) {
      await saveXP(
        moduleId: moduleId!,
        moduleTitle: "Module", // You might want to pass this from the calling screen
        testType: testType ?? "test",
        totalQuestions: totalQuestions,
        correctQuestions: score.value,
      );
    }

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
    final userId = box.read('userId') ?? 1; // Fallback to default user ID
    if (userId == null) return;

    final int xpEarned = correctQuestions * 200;

    final newXP = UserXP(
      userId: userId,
      xpEarned: xpEarned,
      moduleId: moduleId,
      moduleTitle: moduleTitle,
      testType: testType,
      totalQuestions: totalQuestions,
      correctQuestions: correctQuestions,
      testId: testId!,
    );

    await _databaseService.userXpDao.insertUserXP(newXP);

    // Award badges based on quiz performance
    await _awardBadges(totalQuestions, correctQuestions, userId);
  }

  Future<void> _awardBadges(int totalQuestions, int correctQuestions, int userId) async {
    final badgeDao = _databaseService.badgeDao;
    final userBadgeDao = _databaseService.userBadgeDao;

    // High Achiever: Score ≥ 90%
    double scorePercentage = totalQuestions > 0 ? (correctQuestions / totalQuestions) * 100 : 0.0;
    if (scorePercentage >= 90) {
      final badge = await badgeDao.findBadgeById(3); // High Achiever
      if (badge != null) {
        final existingBadge = await userBadgeDao.findUserBadge(userId, badge.id);
        if (existingBadge == null) {
          await userBadgeDao.insertUserBadge(
            UserBadgeEntity(userId: userId, badgeId: badge.id),
          );
        }
      }
    }

    // Rising Star: Improvement in score
    final previousAttempts = await _databaseService.userXpDao.getUserXPRecords(userId);
    final previousAttempt = previousAttempts.firstWhereOrNull(
      (xp) => xp.testId == testId && xp.moduleId == moduleId,
    );
    if (previousAttempt != null && correctQuestions > previousAttempt.correctQuestions) {
      final badge = await badgeDao.findBadgeById(4); // Rising Star
      if (badge != null) {
        final existingBadge = await userBadgeDao.findUserBadge(userId, badge.id);
        if (existingBadge == null) {
          await userBadgeDao.insertUserBadge(
            UserBadgeEntity(userId: userId, badgeId: badge.id),
          );
        }
      }
    }

    // The Solver: Completed ≥ 10 questions
    if (totalQuestions >= 10) {
      final badge = await badgeDao.findBadgeById(5); // The Solver
      if (badge != null) {
        final existingBadge = await userBadgeDao.findUserBadge(userId, badge.id);
        if (existingBadge == null) {
          await userBadgeDao.insertUserBadge(
            UserBadgeEntity(userId: userId, badgeId: badge.id),
          );
        }
      }
    }
  }

  // Handle quiz exit (save progress before leaving)
  void handleQuizExit() {
    // Update progress before exiting
    _updateTestProgress();
  }

  // Reset quiz for a new attempt
  void resetQuiz() {
    currentQuestionIndex.value = 0;
    selectedOptionIndex.value = -1;
    isAnswerChecked.value = false;
    score.value = 0;
    attemptedQuestions = 0;
    _hasShownCompletionMessage = false;

    // Reset test progress
    if (testId != null && moduleId != null) {
      _contentController.updateTestProgress(testId!, moduleId!, 0.0);
    }
  }

  // Calculate progress percentage for UI display
  double get progressPercentage {
    return totalQuestions > 0 ? (attemptedQuestions / totalQuestions) * 100.0 : 0.0;
  }

  // Get questions answered vs total for UI display
  String get questionsAnsweredText {
    return "$attemptedQuestions / $totalQuestions";
  }

  @override
  void onClose() {
    // Save progress when controller is disposed
    handleQuizExit();
    super.onClose();
  }
}