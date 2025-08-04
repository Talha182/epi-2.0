import 'package:epi/utils/ColorsSys.dart';
import 'package:epi/widgets/customAppBar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../models/test_model.dart';
import 'quiz_controller.dart';
import 'package:intl/intl.dart' as intl;

class QuizScreen extends StatelessWidget {
  final String title;
  final List<Question> questions;
  final int moduleId;
  final int testId;
  final String moduleTitle;
  final String testType;
  final QuizController controller = Get.put(QuizController());

  QuizScreen({
    super.key,
    required this.title,
    required this.questions,
    required this.testId,
    required this.moduleId,
    required this.moduleTitle,
    required this.testType,
  }) {
    // Initialize the QuizController and call initializeTest
    final controller = Get.put(QuizController());
    controller.initializeTest(
      testId: testId,
      moduleId: moduleId,
      testType: testType,
      totalQuestions: questions.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final screenHeight = mediaQuery.size.height;
    final appTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: CustomAppBar(
        showBackButton: true,
        showProfileImage: true,
        showFavoriteIcon: true,
        title: "Assessment",
      ),
      body: Obx(() {
        final question = questions[controller.currentQuestionIndex.value];
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.all(screenWidth * 0.04),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(appTheme, screenWidth),
                _buildProgressIndicator(screenWidth),
                _buildQuestionCard(question, screenWidth),
                _buildOptionsList(question, screenWidth, screenHeight),
                _buildConfirmButton(context, screenWidth),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildHeader(TextTheme appTheme, double screenWidth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: appTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: ColorSys.primary,
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            "${controller.currentQuestionIndex.value + 1} of ${questions.length}",
            style: TextStyle(
              fontFamily: "UrduType",
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: ColorSys.textGrey,
            ),
          ),
        ),
        SizedBox(height: screenWidth * 0.02),
      ],
    );
  }

  Widget _buildProgressIndicator(double screenWidth) {
    return Column(
      children: [
        LinearProgressIndicator(
          minHeight: 8,
          borderRadius: BorderRadius.circular(10),
          backgroundColor: Colors.grey.shade300,
          color: ColorSys.primary,
          value: (controller.currentQuestionIndex.value + 1) / questions.length,
        ),
        SizedBox(height: screenWidth * 0.04),
      ],
    );
  }

  Widget _buildQuestionCard(Question question, double screenWidth) {
    return Container(
      width: screenWidth,
      padding: EdgeInsets.all(screenWidth * 0.03),
      decoration: BoxDecoration(
        color: ColorSys.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Text(
            " Q${controller.currentQuestionIndex.value + 1}",
            style: const TextStyle(
              fontFamily: "UrduType",
              fontSize: 14,
              color: Colors.white,

            ),
          ),
          SizedBox(height: screenWidth * 0.02),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              " ${question.question}",
              style: const TextStyle(
                fontFamily: "UrduType",
                fontSize: 14,
                color: Colors.white,
                height: 2,
                fontWeight: FontWeight.bold,

              ),
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,

            ),
          ),
          SizedBox(height: screenWidth * 0.02),

        ],
      ),
    );
  }

  Widget _buildOptionsList(
      Question question, double screenWidth, double screenHeight) {
    return Expanded(
      child: SingleChildScrollView(
        child: Container(
          width: screenWidth,
          padding: EdgeInsets.all(screenWidth * 0.03),
          margin: EdgeInsets.only(
              bottom: screenHeight * 0.1, top: screenHeight * 0.02),
          decoration: BoxDecoration(
            color: ColorSys.primaryLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: question.options!.asMap().entries.map((entry) {
              int idx = entry.key;
              Option option = entry.value;
              Color optionColor = controller.isAnswerChecked.value
                  ? (idx == question.correctAnswer
                      ? Colors.green
                      : (idx == controller.selectedOptionIndex.value
                          ? Colors.red
                          : Colors.transparent))
                  : (controller.selectedOptionIndex.value == idx
                      ? ColorSys.primary
                      : Colors.transparent);

              return GestureDetector(
                onTap: () => controller.selectOption(idx),
                child: Container(
                  width: screenWidth,
                  margin: EdgeInsets.symmetric(vertical: screenWidth * 0.015),
                  padding: EdgeInsets.all(screenWidth * 0.03),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.white,
                    border: Border.all(color: optionColor, width: 2),
                  ),
                  child: Text(
                    option.text!,
                    style: const TextStyle(
                      fontFamily: "UrduType",
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildConfirmButton(BuildContext context, double screenWidth) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: screenWidth * 0.04),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: screenWidth * 0.035),
          backgroundColor: ColorSys.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        onPressed: controller.selectedOptionIndex.value == -1
            ? null
            : () => _handleConfirm(context),
        child: Text(
          controller.currentQuestionIndex.value < questions.length - 1
              ? "Confirm"
              : "Finish",
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
        ),
      ),
    );
  }

  void _handleConfirm(BuildContext context) {
    final question = questions[controller.currentQuestionIndex.value];
    controller.checkAnswer(question);
    Get.bottomSheet(
      SafeArea(
        child: _buildBottomSheet(context, question),
      ),
      isDismissible: false,
      enableDrag: false,
    );
  }

  Widget _buildBottomSheet(BuildContext context, Question question) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            spreadRadius: 2,
            blurRadius: 8,
          ),
        ],
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 1,
                  child: Image.asset(
                    controller.isCorrect.value
                        ? "assets/images/correct.png"
                        : "assets/images/wrong.png",
                    fit: BoxFit.contain,
                  ),
                ),
                SizedBox(width: screenWidth * 0.013),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: controller.isCorrect.value
                                  ? Colors.green.withOpacity(0.2)
                                  : Colors.red.withOpacity(0.2),
                            ),
                            child: Icon(
                              size: 16,
                              controller.isCorrect.value
                                  ? Icons.check
                                  : Icons.close,
                              color: controller.isCorrect.value
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.025),
                          Text(
                            controller.isCorrect.value
                                ? "درست جواب"
                                : "غلط جواب",
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontFamily: "UrduType",
                                  fontSize: 14,
                                  color: controller.isCorrect.value
                                      ? Colors.green
                                      : Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                      SizedBox(height: screenWidth * 0.025),
                      ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: screenWidth * 0.6),
                        child: Text(
                          question.options![controller.selectedOptionIndex.value].feedback!,
                          style: TextStyle(
                            fontFamily: "UrduType",
                            fontSize: 14,
                            color: ColorSys.blackText,
                            height: 1.5, // ✅ Added line height
                          ),
                          textAlign: TextAlign.right,
                          textDirection: TextDirection.rtl,
                          softWrap: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: screenWidth * 0.05),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorSys.primary,
                  padding: EdgeInsets.symmetric(vertical: screenWidth * 0.035),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () async {
                  Get.back();
                  if (controller.currentQuestionIndex.value <
                      questions.length - 1) {
                    controller.nextQuestion(questions);
                  } else {
                    await controller.saveXP(
                      moduleId: moduleId,
                      moduleTitle: moduleTitle,
                      testType: testType,
                      totalQuestions: questions.length,
                      correctQuestions: controller.score.value
                    );
                    controller.showFinalScore(questions.length);
                  }
                },
                child: Text(
                  controller.currentQuestionIndex.value < questions.length - 1
                      ? "Continue"
                      : "Finish",
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

}
