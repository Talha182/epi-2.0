import 'package:floor/floor.dart';

@Entity(tableName: 'user_xp')
class UserXP {
  @PrimaryKey(autoGenerate: true)
  final int? id;

  final int userId;
  final int xpEarned;
  final int moduleId;
  final String moduleTitle;
  final String testType; // 'pre-test' or 'post-test'

  UserXP({
    this.id,
    required this.userId,
    required this.xpEarned,
    required this.moduleId,
    required this.moduleTitle,
    required this.testType,
  });
}
