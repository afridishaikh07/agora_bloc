import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../../core/errors/failures.dart';
import '../models/user_model.dart';

abstract class UserLocalDataSource {
  Future<void> cacheUsers(List<UserModel> users);
  Future<List<UserModel>> getCachedUsers();
}

class UserLocalDataSourceImpl implements UserLocalDataSource {
  final SharedPreferences sharedPreferences;

  UserLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<void> cacheUsers(List<UserModel> users) async {
    try {
      final usersJson = json.encode(
        users.map((user) => user.toJson()).toList(),
      );
      await sharedPreferences.setString(AppConstants.usersCacheKey, usersJson);
      await sharedPreferences.setInt(
        AppConstants.lastRefreshKey,
        DateTime.now().millisecondsSinceEpoch,
      );
    } catch (e) {
      throw CacheFailure('Failed to cache users: ${e.toString()}');
    }
  }

  @override
  Future<List<UserModel>> getCachedUsers() async {
    try {
      final usersJson = sharedPreferences.getString(AppConstants.usersCacheKey);
      if (usersJson != null) {
        final List<dynamic> usersList = json.decode(usersJson);
        return usersList.map((json) => UserModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      throw CacheFailure('Failed to get cached users: ${e.toString()}');
    }
  }


}
