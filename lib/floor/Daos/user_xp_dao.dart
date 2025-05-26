import 'package:floor/floor.dart';

import '../Entities/user_xp_entity.dart';

@dao
abstract class UserXPDao {
  @insert
  Future<int> insertUserXP(UserXP userXP);

  @Query('SELECT * FROM user_xp WHERE userId = :userId')
  Future<List<UserXP>> getUserXPRecords(int userId);
  @Query('SELECT COALESCE(SUM(xpEarned), 0) FROM user_xp WHERE userId = :userId')
  Future<int?> getTotalXPForUser(int userId);

}
