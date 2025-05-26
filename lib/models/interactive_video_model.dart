class InteractiveQuestion {
  final int timestamp;
  final String question;
  final List<QuestionOption> options;
  final int correctAnswerIndex;

  InteractiveQuestion({
    required this.timestamp,
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
  });

  factory InteractiveQuestion.fromJson(Map<String, dynamic> json) {
    return InteractiveQuestion(
      timestamp: json['timestamp'],
      question: json['question'],
      options: (json['options'] as List<dynamic>)
          .map((option) => QuestionOption(text: option.toString()))
          .toList(),
      correctAnswerIndex: json['correctAnswerIndex'],
    );
  }

  // Add toJson method
  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp,
      'question': question,
      'options': options.map((option) => option.toJson()).toList(),
      'correctAnswerIndex': correctAnswerIndex,
    };
  }
}
class QuestionOption {
  final String text;

  QuestionOption({required this.text});

  factory QuestionOption.fromJson(Map<String, dynamic> json) {
    return QuestionOption(
      text: json['text'],
    );
  }

  // Add toJson method
  Map<String, dynamic> toJson() {
    return {
      'text': text,
    };
  }
}