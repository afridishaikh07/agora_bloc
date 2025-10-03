import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/app_constants.dart';
import '../../core/errors/failures.dart';
import '../models/auth_user_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthUserModel> login(String email, String password);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final http.Client client;

  AuthRemoteDataSourceImpl({required this.client});

  @override
  Future<AuthUserModel> login(String email, String password) async {
    try {
      final response = await client.post(
        Uri.parse(AppConstants.loginEndpoint),
        headers: {
          'Content-Type': 'application/json',
          'x-api-key': AppConstants.reqResApiKey,
        },
        body: json.encode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return AuthUserModel.fromJson(data);
      } else {
        final errorData = json.decode(response.body);
        throw ServerFailure(errorData['error'] ?? 'Login failed');
      }
    } catch (e) {
      if (e is ServerFailure) {
        rethrow;
      }
      throw NetworkFailure('Network error: ${e.toString()}');
    }
  }
}
