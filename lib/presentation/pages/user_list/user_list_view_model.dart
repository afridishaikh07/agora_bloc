import '../../bloc/user_list/user_list_cubit.dart';
import '../../../domain/entities/user.dart';

class UserListViewModel {
  final UserListCubit userListCubit;

  UserListViewModel({required this.userListCubit});

  void loadUsers({bool forceRefresh = false}) {
    userListCubit.loadUsers(forceRefresh: forceRefresh);
  }

  void refreshUsers() {
    userListCubit.refreshUsers();
  }

  void reset() {
    userListCubit.reset();
  }

  Stream<UserListState> get userListState => userListCubit.stream;

  UserListState get currentState => userListCubit.state;

  bool get isLoading => currentState is UserListLoading;
  bool get isSuccess => currentState is UserListSuccess;
  bool get isFailure => currentState is UserListFailure;
  bool get isInitial => currentState is UserListInitial;

  List<User> get users {
    final state = currentState;
    if (state is UserListSuccess) {
      return state.users;
    }
    return [];
  }

  String? get errorMessage {
    final state = currentState;
    if (state is UserListFailure) {
      return state.message;
    }
    return null;
  }
}
