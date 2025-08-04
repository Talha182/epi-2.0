import 'package:epi/floor/Entities/badge_entitiy.dart';
import 'package:epi/floor/Entities/user_badge_entity.dart';
import 'package:floor/floor.dart';

@dao
abstract class UserBadgeDao {
  @Query('''
    SELECT b.* FROM badges b
    INNER JOIN user_badges ub ON b.id = ub.badgeId
    WHERE ub.userId = :userId
  ''')
  Future<List<BadgeEntity>> findBadgesForUser(int userId);

  @insert
  Future<void> insertUserBadge(UserBadgeEntity userBadge);

  @delete
  Future<void> deleteUserBadge(UserBadgeEntity userBadge);

  @Query('SELECT * FROM user_badges WHERE userId = :userId AND badgeId = :badgeId')
  Future<UserBadgeEntity?> findUserBadge(int userId, int badgeId);
}