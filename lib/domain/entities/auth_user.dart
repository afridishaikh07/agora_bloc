import 'package:equatable/equatable.dart';

class AuthUser extends Equatable {
  final String token;
  final String email;

  const AuthUser({required this.token, required this.email});

  @override
  List<Object> get props => [token, email];
}
