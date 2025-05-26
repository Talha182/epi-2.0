import 'package:floor/floor.dart';
import 'module_entity.dart';
import 'package:epi/models/test_model.dart';

@Entity(tableName: 'tests', foreignKeys: [
  ForeignKey(
    childColumns: ['moduleId'],
    parentColumns: ['id'],
    entity: ModuleEntity,
    onDelete: ForeignKeyAction.cascade,
  )
])
class TestEntity {
  @PrimaryKey(autoGenerate: true)
  final int? id;
  final String? title;
  final String? description;
  final int? moduleId; // Nullable foreign key

  @ignore
  final List<Question>? questions; // Ignored in Floor, stored separately

  TestEntity({
    this.id,
    this.title,
    this.description,
    this.moduleId,
    this.questions,
  });

  // Convert from Test model to TestEntity
  factory TestEntity.fromTest(Test test, int? moduleId) {
    return TestEntity(
      id: test.id,
      title: test.title,
      description: test.description,
      moduleId: moduleId,
    );
  }

  // Convert back from TestEntity to Test (requires fetching questions separately)
  Test toTest(List<Question>? questions) {
    return Test(
      id: id,
      title: title,
      description: description,
      questions: questions,
    );
  }
}

@Entity(tableName: 'questions', foreignKeys: [
  ForeignKey(
    childColumns: ['testId'],
    parentColumns: ['id'],
    entity: TestEntity,
    onDelete: ForeignKeyAction.cascade,
  )
])
class QuestionEntity {
  @PrimaryKey(autoGenerate: true)
  final int? id;
  final int? testId; // Nullable foreign key
  final String? question;
  final int? correctAnswer;

  @ignore
  final List<Option>? options; // Ignored in Floor, stored separately

  QuestionEntity({
    this.id,
    this.testId,
    this.question,
    this.correctAnswer,
    this.options,
  });

  // Convert from Question model to QuestionEntity
  factory QuestionEntity.fromQuestion(Question question, int? testId) {
    return QuestionEntity(
      id: question.id,
      testId: testId,
      question: question.question,
      correctAnswer: question.correctAnswer,
    );
  }

  // Convert back from QuestionEntity to Question (requires fetching options separately)
  Question toQuestion(List<Option>? options) {
    return Question(
      id: id,
      question: question,
      options: options,
      correctAnswer: correctAnswer,
    );
  }
}

@Entity(tableName: 'options', foreignKeys: [
  ForeignKey(
    childColumns: ['questionId'],
    parentColumns: ['id'],
    entity: QuestionEntity,
    onDelete: ForeignKeyAction.cascade,
  )
])
class OptionEntity {
  @PrimaryKey(autoGenerate: true)
  final int? id; // Auto-generate ID
  final int? questionId; // Nullable foreign key
  final String? text;
  final String? feedback;

  OptionEntity({
    this.id,
    this.questionId,
    this.text,
    this.feedback,
  });

  // Convert from Option model to OptionEntity
  factory OptionEntity.fromOption(Option option, int? questionId) {
    return OptionEntity(
      questionId: questionId,
      text: option.text,
      feedback: option.feedback,
    );
  }

  // Convert back from entity to model
  Option toOption() {
    return Option(
      text: text,
      feedback: feedback,
    );
  }
}
