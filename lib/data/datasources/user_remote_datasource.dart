import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/app_constants.dart';
import '../../core/errors/failures.dart';
import '../models/user_model.dart';

abstract class UserRemoteDataSource {
  Future<List<UserModel>> getUsers();
}

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  final http.Client client;

  UserRemoteDataSourceImpl({required this.client});

  @override
  Future<List<UserModel>> getUsers() async {
    try {
      final response = await client.get(
        Uri.parse(AppConstants.usersEndpoint),
        headers: {
          'Content-Type': 'application/json',
          'x-api-key': AppConstants.reqResApiKey,
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> usersJson = data['data'];
        return usersJson.map((json) => UserModel.fromJson(json)).toList();
      } else {
        throw ServerFailure('Failed to fetch users');
      }
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw NetworkFailure('Network error: ${e.toString()}');
    }
  }
}
