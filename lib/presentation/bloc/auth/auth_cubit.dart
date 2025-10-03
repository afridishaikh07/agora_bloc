import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/auth_user.dart';
import '../../../domain/usecases/login_usecase.dart';
import '../../../domain/repositories/auth_repository.dart';
import '../../../core/errors/failures.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final LoginUseCase loginUseCase;
  final AuthRepository repository;

  AuthCubit({required this.loginUseCase, required this.repository})
    : super(AuthInitial());

  Future<void> login(String email, String password) async {
    emit(AuthLoading());
    try {
      final authUser = await loginUseCase(email, password);
      emit(AuthSuccess(authUser));
    } on ServerFailure catch (e) {
      emit(AuthFailure(e.message));
    } on NetworkFailure catch (e) {
      emit(AuthFailure(e.message));
    } on AuthFailure catch (e) {
      emit(AuthFailure(e.message));
    } catch (e) {
      emit(AuthFailure('An unexpected error occurred: ${e.toString()}'));
    }
  }

  void reset() {
    emit(AuthInitial());
  }
}
