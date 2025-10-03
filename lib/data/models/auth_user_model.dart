import '../../domain/entities/auth_user.dart';

class AuthUserModel extends AuthUser {
  const AuthUserModel({required super.token, required super.email});

  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    return AuthUserModel(token: json['token'], email: json['email'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'token': token, 'email': email};
  }

  factory AuthUserModel.fromEntity(AuthUser user) {
    return AuthUserModel(token: user.token, email: user.email);
  }
}
