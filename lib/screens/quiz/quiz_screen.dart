import 'package:epi/utils/ColorsSys.dart';
import 'package:epi/widgets/customAppBar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../models/test_model.dart';
import 'quiz_controller.dart';

class QuizScreen extends StatelessWidget {
  final String title;
  final List<Question> questions;
  final int moduleId;
  final String moduleTitle;
  final String testType;
  final QuizController controller = Get.put(QuizController());

  QuizScreen(
      {super.key,
      required this.title,
      required this.questions,
      required this.moduleId,
      required this.moduleTitle,
      required this.testType});

  @override
  Widget build(BuildContext context) {
    final appTheme = Theme.of(context).textTheme;
    final screenWidth = MediaQuery.of(context).size.width;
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
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: appTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold, color: ColorSys.primary)),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    "${controller.currentQuestionIndex.value + 1} of ${questions.length}",
                    style: TextStyle(
                      fontFamily: "UrduType",
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: ColorSys.textGrey,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(10),
                  backgroundColor: Colors.grey.shade300,
                  color: ColorSys.primary,
                  value: (controller.currentQuestionIndex.value + 1) /
                      questions.length,
                ),
                const SizedBox(height: 16),
                Container(
                  width: screenWidth,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: ColorSys.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        " Q${controller.currentQuestionIndex.value + 1}",
                        style: TextStyle(
                          fontFamily: "UrduType",
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          " ${question.question}",
                          style: TextStyle(
                            fontFamily: "UrduType",
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Container(
                    width: screenWidth,
                    padding: const EdgeInsets.all(12),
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
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: Colors.white,
                              border: Border.all(color: optionColor, width: 2),
                            ),
                            child: Text(
                              option.text!,
                              style: TextStyle(
                                fontFamily: "UrduType",
                                fontSize: 16,
                              ),
                              textDirection: TextDirection.rtl,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: ColorSys.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: controller.selectedOptionIndex.value == -1
                        ? null
                        : () {
                            controller.checkAnswer(question);
                            Get.bottomSheet(
                              SafeArea(
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(20),
                                      topRight: Radius.circular(20),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.2),
                                        spreadRadius: 2,
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                  child: Directionality(
                                    textDirection: TextDirection.rtl,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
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
                                            const SizedBox(width: 5),
                                            Expanded(
                                              flex: 3,
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Container(
                                                        padding:
                                                            EdgeInsets.all(4),
                                                        decoration:
                                                            BoxDecoration(
                                                          shape:
                                                              BoxShape.circle,
                                                          color: controller
                                                                  .isCorrect
                                                                  .value
                                                              ? Colors.green
                                                                  .withOpacity(
                                                                      0.2)
                                                              : Colors.red
                                                                  .withOpacity(
                                                                      0.2),
                                                        ),
                                                        child: Center(
                                                          child: Icon(
                                                            size: 16,
                                                            controller.isCorrect
                                                                    .value
                                                                ? Icons.check
                                                                : Icons.close,
                                                            color: controller
                                                                    .isCorrect
                                                                    .value
                                                                ? Colors.green
                                                                : Colors.red,
                                                          ),
                                                        ),
                                                      ),
                                                      SizedBox(width: 10),
                                                      Text(
                                                        controller
                                                                .isCorrect.value
                                                            ? "درست جواب"
                                                            : "غلط جواب",
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .titleLarge
                                                            ?.copyWith(
                                                                fontFamily:
                                                                    "UrduType",
                                                                color: controller
                                                                        .isCorrect
                                                                        .value
                                                                    ? Colors
                                                                        .green
                                                                    : Colors
                                                                        .red,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 10),
                                                  ConstrainedBox(
                                                    constraints: BoxConstraints(
                                                      maxWidth:
                                                          screenWidth * 0.6,
                                                    ),
                                                    child: Text(
                                                      question
                                                          .options![controller
                                                              .selectedOptionIndex
                                                              .value]
                                                          .feedback!,
                                                      style: TextStyle(
                                                        fontFamily: "UrduType",
                                                        fontSize: 16,
                                                        color:
                                                            ColorSys.blackText,
                                                      ),
                                                      softWrap: true,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 20),
                                        SizedBox(
                                          width: double.infinity,
                                          child: ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: ColorSys.primary,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 14),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                            ),
                                            onPressed: () async {
                                              Get.back();
                                              if (controller
                                                      .currentQuestionIndex
                                                      .value <
                                                  questions.length - 1) {
                                                controller
                                                    .nextQuestion(questions);
                                              } else {
                                                await controller.saveXP(
                                                  moduleId: moduleId,
                                                  moduleTitle: moduleTitle,
                                                  testType: testType,
                                                );
                                                controller.showFinalScore(
                                                    questions.length);
                                              }
                                            },
                                            child: Text(
                                              controller.currentQuestionIndex
                                                          .value <
                                                      questions.length - 1
                                                  ? "Continue"
                                                  : "Finish",
                                              style: const TextStyle(
                                                  color: Colors.white),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              isDismissible: false,
                              enableDrag: false,
                            );
                          },
                    child: Text(
                      controller.currentQuestionIndex.value <
                              questions.length - 1
                          ? "Confirm"
                          : "Finish",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white, fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
