import 'package:floor/floor.dart';
import 'user_entity.dart';

@Entity(
  tableName: 'notifications',
  foreignKeys: [
    ForeignKey(
      childColumns: ['userId'],
      parentColumns: ['id'],
      entity: User,
      onDelete: ForeignKeyAction.cascade,
    ),
  ],
)
class NotificationEntity {
  @PrimaryKey(autoGenerate: true)
  final int? id;
  final int userId;
  final String title;
  final String message;
  final String type; // e.g., 'badge', 'general'
  final String? action; // Optional action (e.g., 'view_badge')
  final int? actionId; // Optional ID for action (e.g., badgeId)
  final DateTime createdAt;

  NotificationEntity({
    this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    this.action,
    this.actionId,
    required this.createdAt,
  });
}