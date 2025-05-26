import 'package:floor/floor.dart';

import 'content_entity.dart';

@Entity(tableName: 'interactive_questions', foreignKeys: [
  ForeignKey(
    childColumns: ['contentId'],
    parentColumns: ['id'],
    entity: ContentEntity,
    onDelete: ForeignKeyAction.cascade,
  )
])
class InteractiveQuestionEntity {
  @PrimaryKey(autoGenerate: true)
  final int? id; // Allow Floor to auto-generate

  final int contentId;
  final int timestamp;
  final String question;
  final int correctAnswerIndex;

  InteractiveQuestionEntity({
    this.id,
    required this.contentId,
    required this.timestamp,
    required this.question,
    required this.correctAnswerIndex,
  });
}

@Entity(tableName: 'interactive_question_options', foreignKeys: [
  ForeignKey(
    childColumns: ['questionId'],
    parentColumns: ['id'],
    entity: InteractiveQuestionEntity,
    onDelete: ForeignKeyAction.cascade,
  )
])
class InteractiveQuestionOptionEntity {
  @PrimaryKey(autoGenerate: true)
  final int? id;

  final int questionId;
  final String optionText;

  InteractiveQuestionOptionEntity({
    this.id,
    required this.questionId,
    required this.optionText,
  });
}
