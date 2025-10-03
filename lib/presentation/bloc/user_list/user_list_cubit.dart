import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/usecases/get_users_usecase.dart';
import '../../../core/errors/failures.dart';

part 'user_list_state.dart';

class UserListCubit extends Cubit<UserListState> {
  final GetUsersUseCase getUsersUseCase;

  UserListCubit({required this.getUsersUseCase}) : super(UserListInitial());

  Future<void> loadUsers({bool forceRefresh = false}) async {
    if (state is UserListLoading) return;

    emit(UserListLoading());

    try {
      final users = await getUsersUseCase();
      emit(UserListSuccess(users));
    } on ServerFailure catch (e) {
      emit(UserListFailure(e.message));
    } on NetworkFailure catch (e) {
      emit(UserListFailure(e.message));
    } on CacheFailure catch (e) {
      emit(UserListFailure(e.message));
    } catch (e) {
      emit(UserListFailure('An unexpected error occurred: ${e.toString()}'));
    }
  }

  void refreshUsers() {
    loadUsers(forceRefresh: true);
  }

  void reset() {
    emit(UserListInitial());
  }
}
