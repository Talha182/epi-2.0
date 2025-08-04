import 'package:epi/floor/database_service.dart';
import 'package:epi/floor/Entities/user_badge_entity.dart';
import 'package:epi/floor/Entities/user_xp_entity.dart';
import 'package:epi/models/test_model.dart';
import 'package:epi/services/notification_service.dart'; // Added
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../contents/content_controller.dart';
import 'result_screen.dart';

class QuizController extends GetxController {
  var currentQuestionIndex = 0.obs;
  var selectedOptionIndex = (-1).obs;
  var isAnswerChecked = false.obs;
  var score = 0.obs;
  var isCorrect = false.obs;
  final _databaseService = DatabaseService();
  final _notificationService = NotificationService(); // Added
  final box = GetStorage();

  final ContentController _contentController = Get.find<ContentController>();

  int? testId;
  int? moduleId;
  String? testType;
  int totalQuestions = 0;
  int attemptedQuestions = 0;
  bool _hasShownCompletionMessage = false;

  @override
  void onInit() {
    super.onInit();
    _notificationService.init(); // Initialize notifications
  }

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

    _updateTestProgress();
  }

  void _updateTestProgress() {
    if (testId == null || moduleId == null) return;

    double progressPercentage = totalQuestions > 0
        ? (attemptedQuestions / totalQuestions) * 100.0
        : 0.0;

    _contentController.updateTestProgress(testId!, moduleId!, progressPercentage);

    if (progressPercentage >= 100.0 && !_hasShownCompletionMessage) {
      _hasShownCompletionMessage = true;
    }
  }

  double get testProgress {
    if (testId == null) return 0.0;
    return _contentController.getTestProgress(testId!);
  }

  bool get isTestCompleted {
    if (testId == null) return false;
    return _contentController.isTestCompleted(testId!);
  }

  void selectOption(int index) {
    if (!isAnswerChecked.value) {
      selectedOptionIndex.value = index;
    }
  }

  void checkAnswer(Question question) {
    isCorrect.value = selectedOptionIndex.value == question.correctAnswer;
    if (isCorrect.value) score.value++;
    isAnswerChecked.value = true;

    if (attemptedQuestions < totalQuestions) {
      attemptedQuestions++;
      _updateTestProgress();
    }
  }

  void nextQuestion(List<Question> questions) {
    if (currentQuestionIndex.value < questions.length - 1) {
      selectedOptionIndex.value = -1;
      isAnswerChecked.value = false;
      currentQuestionIndex.value++;
    } else {
      _completeTest();
      showFinalScore(questions.length);
    }
  }

  void _completeTest() {
    if (testId != null && moduleId != null) {
      _contentController.markTestAsCompleted(testId!, moduleId!);
    }
  }

  Future<void> showFinalScore(int totalQuestions) async {
    if (testId != null && moduleId != null) {
      await saveXP(
        moduleId: moduleId!,
        moduleTitle: "Module",
        testType: testType ?? "test",
        totalQuestions: totalQuestions,
        correctQuestions: score.value,
      );
    }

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
    final userId = box.read('userId') ?? 1;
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

    await _awardBadges(totalQuestions, correctQuestions, userId);
  }

  Future<void> _awardBadges(int totalQuestions, int correctQuestions, int userId) async {
    final badgeDao = _databaseService.badgeDao;
    final userBadgeDao = _databaseService.userBadgeDao;

    // High Achiever: Score ≥ 90%
    double scorePercentage = totalQuestions > 0 ? (correctQuestions / totalQuestions) * 100 : 0.0;
    if (scorePercentage >= 90) {
      final badge = await badgeDao.findBadgeById(3);
      if (badge != null) {
        final existingBadge = await userBadgeDao.findUserBadge(userId, badge.id);
        if (existingBadge == null) {
          await userBadgeDao.insertUserBadge(
            UserBadgeEntity(userId: userId, badgeId: badge.id),
          );
          await _notificationService.showBadgeNotification(
            userId: userId,
            badgeTitle: badge.title,
            badgeId: badge.id,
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
      final badge = await badgeDao.findBadgeById(4);
      if (badge != null) {
        final existingBadge = await userBadgeDao.findUserBadge(userId, badge.id);
        if (existingBadge == null) {
          await userBadgeDao.insertUserBadge(
            UserBadgeEntity(userId: userId, badgeId: badge.id),
          );
          await _notificationService.showBadgeNotification(
            userId: userId,
            badgeTitle: badge.title,
            badgeId: badge.id,
          );
        }
      }
    }

    // The Solver: Completed ≥ 10 questions
    if (totalQuestions >= 10) {
      final badge = await badgeDao.findBadgeById(5);
      if (badge != null) {
        final existingBadge = await userBadgeDao.findUserBadge(userId, badge.id);
        if (existingBadge == null) {
          await userBadgeDao.insertUserBadge(
            UserBadgeEntity(userId: userId, badgeId: badge.id),
          );
          await _notificationService.showBadgeNotification(
            userId: userId,
            badgeTitle: badge.title,
            badgeId: badge.id,
          );
        }
      }
    }
  }

  void handleQuizExit() {
    _updateTestProgress();
  }

  void resetQuiz() {
    currentQuestionIndex.value = 0;
    selectedOptionIndex.value = -1;
    isAnswerChecked.value = false;
    score.value = 0;
    attemptedQuestions = 0;
    _hasShownCompletionMessage = false;

    if (testId != null && moduleId != null) {
      _contentController.updateTestProgress(testId!, moduleId!, 0.0);
    }
  }

  double get progressPercentage {
    return totalQuestions > 0 ? (attemptedQuestions / totalQuestions) * 100.0 : 0.0;
  }

  String get questionsAnsweredText {
    return "$attemptedQuestions / $totalQuestions";
  }

  @override
  void onClose() {
    handleQuizExit();
    super.onClose();
  }
}