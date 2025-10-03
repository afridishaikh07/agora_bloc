import '../../bloc/auth/auth_cubit.dart';
import '../../../domain/entities/auth_user.dart';

class AuthViewModel {
  final AuthCubit authCubit;

  AuthViewModel({required this.authCubit});

  void login(String email, String password) {
    authCubit.login(email, password);
  }

  void reset() {
    authCubit.reset();
  }

  Stream<AuthState> get authState => authCubit.stream;

  AuthState get currentState => authCubit.state;

  bool get isLoading => currentState is AuthLoading;
  bool get isSuccess => currentState is AuthSuccess;
  bool get isFailure => currentState is AuthFailure;
  bool get isInitial => currentState is AuthInitial;

  AuthUser? get authUser {
    final state = currentState;
    if (state is AuthSuccess) {
      return state.authUser;
    }
    return null;
  }

  String? get errorMessage {
    final state = currentState;
    if (state is AuthFailure) {
      return state.message;
    }
    return null;
  }
}
