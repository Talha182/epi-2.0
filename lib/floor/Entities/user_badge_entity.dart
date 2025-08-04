import 'package:epi/floor/Entities/badge_entitiy.dart';
import 'package:floor/floor.dart';

import 'user_entity.dart';

@Entity(
  tableName: 'user_badges',
  primaryKeys: ['userId', 'badgeId'],
  foreignKeys: [
    ForeignKey(
      childColumns: ['userId'],
      parentColumns: ['id'],
      entity: User,
      onDelete: ForeignKeyAction.cascade,
    ),
    ForeignKey(
      childColumns: ['badgeId'],
      parentColumns: ['id'],
      entity: BadgeEntity,
      onDelete: ForeignKeyAction.cascade,
    ),
  ],
)
class UserBadgeEntity {
  final int userId;
  final int badgeId;

  UserBadgeEntity({
    required this.userId,
    required this.badgeId,
  });
}