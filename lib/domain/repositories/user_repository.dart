import '../entities/user.dart';

abstract class UserRepository {
  Future<List<User>> getUsers();
  Future<List<User>> getCachedUsers();
  Future<void> cacheUsers(List<User> users);
}
