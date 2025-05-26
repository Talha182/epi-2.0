import 'package:floor/floor.dart';
import '../Entities/user_entity.dart';

@dao
abstract class UserDao {
  @Query('SELECT * FROM users')
  Future<List<User>> findAllUsers();

  @Query('SELECT * FROM users WHERE id = :id')
  Future<User?> findUserById(int id);

  @insert
  Future<void> insertUser(User user);

  @Query('SELECT * FROM users WHERE email = :email LIMIT 1')
  Future<User?> findUserByEmail(String email);

  @Query('SELECT * FROM users WHERE phone = :phone LIMIT 1')
  Future<User?> findUserByPhone(String phone);

  @insert
  Future<void> insertUsers(List<User> users);

  @update
  Future<void> updateUser(User user);

  @delete
  Future<void> deleteUser(User user);

  @Query('DELETE FROM users')
  Future<void> deleteAllUsers();
}
