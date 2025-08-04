// ✅ Updated UserProgressEntity to handle both content and tests
import 'package:epi/floor/Entities/user_entity.dart';
import 'package:floor/floor.dart';
import '../../models/user_progress_model.dart';
import 'module_entity.dart';
import 'content_entity.dart';
import 'test_entity.dart';

@Entity(
  tableName: 'user_progress',
  primaryKeys: ['userId', 'moduleId', 'type', 'itemId'], // ✅ Generic itemId
  foreignKeys: [
    ForeignKey(
      childColumns: ['userId'],
      parentColumns: ['id'],
      entity: User,
      onDelete: ForeignKeyAction.cascade,
    ),
    ForeignKey(
      childColumns: ['moduleId'],
      parentColumns: ['id'],
      entity: ModuleEntity,
      onDelete: ForeignKeyAction.cascade,
    ),
    // Note: We can't have conditional foreign keys, so we'll handle validation in code
  ],
)
class UserProgressEntity {
  final int userId;
  final int moduleId;
  final int itemId; // ✅ Generic ID (contentId or testId)
  final String type; // ✅ 'content' or 'test'
  final double progress;
  final bool isCompleted;

  UserProgressEntity({
    required this.userId,
    required this.moduleId,
    required this.itemId,
    required this.type,
    required this.progress,
    required this.isCompleted,
  });

  // ✅ Factory for content progress
  factory UserProgressEntity.forContent({
    required int userId,
    required int moduleId,
    required int contentId,
    required double progress,
    required bool isCompleted,
  }) {
    return UserProgressEntity(
      userId: userId,
      moduleId: moduleId,
      itemId: contentId,
      type: 'content',
      progress: progress,
      isCompleted: isCompleted,
    );
  }

  // ✅ Factory for test progress
  factory UserProgressEntity.forTest({
    required int userId,
    required int moduleId,
    required int testId,
    required double progress,
    required bool isCompleted,
  }) {
    return UserProgressEntity(
      userId: userId,
      moduleId: moduleId,
      itemId: testId,
      type: 'test',
      progress: progress,
      isCompleted: isCompleted,
    );
  }

  factory UserProgressEntity.fromUserProgress(UserProgress progress) {
    return UserProgressEntity(
      userId: progress.userId,
      moduleId: progress.moduleId,
      itemId: progress.type == 'content' ? progress.contentId! : progress.testId!,
      type: progress.type,
      progress: progress.progress,
      isCompleted: progress.isCompleted,
    );
  }

  UserProgress toUserProgress() {
    return UserProgress(
      userId: userId,
      moduleId: moduleId,
      contentId: type == 'content' ? itemId : null,
      testId: type == 'test' ? itemId : null,
      progress: progress,
      isCompleted: isCompleted,
      type: type,
    );
  }

  UserProgressEntity copyWith({
    int? userId,
    int? moduleId,
    int? itemId,
    String? type,
    double? progress,
    bool? isCompleted,
  }) {
    return UserProgressEntity(
      userId: userId ?? this.userId,
      moduleId: moduleId ?? this.moduleId,
      itemId: itemId ?? this.itemId,
      type: type ?? this.type,
      progress: progress ?? this.progress,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
