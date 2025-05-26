// ignore_for_file: file_names, avoid_print

import 'dart:convert';

import 'package:epi/widgets/custom_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class QuizController extends GetxController {
  var questions = [].obs; // Holds quiz questions
  var selectedAnswers = <int, String>{}.obs; // Stores selected answers
  var selectedAnswerIndex = (-1).obs;  // Track selected option index
  var currentQuestionIndex = 0.obs;  // Track current question
  var totalQuestions = 10.obs;  // Total number of questions
  var progress = 0.0.obs;  // Progress value for LinearProgressIndicator

  late BuildContext context;
  @override
  void onInit() {
    super.onInit();
    loadQuiz();
  }

  Future<void> loadQuiz() async {
    try {
      String data = await rootBundle.loadString('images/quiz.json');
      Map<String, dynamic> jsonResult = json.decode(data);
      questions.value = jsonResult["questions"];
      totalQuestions.value = questions.length; // Update total question count
    } catch (e) {
      print("Error loading quiz: $e");
    }
  }

  void selectAnswer(int index) {
    selectedAnswerIndex.value = index;
  }

  void checkAnswer(int index, String selectedOption) {
    selectedAnswers[index] = selectedOption;
    selectedAnswers.refresh(); // Ensure UI updates instantly
  }

  // Get option color based on selection
  Color getOptionColor(int index, String option) {
    String? selected = selectedAnswers[index];
    if (selected == option) {
      return selected == questions[index]["answer"] ? Colors.green : Colors.red;
    }
    return Colors.grey[200]!; // Default color
  }

  void nextQuestion() {

    void showCustomDialog(BuildContext context) {
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (BuildContext context) {
          return CustomDialog(
            title: "Oops! You did not\nselect anything!",
            subtitle: "Please select an answer\nbefore proceeding",
            showButton: false,
            showImage: false,
          );
        },
      );
    }


    if (selectedAnswerIndex.value == -1) {

      showCustomDialog(Get.context!);

      return;
    }

    if (isLastQuestion()) {
      submitQuiz();
    } else {
      currentQuestionIndex.value++;
      progress.value = (currentQuestionIndex.value + 1) / totalQuestions.value;
      selectedAnswerIndex.value = -1; // Reset selection for next question
    }

    /*if (currentQuestionIndex.value < totalQuestions.value - 1) {
      currentQuestionIndex.value++;
      progress.value = (currentQuestionIndex.value + 1) / totalQuestions.value;
      selectedAnswerIndex.value = -1; // Reset selection for next question
    }*/
  }

  bool isLastQuestion() {
    return currentQuestionIndex.value == totalQuestions.value - 1;
  }

  void submitQuiz() {
    Get.back(); // Close the page
  }
}