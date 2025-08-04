import 'package:floor/floor.dart';
import '../Entities/notification_entity.dart';

@dao
abstract class NotificationDao {
  @Query('SELECT * FROM notifications WHERE userId = :userId ORDER BY createdAt DESC')
  Future<List<NotificationEntity>> getNotificationsForUser(int userId);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertNotification(NotificationEntity notification);

  @delete
  Future<void> deleteNotification(NotificationEntity notification);
}