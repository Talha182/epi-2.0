class Test {
  final int? id;
  final String? title;
  final String? description;
  final List<Question>? questions;

  Test({
    this.id,
    this.title,
    this.description,
    this.questions,
  });

  factory Test.fromJson(Map<String, dynamic> json) {
    return Test(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      questions: json.containsKey('questions') && json['questions'] != null
          ? (json['questions'] as List).map((e) => Question.fromJson(e)).toList()
          : null, // Now nullable
    );
  }
}

class Question {
  final int? id;
  final String? question;
  final List<Option>? options;
  final int? correctAnswer;

  Question({
    this.id,
    this.question,
    this.options,
    this.correctAnswer,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'],
      question: json['question'],
      options: json.containsKey('options') && json['options'] != null
          ? (json['options'] as List).map((e) => Option.fromJson(e)).toList()
          : null, // Now nullable
      correctAnswer: json['correctAnswer'],
    );
  }
}

class Option {
  final String? text;
  final String? feedback;

  Option({
    this.text,
    this.feedback,
  });

  factory Option.fromJson(Map<String, dynamic> json) {
    return Option(
      text: json['text'],
      feedback: json['feedback'],
    );
  }
}
