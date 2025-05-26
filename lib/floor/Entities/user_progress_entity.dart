import 'package:epi/floor/Entities/user_entity.dart';
import 'package:floor/floor.dart';

import '../../models/user_progress_model.dart';
import 'content_entity.dart';
import 'module_entity.dart';

@Entity(
  tableName: 'user_progress',
  primaryKeys: ['userId', 'contentId'],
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
    ForeignKey(
      childColumns: ['contentId'],
      parentColumns: ['id'],
      entity: ContentEntity,
      onDelete: ForeignKeyAction.cascade,
    ),
  ],
)
class UserProgressEntity {
  @PrimaryKey(autoGenerate: true)
  final int userId;
  final int moduleId;
  final int contentId;
  final double progress;

  UserProgressEntity({
    required this.userId,
    required this.moduleId,
    required this.contentId,
    required this.progress,
  });

  factory UserProgressEntity.fromUserProgress(UserProgress progress) {
    return UserProgressEntity(
      userId: progress.userId,
      moduleId: progress.moduleId,
      contentId: progress.contentId,
      progress: progress.progress,
    );
  }

  UserProgress toUserProgress() {
    return UserProgress(
      userId: userId,
      moduleId: moduleId,
      contentId: contentId,
      progress: progress,
    );
  }

  // ✅ Add copyWith method
  UserProgressEntity copyWith({
    int? id,
    int? userId,
    int? moduleId,
    int? contentId,
    double? progress,
  }) {
    return UserProgressEntity(
      userId: userId ?? this.userId,
      moduleId: moduleId ?? this.moduleId,
      contentId: contentId ?? this.contentId,
      progress: progress ?? this.progress,
    );
  }
}
