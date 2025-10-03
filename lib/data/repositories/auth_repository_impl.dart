import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<AuthUser> login(String email, String password) async {
    if (await networkInfo.isConnected) {
      try {
        final authUser = await remoteDataSource.login(email, password);
        await localDataSource.cacheAuthUser(authUser);
        return authUser;
      } catch (e) {
        if (e is ServerFailure || e is NetworkFailure) {
          rethrow;
        }
        throw ServerFailure('Login failed: ${e.toString()}');
      }
    } else {
      throw NetworkFailure('No internet connection');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await localDataSource.clearAuthUser();
    } catch (e) {
      throw CacheFailure('Logout failed: ${e.toString()}');
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    try {
      final token = await localDataSource.getToken();
      return token != null && token.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<String?> getToken() async {
    try {
      return await localDataSource.getToken();
    } catch (e) {
      throw CacheFailure('Failed to get token: ${e.toString()}');
    }
  }
}
