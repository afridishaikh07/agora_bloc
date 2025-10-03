import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../../core/errors/failures.dart';
import '../models/auth_user_model.dart';

abstract class AuthLocalDataSource {
  Future<void> cacheAuthUser(AuthUserModel user);
  Future<AuthUserModel?> getCachedAuthUser();
  Future<void> clearAuthUser();
  Future<String?> getToken();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SharedPreferences sharedPreferences;

  AuthLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<void> cacheAuthUser(AuthUserModel user) async {
    try {
      final userJson = json.encode(user.toJson());
      await sharedPreferences.setString(AppConstants.tokenKey, userJson);
    } catch (e) {
      throw CacheFailure('Failed to cache auth user: ${e.toString()}');
    }
  }

  @override
  Future<AuthUserModel?> getCachedAuthUser() async {
    try {
      final userJson = sharedPreferences.getString(AppConstants.tokenKey);
      if (userJson != null) {
        final userMap = json.decode(userJson);
        return AuthUserModel.fromJson(userMap);
      }
      return null;
    } catch (e) {
      throw CacheFailure('Failed to get cached auth user: ${e.toString()}');
    }
  }

  @override
  Future<void> clearAuthUser() async {
    try {
      await sharedPreferences.remove(AppConstants.tokenKey);
    } catch (e) {
      throw CacheFailure('Failed to clear auth user: ${e.toString()}');
    }
  }

  @override
  Future<String?> getToken() async {
    try {
      final user = await getCachedAuthUser();
      return user?.token;
    } catch (e) {
      throw CacheFailure('Failed to get token: ${e.toString()}');
    }
  }
}
