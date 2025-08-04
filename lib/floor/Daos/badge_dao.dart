import 'package:epi/floor/Entities/badge_entitiy.dart';
import 'package:floor/floor.dart';

@dao
abstract class BadgeDao {
  @Query('SELECT * FROM badges')
  Future<List<BadgeEntity>> findAllBadges();

  @Query('SELECT * FROM badges WHERE id = :id')
  Future<BadgeEntity?> findBadgeById(int id);

  @insert
  Future<void> insertBadge(BadgeEntity badge);

  @update
  Future<void> updateBadge(BadgeEntity badge);

  @delete
  Future<void> deleteBadge(BadgeEntity badge);
}