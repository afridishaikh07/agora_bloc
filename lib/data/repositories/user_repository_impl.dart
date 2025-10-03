import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/user_local_datasource.dart';
import '../datasources/user_remote_datasource.dart';
import '../models/user_model.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource remoteDataSource;
  final UserLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  UserRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<List<User>> getUsers() async {
    if (await networkInfo.isConnected) {
      try {
        final users = await remoteDataSource.getUsers();
        await localDataSource.cacheUsers(users);
        return users;
      } catch (e) {
        if (e is ServerFailure || e is NetworkFailure) {
          // If network fails, try to return cached data
          final cachedUsers = await localDataSource.getCachedUsers();
          if (cachedUsers.isNotEmpty) {
            return cachedUsers;
          }
          rethrow;
        }
        throw ServerFailure('Failed to fetch users: ${e.toString()}');
      }
    } else {
      // Return cached data when offline
      final cachedUsers = await localDataSource.getCachedUsers();
      if (cachedUsers.isNotEmpty) {
        return cachedUsers;
      }
      throw NetworkFailure('No internet connection and no cached data');
    }
  }

  @override
  Future<List<User>> getCachedUsers() async {
    try {
      return await localDataSource.getCachedUsers();
    } catch (e) {
      throw CacheFailure('Failed to get cached users: ${e.toString()}');
    }
  }

  @override
  Future<void> cacheUsers(List<User> users) async {
    try {
      await localDataSource.cacheUsers(
        users.map((user) => UserModel.fromEntity(user)).toList(),
      );
    } catch (e) {
      throw CacheFailure('Failed to cache users: ${e.toString()}');
    }
  }


}
